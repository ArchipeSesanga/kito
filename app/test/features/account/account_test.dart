import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_key_store.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

class MockDbKeyStore extends Mock implements DbKeyStore {}

void main() {
  late FakeAuthServices auth;
  late MockDbKeyStore keys;
  late FakeViewStore view;

  Future<void> pumpAccount(WidgetTester tester, {bool verified = true}) {
    auth = FakeAuthServices(signedIn: true)..verified = verified;
    keys = MockDbKeyStore();
    view = FakeViewStore('parent|c2');
    when(keys.delete).thenAnswer((_) async {});
    usePhone(tester);
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dbKeyStoreProvider.overrideWithValue(keys),
          activeViewStoreProvider.overrideWithValue(view),
          appDatabaseProvider.overrideWith(
            (ref) => AppDatabase(NativeDatabase.memory()),
          ),
          meProvider.overrideWith(
            (ref) async => const MeResponse(
              id: '1',
              displayName: 'Thandi Nkosi',
              appId: 'thandi1',
              memberships: [],
              children: [],
              collectors: [],
            ),
          ),
        ],
        child: TranslationProvider(child: const MaterialApp(home: Account())),
      ),
    );
  }

  testWidgets('shows the app bar and the name', (tester) async {
    await pumpAccount(tester);
    await tester.pump(); // lets the profile arrive

    expect(find.byType(KitoAppBar), findsOneWidget);
    expect(find.text('Thandi Nkosi'), findsOneWidget);
  });

  for (final (type, message) in [
    (DioExceptionType.connectionError, "Can't connect to the server"),
    (DioExceptionType.connectionTimeout, "Can't connect to the server"),
    (DioExceptionType.badResponse, 'Could not load your profile'),
  ]) {
    testWidgets('${type.name} says "$message"', (tester) async {
      usePhone(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authServiceProvider.overrideWithValue(
              FakeAuthServices(signedIn: true),
            ),
            activeViewStoreProvider.overrideWithValue(FakeViewStore()),
            meProvider.overrideWithValue(
              AsyncError(
                DioException(requestOptions: RequestOptions(), type: type),
                StackTrace.empty,
              ),
            ),
          ],
          child: TranslationProvider(child: const MaterialApp(home: Account())),
        ),
      );
      await tester.pump();

      expect(find.text(message), findsOneWidget);
    });
  }

  testWidgets('a verified email shows no reminder', (tester) async {
    await pumpAccount(tester);
    await tester.pump();

    expect(find.text('Verify your email'), findsNothing);
  });

  testWidgets('an unverified email can be sent a link', (tester) async {
    await pumpAccount(tester, verified: false);
    when(auth.sendEmailVerification).thenAnswer((_) async {});
    await tester.pump();

    await tester.tap(find.text('Send verification email'));
    await tester.pump();

    verify(auth.sendEmailVerification).called(1);
    expect(find.textContaining('Email sent'), findsOneWidget);
  });

  testWidgets('the reminder goes once the link has been tapped', (
    tester,
  ) async {
    await pumpAccount(tester, verified: false);
    when(auth.refreshEmailVerification)
        .thenAnswer((_) async => auth.verified = true);
    await tester.pump();

    await tester.tap(find.text("I've verified my email"));
    await tester.pumpAndSettle();

    expect(find.text('Verify your email'), findsNothing);
  });

  testWidgets('Log out wipes the local data, then signs out', (tester) async {
    // Stands in for the phone's app folder
    final folder = Directory.systemTemp.createTempSync('kito_test');
    final database = File('${folder.path}/kito.db')..writeAsStringSync('data');
    addTearDown(() => folder.deleteSync(recursive: true));
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => folder.path,
    );

    await pumpAccount(tester);
    when(auth.signOut).thenAnswer((_) async {});

    // runAsync lets the real file deletes finish
    await tester.runAsync(() async {
      await tester.tap(find.text('Log out'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });

    expect(database.existsSync(), isFalse);
    expect(view.value, isNull); // the active view is forgotten
    verifyInOrder([keys.delete, auth.signOut]);
  });
}
