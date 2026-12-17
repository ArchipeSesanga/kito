import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/pickup/providers/release_controller.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/i18n/strings.g.dart';

import '../../helpers/screen.dart';

/// Remembers releases instead of saving them.
class FakeReleases extends Fake implements ReleaseController {
  final released = <(String, String, bool)>[];

  @override
  Future<bool> confirm({
    required String codeId,
    required String childId,
    required bool idChecked,
  }) async {
    released.add((codeId, childId, idChecked));
    return true;
  }
}

void main() {
  late FakeReleases releases;
  setUp(() => releases = FakeReleases());

  Widget app(Widget home) => ProviderScope(
    overrides: [
      releaseControllerProvider.overrideWithValue(releases),
      clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 14, 10)),
    ],
    child: TranslationProvider(child: MaterialApp(home: home)),
  );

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
    usePhone(tester);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Builder(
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

  testWidgets('releasing needs the ID check, then saves and goes back', (
    tester,
  ) async {
    await openResult(tester, valid);

    await tester.tap(find.text('Confirm release'));
    await tester.pump();
    expect(releases.released, isEmpty);

    await tester.tap(find.text('I have checked their ID'));
    await tester.pump();
    await tester.tap(find.text('Confirm release'));
    await tester.pumpAndSettle();

    expect(releases.released, [('code-1', 'child-1', true)]);
    expect(find.byType(PickupResultScreen), findsNothing);
    expect(find.text('Released to Test Collector'), findsOneWidget);
  });

  testWidgets('a child not on this phone yet: release, and say to sync', (
    tester,
  ) async {
    final unknown = Valid(
      PickupDetails(
        codeId: 'code-1',
        childId: 'child-1',
        childName: 'Not on this phone yet',
        collectorName: 'Test Collector',
        validUntil: DateTime.utc(2026, 12, 14, 16),
        childOnThisPhone: false,
      ),
    );
    await openResult(tester, unknown);
    expect(find.text(t.pickup.outOfDate), findsOneWidget);

    await tester.tap(find.text('I have checked their ID'));
    await tester.pump();
    await tester.tap(find.text('Confirm release'));
    await tester.pumpAndSettle();

    expect(releases.released, [('code-1', 'child-1', true)]);
    expect(
      find.text('Released to Test Collector. ${t.pickup.outOfDate}'),
      findsOneWidget,
    );
  });

  testWidgets('a refusal has no way to release', (tester) async {
    await openResult(tester, refused);

    expect(find.text('Do not release'), findsOneWidget);
    expect(find.text('This code has expired.'), findsOneWidget);
    expect(find.text('Confirm release'), findsNothing);
    expect(find.text('Scan again'), findsOneWidget);
  });

  for (final (day, shown) in [
    (14, 'This code is only valid from 14:00.'), // today
    (15, 'This code is only valid from Tue 15 Dec at 14:00.'),
  ]) {
    testWidgets('a code that is too early says: $shown', (tester) async {
      await openResult(
        tester,
        Refused(
          RefusedReason.notYetValid,
          validFrom: DateTime.utc(2026, 12, day, 12),
        ),
      );

      expect(find.text(shown), findsOneWidget);
    });
  }

  testWidgets('each reason has its own explanation', (tester) async {
    final messages = <String>{};
    for (final reason in RefusedReason.values) {
      await tester.pumpWidget(app(PickupResultScreen(result: Refused(reason))));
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
