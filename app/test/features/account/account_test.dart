import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/screen.dart';

void main() {
  late FakeAuthServices auth;

  Future<void> pumpAccount(WidgetTester tester) {
    auth = FakeAuthServices(signedIn: true);
    usePhone(tester);
    return tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: const MaterialApp(home: Account()),
      ),
    );
  }

  testWidgets('shows the app bar and placeholder', (tester) async {
    await pumpAccount(tester);

    expect(find.byType(KitoAppBar), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });

  testWidgets('Log out signs out', (tester) async {
    await pumpAccount(tester);
    when(auth.signOut).thenAnswer((_) async {});

    await tester.tap(find.text('Log out'));

    verify(auth.signOut).called(1);
  });
}
