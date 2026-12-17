import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/collectors/presentation/widgets/collector_request_card.dart';
import 'package:kito/Features/collectors/presentation/widgets/sent_label.dart';
import 'package:kito/i18n/strings.g.dart';

void main() {
  Widget card({VoidCallback? onApprove, bool isBusy = false}) {
    return TranslationProvider(
      child: MaterialApp(
        home: Scaffold(
          body: CollectorRequestCard(
            requesterName: 'Test Parent',
            sentAt: DateTime.utc(2026, 1, 1),
            onApprove: onApprove ?? () {},
            onDecline: () {},
            isBusy: isBusy,
          ),
        ),
      ),
    );
  }

  testWidgets('shows the name and both buttons', (tester) async {
    await tester.pumpWidget(card());

    expect(find.textContaining('Test Parent'), findsOneWidget);
    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  });

  testWidgets('tapping Approve calls onApprove', (tester) async {
    var calls = 0;
    await tester.pumpWidget(card(onApprove: () => calls++));

    await tester.tap(find.text('Approve'));

    expect(calls, 1);
  });

  testWidgets('isBusy disables both buttons', (tester) async {
    await tester.pumpWidget(card(isBusy: true));

    final approve = tester.widget<FilledButton>(find.byType(FilledButton));
    final decline = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(approve.onPressed, isNull);
    expect(decline.onPressed, isNull);
  });

  testWidgets('with a child name, asks to collect them', (tester) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: CollectorRequestCard(
              requesterName: 'Test Parent',
              childName: 'Test Child',
              sentAt: DateTime.utc(2026, 1, 1),
              onApprove: () {},
              onDecline: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('collect Test Child'), findsOneWidget);
  });

  test('sentLabel uses South African time', () {
    // 23:30 UTC on 1 March is 01:30 on 2 March in South Africa.
    final label = sentLabel(
      DateTime.utc(2026, 3, 1, 23, 30),
      DateTime.utc(2026, 3, 2, 8),
    );

    expect(label, 'Sent today at 01:30');
  });
}
