import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/home/presentation/widgets/child_card.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/core/router/app_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../helpers/fake_camera.dart';
import '../helpers/screen.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, {String at = '/home'}) async {
    usePhone(tester);
    useFakeCamera(tester);
    appRouter.go(at); // the router is shared, so reset it for each test
    await tester.pumpWidget(
      const ProviderScope(child: KitoApp(baseUrl: 'http://test')),
    );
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

  for (final path in ['/login', '/signup']) {
    testWidgets('$path has no bottom bar', (tester) async {
      await pumpApp(tester, at: path);

      expect(find.byType(NavigationBar), findsNothing);
    });
  }
}
