import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/screen.dart';

void main() {
  late FakeAuthServices auth;

  setUp(() {
    auth = FakeAuthServices();
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) async => null as UserCredential?);
  });

  Future<void> submit(
    WidgetTester tester, {
    String email = 'parent@example.com',
    String password = 'secret123',
    String confirm = 'secret123',
  }) async {
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: const MaterialApp(home: Signup()),
      ),
    );
    for (final (hint, text) in [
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

  testWidgets('shows the error from the service', (tester) async {
    when(() => auth.signUpWithEmail(any(), any()))
        .thenAnswer((_) async => throw Exception('This email is taken.'));

    await submit(tester);
    await tester.pump();

    expect(find.text('This email is taken.'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget); // usable again
  });
}
