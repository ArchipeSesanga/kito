/// When a request was sent, in South African time.
/// South Africa is always UTC+2 (no daylight saving).
String sentLabel(DateTime sentAt, DateTime now) {
  const offset = Duration(hours: 2);
  final sent = sentAt.toUtc().add(offset);
  final today = now.toUtc().add(offset);
  final age = now.toUtc().difference(sentAt.toUtc());

  if (age.inMinutes < 1) return 'Sent just now';
  if (age.inMinutes < 60) return 'Sent ${age.inMinutes} min ago';

  String two(int value) => value.toString().padLeft(2, '0');
  final time = '${two(sent.hour)}:${two(sent.minute)}';

  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(sent.year, sent.month, sent.day)).inDays;
  if (days == 0) return 'Sent today at $time';
  if (days == 1) return 'Sent yesterday at $time';

  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final year = sent.year == today.year ? '' : ' ${sent.year}';
  return 'Sent ${sent.day} ${months[sent.month - 1]}$year at $time';
}
