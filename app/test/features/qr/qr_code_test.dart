import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/qr/presentation/views/pickup_scanner_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../helpers/fake_camera.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

void main() {
  Future<void> pumpQr(WidgetTester tester, {bool visible = true}) async {
    useFakeCamera(tester);
    usePhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeViewControllerProvider.overrideWith(() => FixedView(null)),
        ],
        child: MaterialApp(
          home: TickerMode(
            enabled: visible,
            child: const PickupScannerScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the title, camera and manual entry button', (
    tester,
  ) async {
    await pumpQr(tester);

    expect(find.text('Scan pickup code'), findsOneWidget);
    expect(find.byType(MobileScanner), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Enter code manually'),
      findsOneWidget,
    );
  });

  testWidgets('has no camera while hidden', (tester) async {
    await pumpQr(tester, visible: false);

    expect(find.byType(MobileScanner), findsNothing);
  });

  testWidgets('a denied camera shows a message and manual entry', (
    tester,
  ) async {
    await pumpQr(tester);

    expect(
      find.textContaining('not allowed to use the camera'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(OutlinedButton, 'Enter code manually'),
      findsOneWidget,
    );
  });

  testWidgets('a typed code opens the sample result', (tester) async {
    await pumpQr(tester);

    await tester.tap(find.text('Enter code manually'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kt-4f7q9x');
    await tester.tap(find.text('Check code'));
    await tester.pumpAndSettle();

    final screen = tester.widget<PickupResultScreen>(
      find.byType(PickupResultScreen),
    );
    expect(screen.kind, PickupResultKind.valid);
  });

  // DEV ONLY: delete this group together with the preview buttons
  group('preview buttons', () {
    for (final (button, kind) in [
      ('Preview valid', PickupResultKind.valid),
      ('Preview refused', PickupResultKind.refused),
    ]) {
      testWidgets('$button opens the $kind screen', (tester) async {
        await pumpQr(tester);

        await tester.ensureVisible(find.text(button));
        await tester.tap(find.text(button));
        await tester.pumpAndSettle();

        final screen = tester.widget<PickupResultScreen>(
          find.byType(PickupResultScreen),
        );
        expect(screen.kind, kind);
      });
    }
  });
}
