import 'package:flutter_test/flutter_test.dart';
import 'package:kito/core/kito_app.dart';



void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KitoApp(baseUrl: 'http://',));

    
  });
}
