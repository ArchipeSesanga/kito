import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/domain/pickup_checker.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/pickup/providers/pickup_checker_provider.dart';
import 'package:kito/Features/qr/presentation/views/pickup_scanner_screen.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../helpers/fake_camera.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

/// Answers "cancelled" to everything. The real rules have their own tests.
class _FakeChecker extends Fake implements PickupChecker {
  final checked = <String>[];

  @override
  Future<PickupCheckResult> check(String qrText, {required String? centreId}) {
    checked.add(qrText);
    return Future.value(const Refused(RefusedReason.cancelled));
  }
}

void main() {
  late _FakeChecker checker;

  Future<void> pumpQr(WidgetTester tester, {bool visible = true}) async {
    useFakeCamera(tester);
    usePhone(tester);
    checker = _FakeChecker();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeViewControllerProvider.overrideWith(() => FixedView(null)),
          pickupCheckerProvider.overrideWith((ref) async => checker),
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

  testWidgets('a typed code is refused: it cannot be checked yet', (
    tester,
  ) async {
    await pumpQr(tester);

    await tester.tap(find.text('Enter code manually'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kt-4f7q9x');
    await tester.tap(find.text('Check code'));
    await tester.pumpAndSettle();

    expect(find.text('Do not release'), findsOneWidget);
    expect(
      find.textContaining('Typed codes cannot be checked'),
      findsOneWidget,
    );
  });

  /// What the camera does when it reads a code.
  Future<void> scan(WidgetTester tester, String text) async {
    final camera = tester.widget<MobileScanner>(find.byType(MobileScanner));
    camera.onDetect!(BarcodeCapture(barcodes: [Barcode(rawValue: text)]));
    await tester.pumpAndSettle();
  }

  testWidgets('a scanned code shows what the checker decided', (tester) async {
    await pumpQr(tester);

    await scan(tester, 'the-qr-text');

    expect(checker.checked, ['the-qr-text']);
    expect(find.text('The parent cancelled this code.'), findsOneWidget);
  });

  testWidgets('the same code does not reopen straight away', (tester) async {
    await pumpQr(tester);
    await scan(tester, 'the-qr-text');
    await tester.tap(find.text('Scan again'));
    await tester.pumpAndSettle();

    await scan(tester, 'the-qr-text');

    expect(find.byType(PickupResultScreen), findsNothing);
  });
}
