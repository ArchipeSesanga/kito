import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/collectors/presentation/widgets/sent_label.dart';

void main() {
  // Noon UTC is 14:00 in South Africa
  final now = DateTime.utc(2026, 3, 10, 12);

  final cases = {
    'Sent just now': DateTime.utc(2026, 3, 10, 11, 59, 30),
    'Sent 5 min ago': DateTime.utc(2026, 3, 10, 11, 55),
    'Sent today at 10:05': DateTime.utc(2026, 3, 10, 8, 5),
    'Sent yesterday at 10:00': DateTime.utc(2026, 3, 9, 8),
    'Sent 1 Mar at 10:00': DateTime.utc(2026, 3, 1, 8),
    'Sent 31 Dec 2025 at 10:00': DateTime.utc(2025, 12, 31, 8),
  };

  for (final MapEntry(key: label, value: sentAt) in cases.entries) {
    test(label, () => expect(sentLabel(sentAt, now), label));
  }
}
