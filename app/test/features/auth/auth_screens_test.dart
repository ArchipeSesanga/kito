import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/auth/presentation/widgets/auth_text_field.dart';

import '../../helpers/screen.dart';

void main() {
  List<TextField> fields(WidgetTester tester) =>
      tester.widgetList<TextField>(find.byType(TextField)).toList();

  group('password eye', () {
    testWidgets('shows and hides the password', (tester) async {
      await pumpScreen(tester, const Login());

      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(fields(tester).last.obscureText, isFalse);

      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();
      expect(fields(tester).last.obscureText, isTrue);
    });

    testWidgets('each Signup password has its own', (tester) async {
      await pumpScreen(tester, const Signup());
      expect(find.byTooltip('Show password'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Show password').first);
      await tester.pump();

      expect(fields(tester).map((field) => field.obscureText), [
        false,
        false,
        false,
        true,
      ]);
    });
  });

  group('Login', () {
    testWidgets('has email and password fields and three buttons', (
      tester,
    ) async {
      await pumpScreen(tester, const Login());

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.text('or'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with Apple'), findsOneWidget);
    });

    testWidgets('hides the password but not the email', (tester) async {
      await pumpScreen(tester, const Login());

      final [email, password] = fields(tester);
      expect(email.obscureText, isFalse);
      expect(email.keyboardType, TextInputType.emailAddress);
      expect(password.obscureText, isTrue);
    });

    testWidgets('accepts typing', (tester) async {
      await pumpScreen(tester, const Login());

      await tester.enterText(
        find.widgetWithText(AuthTextField, 'Email'),
        'parent@example.com',
      );

      expect(find.text('parent@example.com'), findsOneWidget);
    });
  });

  group('Signup', () {
    testWidgets('has four fields, two of them hidden', (tester) async {
      await pumpScreen(tester, const Signup());

      for (final hint in [
        'Full name',
        'Email',
        'Password',
        'Confirm password',
      ]) {
        expect(find.text(hint), findsOneWidget);
      }
      expect(fields(tester).map((field) => field.obscureText), [
        false,
        false,
        true,
        true,
      ]);
      expect(find.text('Sign up'), findsOneWidget);
    });

    testWidgets('the log in link opens Login', (tester) async {
      await pumpScreen(tester, const Signup());

      final link = find.text('Already have an account? Log in');
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(find.byType(Login), findsOneWidget);
    });
  });
}
