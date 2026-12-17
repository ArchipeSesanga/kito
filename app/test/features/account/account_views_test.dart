import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/account/presentation/widgets/centre_tile.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';
import 'package:kito/i18n/strings.g.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

void main() {
  late FakeViewStore store;

  Future<void> pumpAccount(
    WidgetTester tester,
    List<MyMembership> memberships,
  ) async {
    store = FakeViewStore();
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(
            FakeAuthServices(signedIn: true),
          ),
          activeViewStoreProvider.overrideWithValue(store),
          meProvider.overrideWith((ref) async => me(memberships)),
        ],
        child: TranslationProvider(child: const MaterialApp(home: Account())),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder checkIn(String centre) => find.descendant(
    of: find.widgetWithText(CentreTile, centre),
    matching: find.byIcon(Icons.check),
  );

  testWidgets('shows one tile per membership', (tester) async {
    await pumpAccount(tester, [teacherAt, parentAt]);

    expect(find.byType(CentreTile), findsNWidgets(2));
    expect(find.text('You are: Teacher'), findsOneWidget);
    expect(find.text('You are: Parent'), findsOneWidget);
    expect(find.text('@thandi1'), findsOneWidget);
    expect(checkIn('Little Stars'), findsOneWidget);
    expect(checkIn('Happy Feet'), findsNothing);
  });

  testWidgets('tapping another tile switches the view', (tester) async {
    await pumpAccount(tester, [teacherAt, parentAt]);

    await tester.tap(find.text('Happy Feet'));
    await tester.pumpAndSettle();

    expect(checkIn('Happy Feet'), findsOneWidget);
    expect(checkIn('Little Stars'), findsNothing);
    expect(store.value, 'parent|c2');
  });

  testWidgets('a teacher who is also a parent can flip the switch', (
    tester,
  ) async {
    await pumpAccount(tester, [teacherAt, parentAt]);
    bool isOn() => tester.widget<Switch>(find.byType(Switch)).value;
    expect(isOn(), isTrue); // teacher is the starting view

    await tester.tap(find.text('Teacher view'));
    await tester.pumpAndSettle();
    expect(isOn(), isFalse);
    expect(store.value, 'parent|c2');

    await tester.tap(find.text('Teacher view'));
    await tester.pumpAndSettle();
    expect(store.value, 'practitioner|c1');
  });

  testWidgets('one membership has no switch', (tester) async {
    await pumpAccount(tester, [parentAt]);

    expect(find.byIcon(Icons.check), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(
      tester.widget<CentreTile>(find.byType(CentreTile)).onTap,
      isNull,
    );
  });
}
