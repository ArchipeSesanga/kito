import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/core/language/language_settings.dart';
import 'package:kito/i18n/strings.g.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  /// Pretends the phone itself is set to [language].
  void phoneIsIn(String language) {
    final phone = TestWidgetsFlutterBinding.instance.platformDispatcher;
    phone.localeTestValue = Locale(language);
    phone.localesTestValue = [Locale(language)];
    addTearDown(phone.clearAllTestValues);
  }

  test('the saved language is used, whatever the phone says', () async {
    phoneIsIn('en');
    SharedPreferences.setMockInitialValues({'language': 'fr'});

    await loadSavedLanguage();

    expect(LocaleSettings.currentLocale, AppLocale.fr);
    expect(t.common.cancel, 'Annuler');
  });

  for (final (phone, expected) in [
    ('fr', AppLocale.fr),
    ('en', AppLocale.en),
    ('de', AppLocale.en), // Kito has no German
  ]) {
    test('nothing saved: a phone in "$phone" gives $expected', () async {
      phoneIsIn(phone);
      // Starts in the other language, so doing nothing would fail
      LocaleSettings.setLocaleSync(
        expected == AppLocale.fr ? AppLocale.en : AppLocale.fr,
      );

      await loadSavedLanguage();

      expect(LocaleSettings.currentLocale, expected);
    });
  }

  test('a saved language the app does not have is ignored', () async {
    phoneIsIn('fr');
    SharedPreferences.setMockInitialValues({'language': 'xx'});

    await loadSavedLanguage();

    expect(LocaleSettings.currentLocale, AppLocale.fr);
  });

  test('choosing a language changes the app and saves it', () async {
    await changeLanguage(AppLocale.fr);

    expect(LocaleSettings.currentLocale, AppLocale.fr);
    final storage = await SharedPreferences.getInstance();
    expect(storage.getString('language'), 'fr');
  });
}
