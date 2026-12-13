import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/presentation/views/account.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

import '../../helpers/screen.dart';

void main() {
  testWidgets('shows the app bar and placeholder', (tester) async {
    await pumpScreen(tester, const Account());

    expect(find.byType(KitoAppBar), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });
}
