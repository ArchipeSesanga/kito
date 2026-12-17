import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sa_time.g.dart';

// South African time is always UTC+2 (there is no daylight saving), so no
// time zone package is needed. Use these only to show times and compare days.

/// The South African clock reading for a moment.
DateTime toSaTime(DateTime moment) =>
    moment.toUtc().add(const Duration(hours: 2));

/// The moment, in UTC, when South African clocks show this day and time.
/// The opposite of [toSaTime].
DateTime fromSaTime(int year, int month, int day, int hour, int minute) =>
    DateTime.utc(year, month, day, hour - 2, minute);

/// True when both moments fall on the same South African day.
bool sameSaDay(DateTime a, DateTime b) {
  final x = toSaTime(a);
  final y = toSaTime(b);
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

/// Like "07:45".
String saClock(DateTime moment) {
  final t = toSaTime(moment);
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)}';
}

/// Like "Mon 14 Dec".
String saDate(DateTime moment) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final t = toSaTime(moment);
  return '${days[t.weekday - 1]} ${t.day} ${months[t.month - 1]}';
}

/// "What time is it now?" A provider, so tests can fix the time.
@Riverpod(keepAlive: true)
DateTime Function() clock(Ref ref) => DateTime.now;
