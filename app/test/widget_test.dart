import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/core/kito_app.dart';

import 'helpers/fake_auth.dart';

void main() {
  testWidgets('the app starts', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(FakeAuthServices())],
        child: const KitoApp(baseUrl: 'http://'),
      ),
    );
  });
}
