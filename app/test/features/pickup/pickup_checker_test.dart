import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/domain/pickup_checker.dart';
import 'package:kito/core/db/app_database.dart';

// Made by the API's own PickupCodeSigner, with a key that was thrown away.
// Valid on 14 Dec 2026 from 13:00 to 16:00 UTC.
const _token =
    'eyJhbGciOiJFUzI1NiIsInR5cCI6IkpXVCJ9.'
    'eyJpc3MiOiJraXRvIiwiZXhwIjoxNzk3MjY0MDAwLCJpYXQiOjE3OTcyMjgwMDAsIm5iZiI6MTc5NzI1MzIwMCwianRpIjoiMTExMTExMTEtMTExMS00MTExLTgxMTEtMTExMTExMTExMTExIiwiY2hpbGQiOiIyMjIyMjIyMi0yMjIyLTQyMjItODIyMi0yMjIyMjIyMjIyMjIiLCJjZW50cmUiOiIzMzMzMzMzMy0zMzMzLTQzMzMtODMzMy0zMzMzMzMzMzMzMzMiLCJjb2xsZWN0b3IiOiJUZXN0IENvbGxlY3RvciJ9.'
    'Y3vhQAY4q-yIZnhjtjeuXzoY34nVky4IveisMBLJKVGiZ35v6SVpdht1c05VcyqedkMgwC29u5dVe9dXIhmmYA';
const _publicKey = '''
-----BEGIN PUBLIC KEY-----
MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEipNt3dTIWwSc5LnnsRwFpNjf2Z8f
LL7AY77E0cWj4W/3kWXL9UIDMezyXRcJF04Dnf96aJzWvyMUOI0UJacA6Q==
-----END PUBLIC KEY-----
''';

const _codeId = '11111111-1111-4111-8111-111111111111';
const _childId = '22222222-2222-4222-8222-222222222222';
const _centreId = '33333333-3333-4333-8333-333333333333';

void main() {
  final pickupTime = DateTime.utc(2026, 12, 14, 14);
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db
        .into(db.children)
        .insert(
          ChildrenCompanion.insert(
            id: _childId,
            centreId: _centreId,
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
          centreId: _centreId,
          lastSyncedAt: time,
          serverTime: time,
        ),
      );

  Future<PickupCheckResult> check({
    String token = _token,
    DateTime? at,
    String? centreId = _centreId,
    String? key = _publicKey,
    bool sync = true,
  }) async {
    final now = at ?? pickupTime;
    if (sync) await syncedAt(now.subtract(const Duration(minutes: 10)));
    return PickupChecker(
      db: db,
      publicKeyPem: key,
      now: () => now,
    ).check(token, centreId: centreId);
  }

  Matcher refused(RefusedReason reason) =>
      isA<Refused>().having((r) => r.reason, 'reason', reason);

  test('a genuine code from the API is valid', () async {
    final result = await check();

    final details = (result as Valid).details;
    expect(details.codeId, _codeId);
    expect(details.childName, 'Amo Test');
    expect(details.collectorName, 'Test Collector');
    expect(details.validUntil, DateTime.utc(2026, 12, 14, 16));
  });

  test('other text, or an edited code, is refused', () async {
    final parts = _token.split('.');
    final edited = '${parts[0]}.${parts[1]}x.${parts[2]}';

    expect(await check(token: 'hello'), refused(RefusedReason.invalidCode));
    expect(await check(token: edited), refused(RefusedReason.invalidCode));
  });

  test('a code signed with someone else\'s key is refused', () async {
    final forged = JWT(JWT.decode(_token).payload as Map<String, dynamic>)
        .sign(SecretKey('guess'), algorithm: JWTAlgorithm.HS256);

    expect(await check(token: forged), refused(RefusedReason.invalidCode));
  });

  test('outside its time window', () async {
    expect(
      await check(at: DateTime.utc(2026, 12, 14, 12, 59)),
      refused(RefusedReason.notYetValid),
    );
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
        .insert(CancelledCodesCompanion.insert(codeId: _codeId));

    expect(await check(), refused(RefusedReason.cancelled));
  });

  test('already used on this phone', () async {
    await db
        .into(db.usedCodes)
        .insert(UsedCodesCompanion.insert(codeId: _codeId, usedAt: pickupTime));

    expect(await check(), refused(RefusedReason.alreadyUsed));
  });

  test('a child this phone does not know', () async {
    await db.delete(db.children).go();

    expect(await check(), refused(RefusedReason.notSynced));
  });

  test('without the public key nothing is accepted', () async {
    expect(await check(key: null), refused(RefusedReason.cannotCheck));
  });
}
