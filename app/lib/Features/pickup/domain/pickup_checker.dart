import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/domain/pickup_records.dart';

/// Checks a scanned pickup code using only what is on the phone, so it works
/// with no signal. Anything doubtful is refused (docs/decisions/0003 and 0004).
class PickupChecker {
  PickupChecker({
    required this.records,
    required this.publicKeyPem,
    required this.now,
  });

  final PickupRecords records;

  /// The public half of the API's signing key. Null if the app has none.
  final String? publicKeyPem;
  final DateTime Function() now;

  static const _maxSyncAge = Duration(hours: 2);

  Future<PickupCheckResult> check(
    String qrText, {
    required String? centreId,
  }) async {
    final time = now().toUtc();

    final ECPublicKey key;
    try {
      key = ECPublicKey(publicKeyPem!);
    } catch (_) {
      return const Refused(RefusedReason.cannotCheck);
    }

    // 1. Is the list of cancelled codes fresh enough to trust?
    final sync = await records.lastSync();
    if (sync == null ||
        sync.centreId != centreId ||
        time.difference(sync.at) > _maxSyncAge) {
      return const Refused(RefusedReason.notSynced);
    }

    // 2. Did our server sign it? Then read what it says
    final String codeId, childId, centre, collectorName;
    final DateTime from, until;
    try {
      final data =
          JWT
                  .verify(
                    qrText,
                    key,
                    issuer: 'kito',
                    // The times are checked below, with our own clock
                    checkExpiresIn: false,
                    checkNotBefore: false,
                  )
                  .payload
              as Map<String, dynamic>;

      DateTime at(String claim) => DateTime.fromMillisecondsSinceEpoch(
        (data[claim] as int) * 1000,
        isUtc: true,
      );

      codeId = data['jti'] as String;
      childId = data['child'] as String;
      centre = data['centre'] as String;
      collectorName = data['collector'] as String;
      from = at('nbf');
      until = at('exp');
    } catch (_) {
      return const Refused(RefusedReason.invalidCode);
    }

    // 3. Right place and time?
    if (centre != centreId) return const Refused(RefusedReason.wrongCentre);
    if (time.isBefore(from)) {
      return Refused(RefusedReason.notYetValid, validFrom: from);
    }
    if (!time.isBefore(until)) return const Refused(RefusedReason.expired);

    // 4. Cancelled, or already used on this phone?
    if (await records.isCancelled(codeId)) {
      return const Refused(RefusedReason.cancelled);
    }
    if (await records.isUsed(codeId)) {
      return const Refused(RefusedReason.alreadyUsed);
    }

    // The code itself is genuine. If this phone doesn't know the child yet
    // (added after the last sync), it can still be released: the teacher is
    // told to sync.
    final childName = await records.childName(childId);

    return Valid(
      PickupDetails(
        codeId: codeId,
        childId: childId,
        childName: childName ?? 'Not on this phone yet',
        collectorName: collectorName,
        validUntil: until,
        childOnThisPhone: childName != null,
      ),
    );
  }
}
