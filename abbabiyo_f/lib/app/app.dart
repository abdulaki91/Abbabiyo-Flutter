import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/fallback_localizations.dart';
import '../core/l10n/l10n.dart';
import '../core/settings/app_settings.dart';
import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

/// Root widget: theme, localization and routing.
class AbbAbiyoApp extends ConsumerWidget {
  const AbbAbiyoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp.router(
      // Keep in sync with the launcher label (android:label / CFBundleName).
      title: 'abbabiyo_f',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.language.locale,
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: router,
    );
  }
}
