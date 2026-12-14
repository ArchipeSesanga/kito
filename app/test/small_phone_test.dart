import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/onboarding/presentation/views/onboarding.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/qr/presentation/views/qr_code.dart';

import 'helpers/fake_camera.dart';
import 'helpers/screen.dart';

/// No screen may overflow on a small phone, with normal or large text.
void main() {
  const screens = <String, Widget>{
    'Onboarding': Onboarding(),
    'Login': Login(),
    'Signup': Signup(),
    'Home': Home(),
    'Add': Add(),
    'Account': Account(),
    'QR code': QrCode(),
    'Pickup code': PickUpCodeView(
      childName: 'Full Name',
      qrData: 'sample',
      backupCode: '482915',
      validUntil: '18:00',
    ),
    'Valid result': PickupResultScreen(kind: PickupResultKind.valid),
    'Refused result': PickupResultScreen(kind: PickupResultKind.refused),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('$name fits at text scale $textScale', (tester) async {
        useFakeCamera(tester);
        usePhone(tester, size: const Size(320, 568));
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        await tester.pumpWidget(
          ProviderScope(child: MaterialApp(home: screen)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
