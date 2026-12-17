import 'package:flutter/material.dart';
import 'package:kito/core/language/language_settings.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Chooses the app's language. The whole app switches straight away.
class LanguageTile extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        context.t.account.language,
        style: const TextStyle(color: night, fontWeight: FontWeight.bold),
      ),
      trailing: DropdownButton<AppLocale>(
        value: TranslationProvider.of(context).locale,
        dropdownColor: white,
        underline: const SizedBox.shrink(),
        items: [
          for (final locale in AppLocale.values)
            DropdownMenuItem(value: locale, child: Text(locale.ownName)),
        ],
        onChanged: (locale) {
          if (locale != null) changeLanguage(locale);
        },
      ),
    );
  }
}
