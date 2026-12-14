import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/onboarding/presentation/views/onboarding.dart';

import '../../helpers/screen.dart';

void main() {
  testWidgets('shows the logo, Login and Sign up', (tester) async {
    await pumpScreen(tester, const Onboarding());

    expect(find.byType(Image), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Sign up'), findsOneWidget);
  });
}
