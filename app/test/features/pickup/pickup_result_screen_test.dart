import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';

import '../../helpers/screen.dart';

void main() {
  Future<void> pumpResult(WidgetTester tester, PickupResultKind kind) =>
      pumpScreen(tester, PickupResultScreen(kind: kind));

  /// Opens the screen on top of another one, so Navigator.pop has somewhere
  /// to go.
  Future<void> openResult(WidgetTester tester, PickupResultKind kind) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PickupResultScreen(kind: kind),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  group('valid', () {
    testWidgets('shows the collector and both buttons', (tester) async {
      await pumpResult(tester, PickupResultKind.valid);

      expect(find.text('Code is valid'), findsOneWidget);
      expect(find.text('You may release this child'), findsOneWidget);
      expect(find.text('Photo'), findsOneWidget);
      expect(find.text('Collector'), findsOneWidget);
      expect(find.text('Myrsa Sesanga'), findsOneWidget);
      expect(find.text('Delegate · approved by parent'), findsOneWidget);
      expect(find.text('Confirm release'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('lists the pickup details', (tester) async {
      await pumpResult(tester, PickupResultKind.valid);

      for (final text in [
        'Child',
        'Archipe Sesanga',
        'Parent',
        'Philibert Sesanga',
        'Valid',
        'Today until 18:00',
        'Checked',
        'On this phone, offline',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('Confirm release says it is a sample', (tester) async {
      await pumpResult(tester, PickupResultKind.valid);

      await tester.tap(find.text('Confirm release'));
      await tester.pump();

      expect(find.text('Sample only'), findsOneWidget);
    });

    testWidgets('Cancel goes back', (tester) async {
      await openResult(tester, PickupResultKind.valid);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(PickupResultScreen), findsNothing);
    });
  });

  group('refused', () {
    testWidgets('shows the warning, reasons and both buttons', (tester) async {
      await pumpResult(tester, PickupResultKind.refused);

      expect(find.text('Do not release'), findsOneWidget);
      expect(
        find.text('This code was already used today at 15:32 on this phone.'),
        findsOneWidget,
      );
      for (final reason in [
        'already used',
        'expired, or not for today',
        'cancelled by the parent (known at last sync)',
        'for a child at another centre',
        'checked on a phone not synced for over 2 hours',
      ]) {
        expect(find.text(reason), findsOneWidget, reason: reason);
      }
      expect(find.text('Call parent'), findsOneWidget);
      expect(find.text('Scan again'), findsOneWidget);
    });

    testWidgets('Call parent says it is a sample', (tester) async {
      await pumpResult(tester, PickupResultKind.refused);

      await tester.tap(find.text('Call parent'));
      await tester.pump();

      expect(find.text('Sample only'), findsOneWidget);
    });

    testWidgets('Scan again goes back', (tester) async {
      await openResult(tester, PickupResultKind.refused);

      await tester.tap(find.text('Scan again'));
      await tester.pumpAndSettle();

      expect(find.byType(PickupResultScreen), findsNothing);
    });
  });

  for (final (kind, label) in [
    (PickupResultKind.valid, 'Valid'),
    (PickupResultKind.refused, 'Refused'),
  ]) {
    testWidgets('the $kind icon is labelled "$label"', (tester) async {
      await pumpResult(tester, kind);

      expect(
        find.byWidgetPredicate((w) => w is Icon && w.semanticLabel == label),
        findsOneWidget,
      );
    });
  }

  testWidgets('the bottom bar has Scan selected and does nothing', (
    tester,
  ) async {
    await pumpResult(tester, PickupResultKind.valid);

    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 1);

    await tester.tap(find.text('Register'));
    await tester.pump();

    expect(find.text('Sample only'), findsOneWidget);
    expect(find.text('Code is valid'), findsOneWidget);
  });
}
