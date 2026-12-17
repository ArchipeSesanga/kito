import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/new_pick_up_code.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/Features/add/providers/my_delegates_provider.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/messages/presentation/views/messages.dart';
import 'package:kito/Features/messages/providers/my_messages_provider.dart';
import 'package:kito/Features/qr/presentation/views/pickup_scanner_screen.dart';
import 'package:kito/Features/register/presentation/views/register.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/manage/data/manage_repository.dart';
import 'package:kito/Features/manage/presentation/views/manage.dart';
import 'package:kito/Features/home/presentation/widgets/child_card.dart';
import 'package:kito/Features/home/presentation/widgets/not_linked.dart';
import 'package:kito/Features/home/presentation/widgets/pickup_card.dart';
import 'package:kito/Features/home/providers/my_children_provider.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/pickup/providers/pickup_checker_provider.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';
import 'package:kito/api/generated/pickup_codes/models/my_pickup_code.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/core/router/app_router.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../helpers/fake_auth.dart';
import '../helpers/fake_camera.dart';
import '../helpers/fake_data.dart';
import '../helpers/fake_view.dart';
import '../helpers/screen.dart';
import '../helpers/fake_manage.dart';

void main() {
  late FakeAuthServices auth;
  // What /me answers. A test can change it, then ask for /me again.
  late List<MyMembership> roles;

  Future<void> pumpApp(
    WidgetTester tester, {
    String at = '/home',
    bool signedIn = true,
    List<MyMembership> memberships = const [parentAt],
    List<MyPickupCode> codes = const [],
  }) async {
    usePhone(tester);
    useFakeCamera(tester);
    auth = FakeAuthServices(signedIn: signedIn);
    roles = memberships;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          activeViewStoreProvider.overrideWithValue(FakeViewStore()),
          meProvider.overrideWith((ref) async => me(roles)),
          myDelegatesProvider.overrideWith((ref) async => []),
          pickupCheckerProvider.overrideWith(
            (ref) async => throw StateError('no checker in this test'),
          ),
          myMessagesProvider.overrideWith((ref) async => []),
          myPickupCodesProvider.overrideWith((ref) async => codes),
          myChildrenProvider.overrideWith(
            (ref) async => me([parentAt]).children,
          ),
          todayChildrenProvider.overrideWith((ref, _) => Stream.value([])),
          pickupAlertsProvider.overrideWith((ref) => Stream.value([])),
          syncInfoProvider.overrideWith((ref) => Stream.value(null)),
          syncControllerProvider.overrideWith(FakeSync.new),
          manageRepositoryProvider.overrideWithValue(FakeManageRepository([])),
        ],
        child: TranslationProvider(
          child: const KitoApp(baseUrl: 'http://test'),
        ),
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

  Future<void> openMyChildren(WidgetTester tester) async {
    await tester.tap(find.text('My children'));
    await tester.pumpAndSettle();
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('a parent starts on Home with the four tabs', (tester) async {
    await pumpApp(tester);

    for (final label in ['Home', 'Add delegate', 'Messages', 'Account']) {
      expect(tab(label), findsOneWidget);
    }
    expect(selectedTab(tester), 0);
    expect(find.byType(Home), findsOneWidget);
  });

  testWidgets('choosing Français changes every tab straight away', (
    tester,
  ) async {
    await pumpApp(tester); // Home is open, and stays alive behind Account
    await tester.tap(tab('Account'));
    await tester.pumpAndSettle();

    final picker = find.byType(DropdownButton<AppLocale>);
    await tester.ensureVisible(picker);
    await tester.tap(picker);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français').last);
    await tester.pumpAndSettle();

    expect(tab('Compte'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);

    await tester.tap(tab('Accueil'));
    await tester.pumpAndSettle();
    expect(find.text('Mes enfants'), findsOneWidget);
    expect(find.text('My children'), findsNothing);
  });

  testWidgets('the tabs work on the pickup result screen', (tester) async {
    await pumpApp(tester, at: '/scan', memberships: const [teacherAt]);

    for (final (label, index) in [
      ('Register', 0),
      ('Scan', 1),
      ('Manage', 2),
      ('Account', 3),
    ]) {
      await tester.tap(tab('Scan'));
      await tester.pumpAndSettle();
      // Any scanned code is refused here, which opens the result screen
      tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
        BarcodeCapture(barcodes: [Barcode(rawValue: 'code $label')]),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PickupResultScreen), findsOneWidget);

      await tester.tap(tab(label));
      await tester.pumpAndSettle();

      expect(find.byType(PickupResultScreen), findsNothing);
      expect(selectedTab(tester), index, reason: label);
    }
  });

  testWidgets('each parent tab opens its screen', (tester) async {
    await pumpApp(tester);

    await tester.tap(tab('Add delegate'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 1);
    expect(find.byType(Add), findsOneWidget);

    await tester.tap(tab('Messages'));
    await tester.pumpAndSettle();
    expect(find.byType(Messages), findsOneWidget);

    await tester.tap(tab('Account'));
    await tester.pumpAndSettle();
    expect(selectedTab(tester), 3);
    expect(find.byType(Account), findsOneWidget);
  });

  testWidgets('a teacher starts on Register with four tabs', (tester) async {
    await pumpApp(tester, at: '/home', memberships: [teacherAt]);

    expect(find.byType(Register), findsOneWidget);
    for (final label in ['Register', 'Scan', 'Manage', 'Account']) {
      expect(tab(label), findsOneWidget);
    }
    expect(tab('Home'), findsNothing);

    await tester.tap(tab('Scan'));
    await tester.pumpAndSettle();
    expect(find.byType(PickupScannerScreen), findsOneWidget);

    await tester.tap(tab('Manage'));
    await tester.pumpAndSettle();
    expect(find.byType(Manage), findsOneWidget);
  });

  testWidgets('switching view goes to the first tab of the other screens', (
    tester,
  ) async {
    await pumpApp(tester, at: '/home', memberships: [teacherAt, parentAt]);
    await tester.tap(tab('Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Happy Feet'));
    await tester.pumpAndSettle();
    expect(find.byType(Home), findsOneWidget);
    expect(tab('Messages'), findsOneWidget);

    await tester.tap(tab('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Little Stars'));
    await tester.pumpAndSettle();
    expect(find.byType(Register), findsOneWidget);
  });

  testWidgets(
    'tapping a child opens the new code form, keeping the bottom bar',
    (tester) async {
      await pumpApp(tester);

      await openMyChildren(tester);
      await tester.tap(find.byType(ChildCard));
      await tester.pumpAndSettle();

      expect(find.byType(NewPickupCode), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(NewPickupCode), findsNothing);
      expect(find.byType(ChildCard), findsOneWidget);
    },
  );

  testWidgets('tapping a code to fetch opens that code', (tester) async {
    final code = MyPickupCode(
      id: 'p1',
      childId: 'k1',
      childFirstName: 'Amo',
      centreName: 'Happy Feet',
      collectorName: 'Thandi Nkosi',
      youCollect: true,
      qrToken: 'token',
      backupCode: 'KT-4F7Q9X',
      validFrom: DateTime.utc(2026, 12, 14, 13),
      validUntil: DateTime.utc(2026, 12, 14, 16),
    );
    await pumpApp(tester, codes: [code]);

    await tester.tap(find.byType(PickupCard));
    await tester.pumpAndSettle();

    final view = tester.widget<PickUpCodeView>(find.byType(PickUpCodeView));
    expect(view.childName, 'Amo');
    expect(view.backupCode, 'KT-4F7Q9X');
    expect(view.validUntil, '18:00');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('the Android back button does nothing', (tester) async {
    await pumpApp(tester);
    await openMyChildren(tester);
    await tester.tap(find.byType(ChildCard));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute(); // what Android's back button does
    await tester.pumpAndSettle();

    expect(find.byType(NewPickupCode), findsOneWidget);
  });

  testWidgets('tapping Home again returns to the first Home screen', (
    tester,
  ) async {
    await pumpApp(tester, at: '/home/pickupCode/k1');

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();

    expect(find.byType(NewPickupCode), findsNothing);
  });

  testWidgets('the camera is removed when leaving the Scan tab', (
    tester,
  ) async {
    await pumpApp(tester, at: '/scan', memberships: [teacherAt]);
    expect(find.byType(MobileScanner), findsOneWidget);

    await tester.tap(tab('Register'));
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
    expect(find.byType(Home), findsOneWidget);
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

    expect(find.byType(Home), findsOneWidget);
  });

  for (final path in ['/login', '/signup']) {
    testWidgets('$path has no bottom bar', (tester) async {
      await pumpApp(tester, at: path, signedIn: false);

      expect(find.byType(NavigationBar), findsNothing);
    });
  }

  testWidgets('with no crèche, Home opens and My children shows the App ID', (
    tester,
  ) async {
    await pumpApp(tester, at: '/login', memberships: []);

    expect(find.byType(Home), findsOneWidget);
    expect(tab('Account'), findsOneWidget);
    expect(find.byType(NotLinked), findsNothing); // To fetch comes first

    await openMyChildren(tester);
    expect(find.byType(NotLinked), findsOneWidget);
    expect(find.text("You're not linked to a crèche yet"), findsOneWidget);
    expect(find.text('@thandi1'), findsOneWidget);
  });

  testWidgets('Check again shows the children once a crèche adds you', (
    tester,
  ) async {
    await pumpApp(tester, at: '/home', memberships: []);
    await openMyChildren(tester);

    roles = [parentAt]; // the crèche added a child for this user
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();

    expect(find.byType(NotLinked), findsNothing);
    expect(find.byType(ChildCard), findsOneWidget);
  });

  testWidgets('someone made a teacher moves to Register by themselves', (
    tester,
  ) async {
    await pumpApp(tester, at: '/home', memberships: []);

    roles = [teacherAt];
    await tester.pump(homeRefreshEvery);
    await tester.pumpAndSettle();

    expect(find.byType(Register), findsOneWidget);
  });
}
