import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/core/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/screen.dart';

void main() {
  late FakeAuthServices auth;
  late List<Object?> saved; // the profiles sent to the API

  setUp(() {
    auth = FakeAuthServices();
    saved = [];
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) async => null as UserCredential?);
  });

  /// Answers every request with a saved profile, without a server.
  Dio fakeApi() => Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          saved.add(jsonDecode(options.data as String));
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: <String, Object?>{
                'id': '1',
                'displayName': 'Thandi Nkosi',
                'appId': 'thandi1',
                'memberships': <Object?>[],
                'children': <Object?>[],
                'collectors': <Object?>[],
              },
            ),
          );
        },
      ),
    );

  Future<void> submit(
    WidgetTester tester, {
    String name = ' Thandi Nkosi ',
    String appId = 'thandi1',
    String email = 'parent@example.com',
    String password = 'secret123',
    String confirm = 'secret123',
  }) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          dioProvider.overrideWithValue(fakeApi()),
        ],
        child: TranslationProvider(child: const MaterialApp(home: Signup())),
      ),
    );
    for (final (hint, text) in [
      ('Full name', name),
      ('App ID (e.g. thandi1)', appId),
      ('Email', email),
      ('Password', password),
      ('Confirm password', confirm),
    ]) {
      await tester.enterText(find.widgetWithText(AuthTextField, hint), text);
    }
    await tester.ensureVisible(find.text('Sign up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign up'));
    await tester.pump();
  }

  testWidgets('creates the account with the trimmed email', (tester) async {
    await submit(tester, email: ' parent@example.com ');

    verify(() => auth.signUpWithEmail('parent@example.com', 'secret123'))
        .called(1);
    await tester.pumpAndSettle();
    expect(saved, [
      {'displayName': 'Thandi Nkosi', 'appId': 'thandi1'},
    ]);
  });

  testWidgets('shows a spinner while waiting', (tester) async {
    final waiting = Completer<UserCredential?>();
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) => waiting.future);

    await submit(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.enabled, isFalse);

    waiting.complete(null);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('stops when the passwords do not match', (tester) async {
    await submit(tester, confirm: 'different');

    expect(find.text('The passwords do not match.'), findsOneWidget);
    verifyNever(() => auth.signUpWithEmail(any(), any()));
  });

  testWidgets('stops when a field is empty', (tester) async {
    await submit(tester, email: '');

    expect(find.text('Please enter your email and password.'), findsOneWidget);
    verifyNever(() => auth.signUpWithEmail(any(), any()));
  });

  for (final (missing, name, appId) in [
    ('name', ' ', 'thandi1'),
    ('App ID', 'Thandi Nkosi', ' '),
  ]) {
    testWidgets('stops when the $missing is empty', (tester) async {
      await submit(tester, name: name, appId: appId);

      expect(
        find.text('Please enter your name and an App ID.'),
        findsOneWidget,
      );
      verifyNever(() => auth.signUpWithEmail(any(), any()));
    });
  }

  testWidgets('shows the error from the service', (tester) async {
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) async => throw Exception('This email is taken.'));

    await submit(tester);
    await tester.pump();

    expect(find.text('This email is taken.'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget); // usable again
  });
}
