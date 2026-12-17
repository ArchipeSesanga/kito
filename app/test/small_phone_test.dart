import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/pick_up_code_view.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/Features/account/presentation/views/complete_profile.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/Features/add/providers/my_delegates_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/auth/presentation/views/login.dart';
import 'package:kito/Features/auth/presentation/views/signup.dart';
import 'package:kito/Features/home/presentation/views/home.dart';
import 'package:kito/Features/onboarding/presentation/views/onboarding.dart';
import 'package:kito/Features/pickup/domain/pickup_check_result.dart';
import 'package:kito/Features/pickup/presentation/pickup_result_screen.dart';
import 'package:kito/Features/manage/presentation/widgets/send_message_dialog.dart';
import 'package:kito/Features/messages/presentation/views/messages.dart';
import 'package:kito/Features/messages/providers/my_messages_provider.dart';
import 'package:kito/Features/qr/presentation/views/pickup_scanner_screen.dart';
import 'package:kito/i18n/strings.g.dart';

import 'helpers/fake_auth.dart';
import 'helpers/fake_camera.dart';
import 'helpers/fake_data.dart';
import 'helpers/fake_manage.dart';
import 'helpers/fake_messages.dart';
import 'helpers/fake_view.dart';
import 'helpers/screen.dart';

/// No screen may overflow on a small phone, with normal or large text,
/// in any language.
void main() {
  final details = PickupDetails(
    codeId: 'code-1',
    childId: 'child-1',
    childName: 'Amo Test',
    collectorName: 'Test Collector',
    validUntil: DateTime.utc(2026, 12, 14, 16),
  );
  final screens = <String, Widget>{
    'Onboarding': const Onboarding(),
    'Login': const Login(),
    'Signup': const Signup(),
    'Complete profile': const CompleteProfile(),
    'Home': const Home(),
    'Add': const Add(),
    'Account': const Account(),
    'Scan': const PickupScannerScreen(),
    'Messages': const Messages(),
    'Send message': SendMessageDialog(
      centreId: 'c1',
      user: user('u1', 'Thandi Nkosi', ['Parent']),
    ),
    'Pickup code': const PickUpCodeView(
      childName: 'Full Name',
      qrData: 'sample',
      backupCode: '482915',
      validUntil: '18:00',
    ),
    'Valid result': PickupResultScreen(result: Valid(details)),
    'Refused result': const PickupResultScreen(
      result: Refused(RefusedReason.notSynced),
    ),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    for (final (textScale, locale) in [
      for (final locale in AppLocale.values) ...[(1.0, locale), (2.0, locale)],
    ]) {
      testWidgets('$name fits at text scale $textScale in ${locale.name}', (
        tester,
      ) async {
        LocaleSettings.setLocaleSync(locale);
        useFakeCamera(tester);
        usePhone(tester, size: const Size(320, 568));
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authServiceProvider.overrideWithValue(
                FakeAuthServices(signedIn: true),
              ),
              meProvider.overrideWith((ref) async => me([teacherAt, parentAt])),
              myDelegatesProvider.overrideWith((ref) async => []),
              myMessagesProvider.overrideWith(
                (ref) async => [
                  message('m1', 'Closed on Friday', isRead: true),
                ],
              ),
              myPickupCodesProvider.overrideWith((ref) async => []),
              activeViewControllerProvider.overrideWith(() => FixedView(null)),
            ],
            child: TranslationProvider(child: MaterialApp(home: screen)),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
