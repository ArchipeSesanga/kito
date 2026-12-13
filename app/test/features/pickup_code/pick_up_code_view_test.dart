import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../helpers/screen.dart';

void main() {
  Future<void> pumpView(WidgetTester tester, {String? title}) => pumpScreen(
    tester,
    PickUpCodeView(
      childName: 'Test Child',
      qrData: 'signed-data',
      backupCode: '123456',
      validUntil: '17:30',
      title: title ?? 'Pickup code',
    ),
  );

  testWidgets('shows the child, QR code, backup code and expiry', (
    tester,
  ) async {
    await pumpView(tester);

    expect(find.text('Pickup code'), findsOneWidget);
    expect(find.text('Test Child'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Backup code'), findsOneWidget);
    expect(find.widgetWithText(SelectableText, '123456'), findsOneWidget);
    expect(find.text('Valid until 17:30'), findsOneWidget);
  });

  testWidgets('labels the QR code for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpView(tester);

    expect(
      find.bySemanticsLabel('Pickup QR code for Test Child'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('can have another title', (tester) async {
    await pumpView(tester, title: 'Collection code');

    expect(find.text('Collection code'), findsOneWidget);
  });
}
