import 'package:sentry_flutter/sentry_flutter.dart';

/// Cleans one error report BEFORE it leaves the phone (POPIA).
/// Turns the report into plain JSON, cleans every text in it,
/// then turns it back into a report.
SentryEvent? scrubSentryEvent(SentryEvent event, Set<String> names) {
  try {
    final cleaned = scrubEventJson(event.toJson(), names);
    return SentryEvent.fromJson(cleaned);
  } catch (_) {
    // If cleaning fails, send NOTHING rather than risk leaking a name.
    return null;
  }
}

/// The real work, on plain JSON (easy to test).
Map<String, dynamic> scrubEventJson(Map<String, dynamic> json, Set<String> names) {
  // 1. Who: keep only the user's id. Drop email, name, IP address.
  final user = json['user'];
  if (user is Map) {
    json['user'] = {if (user['id'] != null) 'id': user['id']};
  }

  // 2. Never send request bodies (they could hold form data).
  json.remove('request');

  // 3. Replace every known name, everywhere in the report.
  return _scrub(json, _patternsFor(names)) as Map<String, dynamic>;
}

/// One pattern per name: whole words only, any capitals.
/// Longer names first, so "Amo Test" is replaced before "Amo".
List<RegExp> _patternsFor(Set<String> names) {
  final sorted = names.toList()..sort((a, b) => b.length.compareTo(a.length));
  return [
    for (final n in sorted)
      RegExp(r'\b' + RegExp.escape(n) + r'\b', caseSensitive: false),
  ];
}

/// Walks through the whole report: maps, lists and texts.
Object? _scrub(Object? value, List<RegExp> patterns) {
  if (value is String) {
    var text = value;
    for (final p in patterns) {
      text = text.replaceAll(p, '[child]');
    }
    return text;
  }
  if (value is Map) {
    return {for (final e in value.entries) e.key: _scrub(e.value, patterns)};
  }
  if (value is List) {
    return [for (final item in value) _scrub(item, patterns)];
  }
  return value; // numbers, true/false, null: nothing to hide
}