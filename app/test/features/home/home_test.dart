import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/collectors/data/collector_repository.dart';
import 'package:kito/Features/collectors/data/collector_request.dart';
import 'package:kito/api/generated/me/models/my_child.dart';
import 'package:kito/api/generated/pickup_codes/models/my_pickup_code.dart';
import 'package:kito/Features/collectors/presentation/widgets/collector_request_card.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/home/presentation/widgets/check_time.dart';
import 'package:kito/Features/home/presentation/widgets/child_header.dart';
import 'package:kito/Features/home/presentation/widgets/badge_tab_label.dart';
import 'package:kito/Features/home/providers/my_children_provider.dart';
import 'package:kito/core/app_colors.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/screen.dart';

/// One waiting request, without calling the API.
class FakeRequests extends Fake implements CollectorRepository {
  @override
  Future<List<CollectorRequest>> pending() async => [
    CollectorRequest(
      id: 'r1',
      parentName: 'Myrsa Test',
      createdAt: DateTime.utc(2026, 12, 14, 9),
    ),
  ];
}

void main() {
  MyPickupCode code(String childName, {required bool youCollect}) =>
      MyPickupCode(
        id: childName,
        childId: 'k1',
        childFirstName: childName,
        centreName: 'Happy Feet',
        collectorName: 'Sipho',
        youCollect: youCollect,
        qrToken: 'token',
        backupCode: 'KT-4F7Q9X',
        validFrom: DateTime.utc(2026, 12, 14, 13),
        validUntil: DateTime.utc(2026, 12, 14, 16),
      );

  group('Home', () {
    Future<void> pumpHome(
      WidgetTester tester, {
      List<MyPickupCode> codes = const [],
      List<MyChild>? children,
    }) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            meProvider.overrideWith((ref) async => me([parentAt])),
            myPickupCodesProvider.overrideWith((ref) async => codes),
            myChildrenProvider.overrideWith(
              // A copy, so a refresh sees what the test changed
              (ref) async => [...children ?? me([parentAt]).children],
            ),
            collectorRepositoryProvider.overrideWithValue(FakeRequests()),
          ],
          child: const Home(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openTab(WidgetTester tester, String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    testWidgets('opens on To fetch, which says when it is empty', (
      tester,
    ) async {
      await pumpHome(tester);

      for (final label in ['To fetch', 'My children', 'Requests']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('No one to fetch'), findsOneWidget);
    });

    testWidgets('To fetch lists only the codes you collect with', (
      tester,
    ) async {
      await pumpHome(
        tester,
        codes: [code('Amo', youCollect: true), code('Zee', youCollect: false)],
      );

      expect(find.text('Amo'), findsOneWidget);
      expect(find.text('Until 18:00'), findsOneWidget);
      expect(find.text('Zee'), findsNothing);
    });

    testWidgets('a new code appears with a badge, without a restart', (
      tester,
    ) async {
      final codes = <MyPickupCode>[];
      await pumpHome(tester, codes: codes);
      expect(find.text('No one to fetch'), findsOneWidget);

      codes.add(code('Amo', youCollect: true)); // someone sends one
      await tester.pump(homeRefreshEvery);
      await tester.pumpAndSettle();

      expect(find.text('Amo'), findsOneWidget);
      // Both badges: one code to fetch and one request
      expect(find.text('1'), findsNWidgets(2));
    });

    testWidgets('My children shows each child and crèche', (tester) async {
      await pumpHome(tester);

      await openTab(tester, 'My children');

      expect(find.text('Lesedi'), findsOneWidget);
      expect(find.text('Happy Feet'), findsOneWidget);
      // Not checked in or out yet
      expect(find.text('--:--'), findsNWidgets(2));
    });

    testWidgets('a check-in time appears without a restart', (tester) async {
      final children = [...me([parentAt]).children];
      await pumpHome(tester, children: children);
      await openTab(tester, 'My children');
      expect(find.text('--:--'), findsNWidgets(2));

      // The teacher checks the child in
      children[0] = MyChild(
        id: 'k1',
        firstName: 'Lesedi',
        centreId: 'c2',
        checkedInAt: DateTime.utc(2026, 12, 14, 5, 45),
      );
      await tester.pump(homeRefreshEvery);
      await tester.pumpAndSettle();

      expect(find.text('07:45'), findsOneWidget); // South African time
      expect(find.text('--:--'), findsOneWidget); // not checked out
    });

    testWidgets('the Requests tab shows who asked, with a count', (
      tester,
    ) async {
      await pumpHome(tester);

      expect(find.text('1'), findsOneWidget); // the badge

      await openTab(tester, 'Requests');

      expect(find.byType(CollectorRequestCard), findsOneWidget);
      expect(find.textContaining('Myrsa Test'), findsOneWidget);
    });
  });

  group('CheckTime', () {
    Color? colorOf(WidgetTester tester) =>
        tester.widget<Icon>(find.byType(Icon)).color;

    testWidgets('is green with a time', (tester) async {
      await pumpScreen(
        tester,
        const Scaffold(
          body: CheckTime(icon: Icons.login, label: 'In', time: '08:00'),
        ),
      );

      expect(find.text('08:00'), findsOneWidget);
      expect(colorOf(tester), AppColors.success);
    });

    testWidgets('is muted without one', (tester) async {
      await pumpScreen(
        tester,
        const Scaffold(
          body: CheckTime(icon: Icons.login, label: 'In'),
        ),
      );

      expect(find.text('--:--'), findsOneWidget);
      expect(colorOf(tester), AppColors.muted);
    });
  });

  group('ChildHeader', () {
    for (final (name, initial) in [('lesedi', 'L'), ('', '?')]) {
      testWidgets('shows "$initial" in the avatar for "$name"', (tester) async {
        await pumpScreen(
          tester,
          Scaffold(
            body: ChildHeader(name: name, crecheName: 'Creche'),
          ),
        );

        expect(find.text(initial), findsOneWidget);
      });
    }
  });

  group('BadgeTabLabel', () {
    Future<void> pumpLabel(WidgetTester tester, int count) => pumpScreen(
      tester,
      Scaffold(
        body: BadgeTabLabel(text: 'Requests', count: count),
      ),
    );

    testWidgets('shows the count', (tester) async {
      await pumpLabel(tester, 3);

      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('hides the badge at zero', (tester) async {
      await pumpLabel(tester, 0);

      expect(find.text('0'), findsNothing);
    });
  });
}
