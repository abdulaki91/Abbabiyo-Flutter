import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/fallback_localizations.dart';
import '../core/l10n/l10n.dart';
import '../core/settings/app_settings.dart';
import '../core/theme/app_theme.dart';
import '../core/update/update_widgets.dart';
import '../features/weather_widget/providers/weather_widget_providers.dart';
import 'router/app_router.dart';

/// Root widget: theme, localization and routing.
class AbbAbiyoApp extends ConsumerWidget {
  const AbbAbiyoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(appSettingsProvider);
    // Keeps the home screen widget up to date (and empty once signed out).
    ref.watch(weatherWidgetSyncProvider);

    return MaterialApp.router(
      // Keep in sync with the launcher label (android:label / CFBundleName).
      title: 'Abbabiyo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.language.locale,
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      routerConfig: router,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _systemBarsStyle(Theme.of(context).brightness),
        // Blocks the app when this build is below the backend's minimum.
        child: UpdateGate(child: child!),
      ),
    );
  }

  /// System bar icons that follow the app theme (not the OS theme). Android
  /// keeps its contrast scrim behind 3-button navigation, and it now matches
  /// the theme too.
  static SystemUiOverlayStyle _systemBarsStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: iconBrightness,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
    );
  }
}
