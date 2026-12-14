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
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/sa_time.dart';

/// Answers every request with the same JSON.
class _FakeServer implements HttpClientAdapter {
  Map<String, Object?>? body; // null means "no signal"

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (body == null) throw const FormatException('offline');
    return ResponseBody.fromString(
      jsonEncode(body),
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

  test('a failed sync keeps the old data and says it failed', () async {
    server.body = serverHas(DayStatus.isIn);
    await sync();

    server.body = null;
    await sync();

    expect((await amo()).todayStatus, DayStatus.isIn);
    expect(container.read(syncControllerProvider), isTrue);
  });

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
}
