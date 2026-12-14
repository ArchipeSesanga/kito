import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/providers/release_controller.dart';
import 'package:kito/Features/register/providers/outbox_uploader.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/sa_time.dart';

import '../../helpers/fake_data.dart';

void main() {
  final now = DateTime.utc(2026, 12, 14, 12);
  late AppDatabase db;
  late bool online;
  late List<String> sent; // the paths the phone posted to
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    online = false;
    sent = [];
    final dio = Dio()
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
                        {'id': id, 'outcome': 'Saved'},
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
}
