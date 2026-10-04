import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// Afaan Oromo (`om`) is not covered by Flutter's Material, Cupertino or
/// Widgets localizations. These delegates answer for `om` by loading the
/// English built-in strings (dialog buttons, tooltips, text direction),
/// while all app copy still comes from `app_om.arb`.
const _fallbackLocale = Locale('en');

bool _isFallbackLanguage(Locale locale) => locale.languageCode == 'om';

final class _MaterialFallbackDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialFallbackDelegate();

  @override
  bool isSupported(Locale locale) => _isFallbackLanguage(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(_fallbackLocale);

  @override
  bool shouldReload(_MaterialFallbackDelegate old) => false;
}

final class _CupertinoFallbackDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoFallbackDelegate();

  @override
  bool isSupported(Locale locale) => _isFallbackLanguage(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(_fallbackLocale);

  @override
  bool shouldReload(_CupertinoFallbackDelegate old) => false;
}

final class _WidgetsFallbackDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const _WidgetsFallbackDelegate();

  @override
  bool isSupported(Locale locale) => _isFallbackLanguage(locale);

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(_fallbackLocale);

  @override
  bool shouldReload(_WidgetsFallbackDelegate old) => false;
}

/// Delegates for `MaterialApp.localizationsDelegates`.
///
/// Do not use the generated `AppLocalizations.localizationsDelegates`: it
/// points at the legacy SDK Material localizations, not `material_ui`'s.
const List<LocalizationsDelegate<Object?>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
  _MaterialFallbackDelegate(),
  _CupertinoFallbackDelegate(),
  _WidgetsFallbackDelegate(),
];
