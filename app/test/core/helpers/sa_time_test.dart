import 'package:flutter_test/flutter_test.dart';
import 'package:kito/core/helpers/sa_time.dart';

void main() {
  test('a South African time is two hours earlier in UTC', () {
    expect(
      fromSaTime(2026, 12, 14, 18, 30),
      DateTime.utc(2026, 12, 14, 16, 30),
    );
  });

  test('just after midnight is still the day before in UTC', () {
    expect(fromSaTime(2027, 1, 1, 0, 15), DateTime.utc(2026, 12, 31, 22, 15));
  });
}
