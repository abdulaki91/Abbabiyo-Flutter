import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart'
    show AppLocalizations, lookupAppLocalizations;

/// Languages supported by AbbAbiyo, in the order shown to users.
enum AppLanguage {
  oromo('om', 'Afaan Oromoo', 'Oromo'),
  amharic('am', 'አማርኛ', 'Amharic'),
  english('en', 'English', 'English');

  const AppLanguage(this.code, this.nativeName, this.englishName);

  /// ISO 639-1 code; also the `language` value the AI endpoints expect.
  final String code;

  /// Name in the language itself (shown in language pickers).
  final String nativeName;
  final String englishName;

  Locale get locale => Locale(code);

  static AppLanguage? tryFromCode(String? code) {
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  static AppLanguage fromLocale(Locale? locale) =>
      tryFromCode(locale?.languageCode) ?? english;

  static List<Locale> get supportedLocales => [
    for (final language in values) language.locale,
  ];
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  AppLanguage get appLanguage =>
      AppLanguage.fromLocale(Localizations.maybeLocaleOf(this));
}
