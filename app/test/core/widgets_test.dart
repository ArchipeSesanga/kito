import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/core/widgets/kito_button.dart';

import '../helpers/screen.dart';

void main() {
  group('KitoButton', () {
    testWidgets('shows its label and calls onPressed', (tester) async {
      var taps = 0;
      await pumpScreen(
        tester,
        Scaffold(
          body: KitoButton(label: 'Save', onPressed: () => taps++),
        ),
      );

      await tester.tap(find.text('Save'));

      expect(taps, 1);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await pumpScreen(
        tester,
        const Scaffold(body: KitoButton(label: 'Save', onPressed: null)),
      );

      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.enabled, isFalse);
    });

    testWidgets('is full width and at least 52 tall', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Column(
            children: [KitoButton(label: 'Save', onPressed: () {})],
          ),
        ),
      );

      final size = tester.getSize(find.byType(ElevatedButton));
      expect(size.width, 390);
      expect(size.height, greaterThanOrEqualTo(52));
    });
  });

  group('KitoAppBar', () {
    testWidgets('shows the logo and avatar, with no back arrow', (
      tester,
    ) async {
      await pumpScreen(tester, const Scaffold(appBar: KitoAppBar()));

      expect(find.byType(Image), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('shows a back arrow on a pushed screen', (tester) async {
      await pumpScreen(tester, const Scaffold(appBar: KitoAppBar()));

      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(appBar: KitoAppBar()),
            ),
          );
      await tester.pumpAndSettle();

      expect(find.byType(BackButton), findsOneWidget);
    });
  });
}
