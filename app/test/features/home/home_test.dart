import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/collectors/presentation/widgets/collector_request_card.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/home/presentation/widgets/check_time.dart';
import 'package:kito/Features/home/presentation/widgets/child_header.dart';
import 'package:kito/Features/home/presentation/widgets/requests_tab_label.dart';
import 'package:kito/core/app_colors.dart';

import '../../helpers/screen.dart';

void main() {
  group('Home', () {
    testWidgets('opens on the Kids tab', (tester) async {
      await pumpScreen(tester, const Home());

      expect(find.text('Kids'), findsOneWidget);
      expect(find.text('Requests'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Creche Name'), findsOneWidget);
      expect(find.text('07:45'), findsOneWidget);
      expect(find.text('--:--'), findsOneWidget); // not checked out
    });

    testWidgets('the Requests tab shows both sample requests', (tester) async {
      await pumpScreen(tester, const Home());

      await tester.tap(find.text('Requests'));
      await tester.pumpAndSettle();

      expect(find.byType(CollectorRequestCard), findsNWidgets(2));
      expect(find.textContaining('trusted collector'), findsOneWidget);
      expect(find.textContaining('collect Child Name'), findsOneWidget);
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

  group('RequestsTabLabel', () {
    Future<void> pumpLabel(WidgetTester tester, int count) =>
        pumpScreen(tester, Scaffold(body: RequestsTabLabel(count: count)));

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
