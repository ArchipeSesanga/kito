import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';

import '../../helpers/screen.dart';

void main() {
  final valid = Valid(
    PickupDetails(
      codeId: 'code-1',
      childId: 'child-1',
      childName: 'Amo Test',
      collectorName: 'Test Collector',
      validUntil: DateTime.utc(2026, 12, 14, 16), // 18:00 in South Africa
    ),
  );
  const refused = Refused(RefusedReason.expired);

  /// Opens the screen on top of another one, so there is somewhere to go back.
  Future<void> openResult(WidgetTester tester, PickupCheckResult result) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PickupResultScreen(result: result),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('a valid code shows who collects which child', (tester) async {
    await openResult(tester, valid);

    for (final text in [
      'Code is valid',
      'Test Collector',
      'Amo Test',
      'Today until 18:00',
      'Confirm release',
      'Cancel',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('Confirm release says nothing is saved yet', (tester) async {
    await openResult(tester, valid);

    await tester.tap(find.text('Confirm release'));
    await tester.pump();

    expect(find.text('Releases are not saved yet'), findsOneWidget);
  });

  testWidgets('a refusal has no way to release', (tester) async {
    await openResult(tester, refused);

    expect(find.text('Do not release'), findsOneWidget);
    expect(find.text('This code has expired.'), findsOneWidget);
    expect(find.text('Confirm release'), findsNothing);
    expect(find.text('Call parent'), findsOneWidget);
  });

  testWidgets('each reason has its own explanation', (tester) async {
    final messages = <String>{};
    for (final reason in RefusedReason.values) {
      await pumpScreen(tester, PickupResultScreen(result: Refused(reason)));
      final shown = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data);
      messages.add(shown.elementAt(1)!);
    }

    expect(messages, hasLength(RefusedReason.values.length));
  });

  for (final (result, button) in [(valid, 'Cancel'), (refused, 'Scan again')]) {
    testWidgets('$button goes back', (tester) async {
      await openResult(tester, result);

      await tester.tap(find.text(button));
      await tester.pumpAndSettle();

      expect(find.byType(PickupResultScreen), findsNothing);
    });
  }
}
