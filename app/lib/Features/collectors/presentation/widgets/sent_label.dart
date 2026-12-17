import 'package:kito/i18n/strings.g.dart';

/// When a request was sent, in South African time.
/// South Africa is always UTC+2 (no daylight saving).
String sentLabel(DateTime sentAt, DateTime now) {
  const offset = Duration(hours: 2);
  final sent = sentAt.toUtc().add(offset);
  final today = now.toUtc().add(offset);
  final age = now.toUtc().difference(sentAt.toUtc());

  if (age.inMinutes < 1) return t.collectors.sentJustNow;
  if (age.inMinutes < 60) {
    return t.collectors.sentMinutesAgo(minutes: age.inMinutes);
  }

  String two(int value) => value.toString().padLeft(2, '0');
  final time = '${two(sent.hour)}:${two(sent.minute)}';

  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(sent.year, sent.month, sent.day)).inDays;
  if (days == 0) return t.collectors.sentToday(time: time);
  if (days == 1) return t.collectors.sentYesterday(time: time);

  final year = sent.year == today.year ? '' : ' ${sent.year}';
  final month = t.common.months[sent.month - 1];
  return t.collectors.sentOn(date: '${sent.day} $month$year', time: time);
}
