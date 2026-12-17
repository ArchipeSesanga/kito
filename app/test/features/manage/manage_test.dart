import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/manage/data/manage_repository.dart';
import 'package:kito/Features/manage/presentation/views/add_child_screen.dart';
import 'package:kito/Features/manage/presentation/views/manage.dart';
import 'package:kito/Features/manage/presentation/widgets/user_card.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/widgets/kito_button.dart';
import 'package:kito/i18n/strings.g.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_manage.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

const adminAt = MyMembership(
  centreId: 'c1',
  centreName: 'Little Stars',
  role: 'Admin',
);

void main() {
  late FakeManageRepository api;
  late ProviderContainer container;

  final people = [
    user('u1', 'Thandi Nkosi', ['Parent'], 2),
    user('u2', 'Sipho Dlamini', ['Practitioner']),
    user('u3', 'Lerato Mokoena', []),
  ];

  Future<void> pumpManage(
    WidgetTester tester, {
    List<MyMembership> roles = const [teacherAt],
    FakeManageRepository? fake,
  }) async {
    api = fake ?? FakeManageRepository(people);
    usePhone(tester);
    final router = GoRouter(
      initialLocation: '/manage',
      routes: [
        GoRoute(
          path: '/manage',
          builder: (context, state) => const Manage(),
          routes: [
            GoRoute(
              path: 'add',
              builder: (context, state) =>
                  AddChildScreen(parent: state.extra as ChosenParent?),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          manageRepositoryProvider.overrideWithValue(api),
          activeViewControllerProvider.overrideWith(
            () => FixedView((centreId: 'c1', role: ViewRole.practitioner)),
          ),
          meProvider.overrideWith((ref) async => me(roles)),
          syncControllerProvider.overrideWith(FakeSync.new),
        ],
        child: TranslationProvider(
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    container = ProviderScope.containerOf(tester.element(find.byType(Manage)));
    await tester.pumpAndSettle();
  }

  List<String> shownNames(WidgetTester tester) => [
    for (final card in tester.widgetList<UserCard>(find.byType(UserCard)))
      card.user.displayName,
  ];

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('the filter chips show the right users', (tester) async {
    await pumpManage(tester);

    expect(shownNames(tester), hasLength(3));
    expect(find.text('@thandi · 2 children'), findsOneWidget);

    await tapText(tester, 'Parents');
    expect(shownNames(tester), ['Thandi Nkosi']);
    await tapText(tester, 'Staff');
    expect(shownNames(tester), ['Sipho Dlamini']);
    await tapText(tester, 'Not linked');
    expect(shownNames(tester), ['Lerato Mokoena']);
    await tapText(tester, 'All');
    expect(shownNames(tester), hasLength(3));
  });

  testWidgets('more users load when scrolling to the end', (tester) async {
    await pumpManage(tester, fake: FakeManageRepository(people, pageSize: 2));

    expect(shownNames(tester), hasLength(3));
  });

  testWidgets('admin-only actions are hidden for a practitioner', (
    tester,
  ) async {
    await pumpManage(tester);

    await tapText(tester, 'Lerato Mokoena');

    expect(find.text('Add child for this user'), findsOneWidget);
    expect(find.text('Make staff'), findsNothing);
    expect(find.text('Remove staff'), findsNothing);
  });

  testWidgets('an admin sees Make staff and Remove staff', (tester) async {
    await pumpManage(tester, roles: [teacherAt, adminAt]);

    await tapText(tester, 'Lerato Mokoena');
    await tapText(tester, 'Make staff');
    expect(api.calls, ['makeStaff u3']);

    await tapText(tester, 'Sipho Dlamini');
    await tapText(tester, 'Remove staff');
    expect(api.calls, ['makeStaff u3', 'removeStaff u2']);
  });

  testWidgets('Remove from Kito asks first, then removes once', (tester) async {
    await pumpManage(tester);

    await tapText(tester, 'Thandi Nkosi');
    await tapText(tester, 'Remove from Kito');

    expect(find.textContaining('Their children stay'), findsOneWidget);
    expect(api.calls, isEmpty);

    await tapText(tester, 'Remove');
    expect(api.calls, ['removeParent u1']);
    expect(find.text('Removed from Kito'), findsOneWidget);
  });

  testWidgets('Cancel in the dialog removes nobody', (tester) async {
    await pumpManage(tester);

    await tapText(tester, 'Thandi Nkosi');
    await tapText(tester, 'Remove from Kito');
    await tapText(tester, 'Cancel');

    expect(api.calls, isEmpty);
  });

  testWidgets('Remove from Kito is only offered for parents', (tester) async {
    await pumpManage(tester);

    await tapText(tester, 'Lerato Mokoena');

    expect(find.text('Remove from Kito'), findsNothing);
  });

  Future<void> writeMessage(WidgetTester tester, String text) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      text,
    );
    await tapText(tester, 'Send');
  }

  testWidgets('Send a message sends the text to that user', (tester) async {
    await pumpManage(tester);
    await tapText(tester, 'Thandi Nkosi');
    await tapText(tester, 'Send a message');

    await tapText(tester, 'Send');
    expect(find.text('Write a message first.'), findsOneWidget);
    expect(api.sent, isEmpty);

    await writeMessage(tester, ' Closed on Friday ');

    expect(api.sent.single.toUserId, 'u1');
    expect(api.sent.single.text, 'Closed on Friday');
    expect(find.text('Message sent to Thandi Nkosi'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Send a message'), findsNothing); // the sheet closed too
  });

  testWidgets('a message that fails keeps its text, and its id on a retry', (
    tester,
  ) async {
    await pumpManage(tester);
    await tapText(tester, 'Thandi Nkosi');
    await tapText(tester, 'Send a message');

    api.offline = true;
    await writeMessage(tester, 'Hello');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);

    await tapText(tester, 'Send');
    expect(api.sent[1].id, api.sent[0].id);

    // Other words are another message
    api.offline = false;
    await writeMessage(tester, 'Hello again');
    expect(api.sent[2].id, isNot(api.sent[0].id));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('a teacher who is not a parent has no Messages tab, so no Send', (
    tester,
  ) async {
    await pumpManage(tester);
    await tapText(tester, 'Sipho Dlamini');

    expect(find.text('Add child for this user'), findsOneWidget);
    expect(find.text('Send a message'), findsNothing);
  });

  testWidgets('the Add flow calls the API once with the right body, then '
      'syncs', (tester) async {
    await pumpManage(tester);
    await tapText(tester, 'Thandi Nkosi');
    await tapText(tester, 'Add child for this user');

    // The parent is chosen already, so there is no search
    expect(find.text('Find the parent'), findsNothing);
    expect(find.text('@thandi'), findsOneWidget);
    KitoButton add() => tester.widget(find.widgetWithText(KitoButton, 'Add'));
    expect(add().onPressed, isNull);

    await tester.enterText(find.widgetWithText(TextField, 'First name'), 'Amo');
    await tester.enterText(
      find.widgetWithText(TextField, 'Last name'),
      ' Nkosi ',
    );
    await tester.pump();
    expect(add().onPressed, isNotNull); // the only class is chosen already

    await tester.tap(find.widgetWithText(KitoButton, 'Add'));
    await tester.pumpAndSettle();

    final body = api.added.single;
    expect(body.firstName, 'Amo');
    expect(body.lastName, 'Nkosi');
    expect(body.classGroupId, 'g1');
    expect(body.parentUserId, 'u1');
    expect(body.id, hasLength(36));
    expect(
      (container.read(syncControllerProvider.notifier) as FakeSync).synced,
      ['c1'],
    );
    expect(find.text('Child added'), findsOneWidget);
    expect(find.byType(AddChildScreen), findsNothing); // back on Manage
  });

  testWidgets('the Families tab lists parents with their children', (
    tester,
  ) async {
    await pumpManage(tester);

    await tapText(tester, 'Families');

    expect(find.text('Thandi Nkosi'), findsOneWidget);
    expect(find.text('Lesedi Nkosi'), findsOneWidget);
    expect(find.text('Sunflowers'), findsOneWidget);
    expect(find.text('Link another parent'), findsOneWidget);
    expect(find.text('Add another child'), findsOneWidget);
  });

  testWidgets('without signal, Manage says so and turns its buttons off', (
    tester,
  ) async {
    await pumpManage(
      tester,
      fake: FakeManageRepository(people)..offline = true,
    );

    expect(find.text('This needs signal'), findsWidgets);

    await tapText(tester, 'Families');
    final add = tester.widget<KitoButton>(
      find.widgetWithText(KitoButton, 'Add parent & child'),
    );
    expect(add.onPressed, isNull);
  });
}
