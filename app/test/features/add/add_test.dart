import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/add/presentation/views/add.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

import '../../helpers/screen.dart';

void main() {
  testWidgets('shows the app bar and placeholder', (tester) async {
    await pumpScreen(tester, const Add());

    expect(find.byType(KitoAppBar), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
  });
}
