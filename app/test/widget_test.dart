import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/kito_app.dart';
import 'package:kito/i18n/strings.g.dart';

import 'helpers/fake_auth.dart';
import 'helpers/fake_view.dart';

void main() {
  testWidgets('the app starts', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(FakeAuthServices()),
          activeViewStoreProvider.overrideWithValue(FakeViewStore()),
        ],
        child: TranslationProvider(child: const KitoApp(baseUrl: 'http://')),
      ),
    );
  });
}
