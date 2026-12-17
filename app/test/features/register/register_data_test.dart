import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/register/providers/register_controller.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/core/outbox/outbox_uploader.dart';

/// Answers every request with the same JSON.
class _FakeServer implements HttpClientAdapter {
  Map<String, Object?>? body; // the sync answer. Null means "no signal"
  final uploaded = <Map>[]; // attendance events received
  Future<void>? wait; // if set, the answer comes only after this

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await wait;
    if (body == null) throw const FormatException('offline');
    var answer = body!;
    if (options.method == 'POST') {
      // Like the real API: only JSON is accepted
      if (options.contentType != Headers.jsonContentType) {
        return ResponseBody.fromString('', 415);
      }
      final events = (options.data as List).cast<Map>();
      uploaded.addAll(events);
      answer = {
        'accepted': [for (final e in events) e['id']],
      };
    }
    return ResponseBody.fromString(
      jsonEncode(answer),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final now = DateTime.utc(2026, 12, 14, 6);
  late AppDatabase db;
  late _FakeServer server;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    server = _FakeServer();
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWith((ref) => db),
        dioProvider.overrideWithValue(Dio()..httpClientAdapter = server),
        clockProvider.overrideWithValue(() => now),
        deviceIdProvider.overrideWith((ref) async => 'phone-1'),
      ],
    );
  });
  tearDown(() => db.close());

  Map<String, Object?> serverHas(String status) => {
    'serverTime': now.toIso8601String(),
    'children': [
      {
        'id': 'k1',
        'firstName': 'Amo',
        'lastName': 'Test',
        'classGroupId': 'g1',
        'className': 'Sunflowers',
        'todayStatus': status, // a word, as the API sends it
        'lastEventAt': null,
      },
    ],
    'cancelledPickupCodeIds': ['code-1'],
  };

  Future<void> sync() =>
      container.read(syncControllerProvider.notifier).sync('c1');
  Future<CachedChild> amo() => db.select(db.children).getSingle();

  test('sync saves the children, cancelled codes and sync time', () async {
    server.body = serverHas(DayStatus.notHere);

    await sync();

    expect((await amo()).todayStatus, DayStatus.notHere);
    expect(await db.select(db.cancelledCodes).get(), hasLength(1));
    expect((await db.select(db.syncInfo).getSingle()).centreId, 'c1');
    expect(container.read(syncControllerProvider), isFalse);
  });

  test('the register lists every class, by class and then name', () async {
    Map<String, Object?> kid(String id, String name, String className) => {
      'id': id,
      'firstName': name,
      'lastName': 'Test',
      'classGroupId': className,
      'className': className,
      'todayStatus': DayStatus.notHere,
      'lastEventAt': null,
    };
    server.body = {
      ...serverHas(DayStatus.notHere),
      'children': [
        kid('k1', 'Zola', 'Butterflies'),
        kid('k2', 'Amo', 'Sunflowers'),
        kid('k3', 'Bongi', 'Butterflies'),
      ],
    };
    await sync();

    // Listened to, so the provider stays alive while it loads
    final listening = container.listen(todayChildrenProvider('c1'), (_, _) {});
    addTearDown(listening.close);
    final shown = await container.read(todayChildrenProvider('c1').future);

    expect(
      [for (final c in shown) '${c.className} ${c.firstName}'],
      ['Butterflies Bongi', 'Butterflies Zola', 'Sunflowers Amo'],
    );
  });

  test('a failed sync keeps the old data and says it failed', () async {
    server.body = serverHas(DayStatus.isIn);
    await sync();

    server.body = null;
    await sync();

    expect((await amo()).todayStatus, DayStatus.isIn);
    expect(container.read(syncControllerProvider), isTrue);
  });

  test(
    'a sync that ends after logging out is not saved for the next user',
    () async {
      final answer = Completer<void>();
      server
        ..body = serverHas(DayStatus.isIn)
        ..wait = answer.future;
      final syncing = sync();
      await pumpEventQueue(); // now waiting for the server

      // Logging out closes this database, and the next login gets a new one
      final old = db;
      db = AppDatabase(NativeDatabase.memory());
      await old.close();
      container.invalidate(appDatabaseProvider);
      container.read(appDatabaseProvider);
      answer.complete();
      await syncing;

      expect(await db.select(db.children).get(), isEmpty);
      expect(await db.select(db.syncInfo).get(), isEmpty);
    },
  );

  test('check in and check out update the local status', () async {
    server.body = serverHas(DayStatus.notHere);
    await sync();
    final register = container.read(registerControllerProvider.notifier);

    await register.checkIn('k1');
    expect((await amo()).todayStatus, DayStatus.isIn);
    expect((await amo()).lastEventAt?.toUtc(), now);

    await register.checkOut('k1');
    expect((await amo()).todayStatus, DayStatus.goneHome);
  });

  test('a later sync does not undo a check-in made on this phone', () async {
    server.body = serverHas(DayStatus.notHere);
    await sync();
    await container.read(registerControllerProvider.notifier).checkIn('k1');

    await sync();

    expect((await amo()).todayStatus, DayStatus.isIn);
  });

  Future<List<OutboxItem>> outbox() => db.select(db.outboxItems).get();
  Future<void> upload() =>
      container.read(outboxUploaderProvider).uploadPending();

  test('a check-in is uploaded and leaves the outbox', () async {
    server.body = serverHas(DayStatus.notHere);
    await sync();

    await container.read(registerControllerProvider.notifier).checkIn('k1');
    await upload();

    expect(server.uploaded.single['type'], 'CheckIn');
    expect(server.uploaded.single['childId'], 'k1');
    expect(server.uploaded.single['deviceId'], 'phone-1');
    expect(await outbox(), isEmpty);
  });

  test('with no signal it waits in the outbox until the next sync', () async {
    server.body = serverHas(DayStatus.notHere);
    await sync();
    server.body = null;

    await container.read(registerControllerProvider.notifier).checkIn('k1');
    await upload();

    final waiting = (await outbox()).single;
    expect(waiting.childId, 'k1');
    expect(waiting.lastError, 'No connection');

    server.body = serverHas(DayStatus.isIn);
    await sync();

    expect(await outbox(), isEmpty);
  });
}
