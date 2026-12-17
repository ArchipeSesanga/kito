import 'package:flutter/foundation.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the choice is saved. Not in the phone's database: logging out
/// deletes that, and the language belongs to the phone, not to the person.
const _languageKey = 'language';

/// Called once, before the app starts. Uses the language chosen before. If
/// there is none, follows the phone: French if it is in French, else English.
Future<void> loadSavedLanguage() async {
  final saved = _localeOf(await _savedCode());
  if (saved == null) {
    await LocaleSettings.useDeviceLocale();
  } else {
    await LocaleSettings.setLocale(saved);
  }
}

/// Switches the app straight away, and remembers it for next time.
Future<void> changeLanguage(AppLocale locale) async {
  await LocaleSettings.setLocale(locale);
  final storage = await SharedPreferences.getInstance();
  await storage.setString(_languageKey, locale.languageCode);
}

Future<String?> _savedCode() async {
  try {
    final storage = await SharedPreferences.getInstance();
    return storage.getString(_languageKey);
  } catch (error) {
    // A setting that can't be read must not stop the app from starting
    debugPrint('Could not read the language: ${error.runtimeType}');
    return null;
  }
}

/// Null when nothing is saved, or a language the app no longer has.
AppLocale? _localeOf(String? code) =>
    AppLocale.values.where((l) => l.languageCode == code).firstOrNull;

extension LanguageName on AppLocale {
  /// Always in the language itself, so people can find their own.
  String get ownName => switch (this) {
    AppLocale.en => 'English',
    AppLocale.fr => 'Français',
  };
}
