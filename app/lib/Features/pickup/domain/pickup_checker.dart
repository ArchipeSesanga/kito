import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/core/db/app_database.dart';

/// Checks a scanned pickup code using only what is on the phone, so it works
/// with no signal. Anything doubtful is refused (docs/decisions/0003 and 0004).
class PickupChecker {
  PickupChecker({
    required this.db,
    required this.publicKeyPem,
    required this.now,
  });

  final AppDatabase db;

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
    final sync = await db.select(db.syncInfo).getSingleOrNull();
    if (sync == null ||
        sync.centreId != centreId ||
        time.difference(sync.lastSyncedAt) > _maxSyncAge) {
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
    final cancelled = await (db.select(
      db.cancelledCodes,
    )..where((c) => c.codeId.equals(codeId))).getSingleOrNull();
    if (cancelled != null) return const Refused(RefusedReason.cancelled);

    final used = await (db.select(
      db.usedCodes,
    )..where((c) => c.codeId.equals(codeId))).getSingleOrNull();
    if (used != null) return const Refused(RefusedReason.alreadyUsed);

    // The code itself is genuine. If this phone doesn't know the child yet
    // (added after the last sync), it can still be released: the teacher is
    // told to sync.
    final child = await (db.select(
      db.children,
    )..where((c) => c.id.equals(childId))).getSingleOrNull();

    return Valid(
      PickupDetails(
        codeId: codeId,
        childId: childId,
        childName: child == null
            ? 'Not on this phone yet'
            : '${child.firstName} ${child.lastName}',
        collectorName: collectorName,
        validUntil: until,
        childOnThisPhone: child != null,
      ),
    );
  }
}
