import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/data/pickup_repository.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/domain/pickup_checker.dart';
import 'package:kito/Features/pickup/providers/release_controller.dart';
import 'package:kito/Features/register/presentation/widgets/pickup_alerts_banner.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/outbox/outbox_uploader.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/pickup_token.dart';

/// Counts uploads instead of sending anything.
class FakeUploader extends Fake implements OutboxUploader {
  int calls = 0;

  @override
  Future<void> uploadPending() async => calls++;
}

void main() {
  final now = DateTime.utc(2026, 12, 14, 12);
  late AppDatabase db;
  late bool online;
  late List<String> sent; // the paths the phone posted to
  late ProviderContainer container;
  late Dio dio;
  // How the API answers a release
  late String outcome;
  late bool wasCancelled;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    online = false;
    sent = [];
    outcome = 'Saved';
    wasCancelled = false;
    dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (!online) {
              return handler.reject(
                DioException.connectionError(
                  requestOptions: options,
                  reason: 'no signal',
                ),
              );
            }
            sent.add(options.path);
            final data = options.data;
            final item = (data is String ? jsonDecode(data) : data) as List;
            final id = (item.first as Map)['id'];
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: options.path.endsWith('releases')
                    ? [
                        {
                          'id': id,
                          'outcome': outcome,
                          'codeWasCancelled': wasCancelled,
                        },
                      ]
                    : {
                        'accepted': [id],
                      },
              ),
            );
          },
        ),
      );
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        dioProvider.overrideWithValue(dio),
        clockProvider.overrideWithValue(() => now),
        deviceIdProvider.overrideWith((ref) async => 'phone-1'),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(db.close);
    await db
        .into(db.children)
        .insert(child('k1', 'Amo', 'In', DateTime.utc(2026, 12, 14, 6)));
  });

  Future<bool> release() => container
      .read(releaseControllerProvider)
      .confirm(codeId: 'code-1', childId: 'k1', idChecked: true);

  test(
    'without signal the release waits and the child is checked out',
    () async {
      expect(await release(), isTrue);
      await container.read(outboxUploaderProvider).uploadPending();

      final waiting = await db.select(db.outboxItems).get();
      expect(
        waiting.map((i) => i.kind),
        unorderedEquals(['Release', 'AttendanceEvent']),
      );
      expect(
        (await db.select(db.children).getSingle()).todayStatus,
        'GoneHome',
      );

      online = true;
      await container.read(outboxUploaderProvider).uploadPending();

      expect(sent, contains('/api/v1/releases'));
      expect(await db.select(db.outboxItems).get(), isEmpty);
    },
  );

  test('a code cannot be released twice', () async {
    await release();

    expect(await release(), isFalse);
  });

  /// The same phone, but uploads are only counted.
  (ProviderContainer, FakeUploader) withFakeUploader() {
    final uploader = FakeUploader();
    final fake = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        deviceIdProvider.overrideWith((ref) async => 'phone-1'),
        outboxUploaderProvider.overrideWithValue(uploader),
      ],
    );
    addTearDown(fake.dispose);
    return (fake, uploader);
  }

  test('confirm saves exactly one used code, one release and one check-out, '
      'and the child has gone home', () async {
    final (phone, uploader) = withFakeUploader();

    final saved = await phone
        .read(releaseControllerProvider)
        .confirm(codeId: 'code-1', childId: 'k1', idChecked: true);

    expect(saved, isTrue);
    expect((await db.select(db.usedCodes).get()).map((c) => c.codeId), [
      'code-1',
    ]);
    final items = await db.select(db.outboxItems).get();
    expect(
      items.map((i) => i.kind),
      unorderedEquals(['Release', 'AttendanceEvent']),
    );
    final release = jsonDecode(
      items.firstWhere((i) => i.kind == 'Release').payloadJson,
    );
    final checkOut = jsonDecode(
      items.firstWhere((i) => i.kind == 'AttendanceEvent').payloadJson,
    );
    expect(release['pickupCodeId'], 'code-1');
    expect(release['deviceId'], 'phone-1');
    expect(release['verifiedOffline'], isTrue);
    expect(checkOut['type'], 'CheckOut');
    expect(checkOut['childId'], 'k1');
    expect(checkOut['id'], isNot(release['id'])); // each has its own id
    final amo = await db.select(db.children).getSingle();
    expect(amo.todayStatus, 'GoneHome');
    expect(amo.lastEventAt?.toUtc(), now);
    expect(uploader.calls, 1);
  });

  test('if one step fails, nothing is saved', () async {
    // Makes the database refuse the check-out, the last of the four steps
    await db.customStatement('''
      CREATE TRIGGER no_check_out BEFORE INSERT ON outbox_items
      WHEN NEW.kind = 'AttendanceEvent'
      BEGIN SELECT RAISE(ABORT, 'refused for the test'); END;
    ''');
    final (phone, uploader) = withFakeUploader();

    await expectLater(
      phone
          .read(releaseControllerProvider)
          .confirm(codeId: 'code-1', childId: 'k1', idChecked: true),
      throwsA(anything),
    );

    expect(await db.select(db.usedCodes).get(), isEmpty);
    expect(await db.select(db.outboxItems).get(), isEmpty);
    expect((await db.select(db.children).getSingle()).todayStatus, 'In');
    expect(uploader.calls, 0);
  });

  test(
    'a child not on this phone yet is still released and checked out',
    () async {
      await db.delete(db.children).go();
      final (phone, _) = withFakeUploader();

      await phone
          .read(releaseControllerProvider)
          .confirm(codeId: 'code-1', childId: 'k1', idChecked: true);

      final items = await db.select(db.outboxItems).get();
      expect(
        items.map((i) => i.kind),
        unorderedEquals(['Release', 'AttendanceEvent']),
      );
      expect(await db.select(db.usedCodes).get(), hasLength(1));
    },
  );

  test('scanning the same code again after a release is refused', () async {
    final pickupTime = DateTime.utc(
      2026,
      12,
      14,
      14,
    ); // inside the code's window
    await db
        .into(db.syncInfo)
        .insert(
          SyncInfoCompanion.insert(
            id: const Value(1),
            centreId: testCentreId,
            lastSyncedAt: pickupTime,
            serverTime: pickupTime,
          ),
        );
    final checker = PickupChecker(
      records: PickupRepository(db),
      publicKeyPem: testPublicKey,
      now: () => pickupTime,
    );
    expect(
      await checker.check(testToken, centreId: testCentreId),
      isA<Valid>(),
    );
    final (phone, _) = withFakeUploader();

    await phone
        .read(releaseControllerProvider)
        .confirm(codeId: testCodeId, childId: testChildId, idChecked: true);

    expect(
      await checker.check(testToken, centreId: testCentreId),
      isA<Refused>().having(
        (r) => r.reason,
        'reason',
        RefusedReason.alreadyUsed,
      ),
    );
  });

  test('the release is uploaded before its check-out', () async {
    online = true;
    // A check-in made earlier, still waiting
    await container.read(outboxUploaderProvider).uploadPending();
    sent.clear();

    await release();
    await container.read(outboxUploaderProvider).uploadPending();

    expect(sent, ['/api/v1/releases', '/api/v1/attendance-events']);
  });

  for (final (answer, cancelled, reason) in [
    ('CodeAlreadyUsed', false, 'CodeAlreadyUsed'),
    ('Saved', true, 'CodeWasCancelled'),
  ]) {
    test('a release the API flags as $reason is kept as an alert', () async {
      outcome = answer;
      wasCancelled = cancelled;
      online = true;

      await release();
      await container.read(outboxUploaderProvider).uploadPending();

      expect(await db.select(db.outboxItems).get(), isEmpty);
      final alert = await db.select(db.pickupAlerts).getSingle();
      expect(alert.childId, 'k1');
      expect(alert.reason, reason);
      // Each reason has its own explanation, not the general one
      expect(
        PickupAlertsBanner.reasonText(reason),
        isNot(PickupAlertsBanner.reasonText('Other')),
      );
    });
  }

  test('a release saved normally makes no alert', () async {
    online = true;

    await release();
    await container.read(outboxUploaderProvider).uploadPending();

    expect(await db.select(db.pickupAlerts).get(), isEmpty);
  });
}
