import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/home/presentation/widgets/child_card.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/core/router/app_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../helpers/fake_auth.dart';
import '../helpers/fake_camera.dart';
import '../helpers/screen.dart';

void main() {
  late FakeAuthServices auth;

  Future<void> pumpApp(
    WidgetTester tester, {
    String at = '/home',
    bool signedIn = true,
  }) async {
    usePhone(tester);
    useFakeCamera(tester);
    auth = FakeAuthServices(signedIn: signedIn);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(auth)],
        child: const KitoApp(baseUrl: 'http://test'),
      ),
    );
    ProviderScope.containerOf(tester.element(find.byType(KitoApp)))
        .read(appRouterProvider)
        .go(at);
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('starts on Home with the four tabs', (tester) async {
    await pumpApp(tester);

    for (final label in ['Home', 'Add', 'QR code', 'Account']) {
      expect(tab(label), findsOneWidget);
    }
    expect(selectedTab(tester), 0);
    expect(find.byType(ChildCard), findsOneWidget);
  });

  testWidgets('each tab opens its screen', (tester) async {
    await pumpApp(tester);

    await tester.tap(tab('Add'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 1);
    expect(find.text('Add'), findsNWidgets(2)); // tab and screen

    await tester.tap(tab('QR code'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 2);
    expect(find.text('Scan pickup code'), findsOneWidget);

    await tester.tap(tab('Account'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 3);
    expect(find.text('Account'), findsNWidgets(2));
  });

  testWidgets('tapping a child opens the pickup code, keeping the bottom bar', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byType(ChildCard));
    await tester.pumpAndSettle();

    expect(find.byType(PickUpCodeView), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(PickUpCodeView), findsNothing);
    expect(find.byType(ChildCard), findsOneWidget);
  });

  testWidgets('the Android back button does nothing', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(ChildCard));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute(); // what Android's back button does
    await tester.pumpAndSettle();

    expect(find.byType(PickUpCodeView), findsOneWidget);
  });

  testWidgets('tapping Home again returns to the first Home screen', (
    tester,
  ) async {
    await pumpApp(tester, at: '/home/pickupCodeView');

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();

    expect(find.byType(PickUpCodeView), findsNothing);
  });

  testWidgets('the camera is removed when leaving the QR tab', (tester) async {
    await pumpApp(tester, at: '/qr');
    expect(find.byType(MobileScanner), findsOneWidget);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();

    expect(find.byType(MobileScanner, skipOffstage: false), findsNothing);
  });

  testWidgets('signed out, the app shows Login', (tester) async {
    await pumpApp(tester, signedIn: false);

    expect(find.byType(Login), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('signing in goes Home, and signing out returns to Login', (
    tester,
  ) async {
    await pumpApp(tester, at: '/login', signedIn: false);

    auth.setSignedIn(true);
    await tester.pumpAndSettle();
    expect(find.byType(ChildCard), findsOneWidget);
    expect(find.byType(Login), findsNothing);

    auth.setSignedIn(false);
    await tester.pumpAndSettle();
    expect(find.byType(Login), findsOneWidget);
  });

  testWidgets('the links move between Login and Sign up', (tester) async {
    await pumpApp(tester, at: '/login', signedIn: false);

    Future<void> follow(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await follow("Don't have an account? Sign up");
    expect(find.byType(Signup), findsOneWidget);

    await follow('Already have an account? Log in');
    expect(find.byType(Login), findsOneWidget);
    expect(find.byType(Signup), findsNothing);
  });

  testWidgets('a signed-in user skips Login', (tester) async {
    await pumpApp(tester, at: '/login');

    expect(find.byType(ChildCard), findsOneWidget);
  });

  for (final path in ['/login', '/signup']) {
    testWidgets('$path has no bottom bar', (tester) async {
      await pumpApp(tester, at: path, signedIn: false);

      expect(find.byType(NavigationBar), findsNothing);
    });
  }
}
