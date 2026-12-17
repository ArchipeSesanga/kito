import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/presentation/widgets/log_out_button.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/log_out.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/profile_picture/data/picture_storage.dart';
import 'package:kito/Features/profile_picture/providers/my_picture_provider.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/core/outbox/outbox_items.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_key_store.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/language/language_settings.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_picture_storage.dart';
import '../../helpers/fake_view.dart';

class MockDbKeyStore extends Mock implements DbKeyStore {}

/// Accepts every upload, or has no signal.
class _FakeServer implements HttpClientAdapter {
  bool online = true;
  int uploads = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!online) throw const SocketException('offline');
    uploads++;
    return ResponseBody.fromString(
      jsonEncode({
        'accepted': [for (final e in options.data as List) (e as Map)['id']],
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Pretends that records for 2 children could not be sent.
class _UnsentLogOut extends LogOutController {
  final calls = <bool>[]; // discardUnsent, for each call

  @override
  Future<int> logOut({bool discardUnsent = false}) async {
    calls.add(discardUnsent);
    return discardUnsent ? 0 : 2;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('logging out', () {
    late FakeAuthServices auth;
    late MockDbKeyStore keys;
    late AppDatabase db;
    late _FakeServer server;
    late ProviderContainer container;

    setUp(() {
      // Stands in for the phone's app folder
      final folder = Directory.systemTemp.createTempSync('kito_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => folder.path,
          );

      auth = FakeAuthServices(signedIn: true);
      keys = MockDbKeyStore();
      when(auth.signOut).thenAnswer((_) async {});
      when(keys.delete).thenAnswer((_) async {});
      db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      server = _FakeServer();

      container = ProviderContainer.test(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dbKeyStoreProvider.overrideWithValue(keys),
          activeViewStoreProvider.overrideWithValue(
            FakeViewStore('practitioner|c1'),
          ),
          appDatabaseProvider.overrideWith((ref) => db),
          dioProvider.overrideWithValue(Dio()..httpClientAdapter = server),
        ],
      );
    });

    /// A check-in that has not been uploaded.
    Future<void> checkInWaiting() => db
        .into(db.outboxItems)
        .insert(
          attendanceOutboxItem(
            id: 'e1',
            childId: 'k1',
            type: 'CheckIn',
            at: DateTime.utc(2026, 12, 14, 6),
            deviceId: 'phone-1',
          ),
        );

    LogOutController controller() => container.read(logOutProvider.notifier);

    test('keeps the chosen language', () async {
      await changeLanguage(AppLocale.fr);

      expect(await controller().logOut(), 0);

      verify(auth.signOut).called(1);
      // As if the app was opened again
      LocaleSettings.setLocaleSync(AppLocale.en);
      await loadSavedLanguage();
      expect(LocaleSettings.currentLocale, AppLocale.fr);
    });

    test('works once while the Register tab is hidden', () async {
      // What Register listens to, paused like a hidden tab
      final streams = [
        container.listen(todayChildrenProvider('c1'), (_, _) {}),
        container.listen(syncInfoProvider, (_, _) {}),
        container.listen(pickupAlertsProvider, (_, _) {}),
      ];
      // Lets the streams start before they are paused
      await Future<void>.delayed(const Duration(milliseconds: 200));
      for (final stream in streams) {
        stream.pause();
      }

      final first = controller().logOut();
      final second = controller().logOut(); // an impatient second tap
      // Without the timeout, a hang would only fail after 30 seconds
      await Future.wait([first, second]).timeout(const Duration(seconds: 3));

      verify(keys.delete).called(1);
      verify(auth.signOut).called(1);
      expect(container.read(logOutProvider), isFalse);
    });

    test('sends what is waiting first', () async {
      await checkInWaiting();

      expect(await controller().logOut(), 0);

      expect(server.uploads, 1);
      verify(auth.signOut).called(1);
    });

    test('a picture is sent first, but never blocks logging out', () async {
      final storage = FakePictureStorage()..online = false;
      final container = ProviderContainer.test(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dbKeyStoreProvider.overrideWithValue(keys),
          activeViewStoreProvider.overrideWithValue(FakeViewStore('parent|c1')),
          appDatabaseProvider.overrideWith((ref) => db),
          pictureStorageProvider.overrideWithValue(storage),
        ],
      );
      await container
          .read(myPictureProvider.notifier)
          .change(Uint8List.fromList([1]));
      await container.read(myPictureProvider.notifier).uploadWaiting();
      final tries = storage.tries;

      expect(await container.read(logOutProvider.notifier).logOut(), 0);

      expect(storage.tries, greaterThan(tries));
      verify(auth.signOut).called(1);
    });

    test('without signal nothing is deleted, unless told to', () async {
      await checkInWaiting();
      server.online = false;

      expect(await controller().logOut(), 1); // one child

      expect(await db.select(db.outboxItems).get(), hasLength(1));
      verifyNever(keys.delete);
      verifyNever(auth.signOut);
      expect(container.read(logOutProvider), isFalse); // can try again

      expect(await controller().logOut(discardUnsent: true), 0);
      verify(keys.delete).called(1);
      verify(auth.signOut).called(1);
    });
  });

  group('the warning', () {
    late _UnsentLogOut controller;

    Future<void> tapLogOut(WidgetTester tester) async {
      controller = _UnsentLogOut();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [logOutProvider.overrideWith(() => controller)],
          child: TranslationProvider(
            child: const MaterialApp(home: Scaffold(body: LogOutButton())),
          ),
        ),
      );
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 children'), findsOneWidget);
    }

    testWidgets('Stay logged in changes nothing', (tester) async {
      await tapLogOut(tester);

      await tester.tap(find.text('Stay logged in'));
      await tester.pumpAndSettle();

      expect(controller.calls, [false]);
    });

    testWidgets('Log out anyway logs out', (tester) async {
      await tapLogOut(tester);

      await tester.tap(find.text('Log out anyway'));
      await tester.pumpAndSettle();

      expect(controller.calls, [false, true]);
    });
  });
}
