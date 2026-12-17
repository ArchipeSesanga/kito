import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/data/pickup_repository.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/domain/pickup_checker.dart';
import 'package:kito/core/db/app_database.dart';

import '../../helpers/pickup_token.dart';

void main() {
  final pickupTime = DateTime.utc(2026, 12, 14, 14);
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db
        .into(db.children)
        .insert(
          ChildrenCompanion.insert(
            id: testChildId,
            centreId: testCentreId,
            firstName: 'Amo',
            lastName: 'Test',
            classGroupId: 'g1',
            className: 'Sunflowers',
            todayStatus: 'In',
          ),
        );
  });
  tearDown(() => db.close());

  Future<void> syncedAt(DateTime time) => db
      .into(db.syncInfo)
      .insertOnConflictUpdate(
        SyncInfoCompanion.insert(
          id: const Value(1), // the one row, as the real sync writes it
          centreId: testCentreId,
          lastSyncedAt: time,
          serverTime: time,
        ),
      );

  Future<PickupCheckResult> check({
    String token = testToken,
    DateTime? at,
    String? centreId = testCentreId,
    String? key = testPublicKey,
    bool sync = true,
  }) async {
    final now = at ?? pickupTime;
    if (sync) await syncedAt(now.subtract(const Duration(minutes: 10)));
    return PickupChecker(
      records: PickupRepository(db),
      publicKeyPem: key,
      now: () => now,
    ).check(token, centreId: centreId);
  }

  Matcher refused(RefusedReason reason) =>
      isA<Refused>().having((r) => r.reason, 'reason', reason);

  test('a genuine code from the API is valid', () async {
    final result = await check();

    final details = (result as Valid).details;
    expect(details.codeId, testCodeId);
    expect(details.childName, 'Amo Test');
    expect(details.collectorName, 'Test Collector');
    expect(details.validUntil, DateTime.utc(2026, 12, 14, 16));
  });

  test('other text, or an edited code, is refused', () async {
    final parts = testToken.split('.');
    final edited = '${parts[0]}.${parts[1]}x.${parts[2]}';

    expect(await check(token: 'hello'), refused(RefusedReason.invalidCode));
    expect(await check(token: edited), refused(RefusedReason.invalidCode));
  });

  test('a code signed with someone else\'s key is refused', () async {
    final forged = JWT(JWT.decode(testToken).payload as Map<String, dynamic>)
        .sign(SecretKey('guess'), algorithm: JWTAlgorithm.HS256);

    expect(await check(token: forged), refused(RefusedReason.invalidCode));
  });

  test('outside its time window', () async {
    final early = await check(at: DateTime.utc(2026, 12, 14, 12, 59));
    expect(early, refused(RefusedReason.notYetValid));
    // So the teacher can be told when to try again
    expect((early as Refused).validFrom, DateTime.utc(2026, 12, 14, 13));
    expect(
      await check(at: DateTime.utc(2026, 12, 14, 16)),
      refused(RefusedReason.expired),
    );
  });

  test('not synced, or synced over 2 hours ago', () async {
    expect(await check(sync: false), refused(RefusedReason.notSynced));

    await syncedAt(pickupTime.subtract(const Duration(hours: 2, minutes: 1)));
    expect(await check(sync: false), refused(RefusedReason.notSynced));
  });

  test('another centre', () async {
    await syncedAt(pickupTime);
    await db
        .update(db.syncInfo)
        .write(const SyncInfoCompanion(centreId: Value('other')));

    expect(
      await check(centreId: 'other', sync: false),
      refused(RefusedReason.wrongCentre),
    );
  });

  test('cancelled by the parent', () async {
    await db
        .into(db.cancelledCodes)
        .insert(CancelledCodesCompanion.insert(codeId: testCodeId));

    expect(await check(), refused(RefusedReason.cancelled));
  });

  test('already used on this phone', () async {
    await db
        .into(db.usedCodes)
        .insert(
          UsedCodesCompanion.insert(codeId: testCodeId, usedAt: pickupTime),
        );

    expect(await check(), refused(RefusedReason.alreadyUsed));
  });

  test('a child this phone does not know yet can still be released', () async {
    await db.delete(db.children).go();

    final details = (await check() as Valid).details;

    expect(details.childOnThisPhone, isFalse);
    expect(details.childId, testChildId);
    expect(details.collectorName, 'Test Collector');
  });

  test('without the public key nothing is accepted', () async {
    expect(await check(key: null), refused(RefusedReason.cannotCheck));
  });
}
