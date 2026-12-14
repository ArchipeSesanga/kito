import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests have no camera, so this answers mobile_scanner's platform calls.
/// It refuses permission, which is enough to check where the camera view is.
void useFakeCamera(WidgetTester tester) {
  const root = 'dev.steenbakker.mobile_scanner/scanner';
  const method = MethodChannel('$root/method');
  const events = [
    EventChannel('$root/event'),
    EventChannel('$root/deviceOrientation'),
  ];
  final messenger = tester.binding.defaultBinaryMessenger;

  messenger.setMockMethodCallHandler(method, (call) async {
    return switch (call.method) {
      'state' => 0, // not asked yet
      'request' => false, // the user says no
      _ => null,
    };
  });
  for (final channel in events) {
    messenger.setMockStreamHandler(
      channel,
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
  }
  addTearDown(() {
    messenger.setMockMethodCallHandler(method, null);
    for (final channel in events) {
      messenger.setMockStreamHandler(channel, null);
    }
  });
}
