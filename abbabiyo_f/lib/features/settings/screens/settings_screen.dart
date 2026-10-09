import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/app_info.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/links.dart';
import '../../auth/providers/auth_providers.dart';

/// Language, appearance, calendar, alerts and about.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.settingsLogoutConfirm,
      confirmLabel: l10n.settingsLogout,
      icon: Icons.logout_rounded,
    );
    if (confirmed) await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final formatters = ref.watch(formattersProvider);
    final config = ref.watch(appConfigProvider);
    final appInfo = ref.watch(appInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: l10n.settingsLanguage),
                AppCard(
                  outlined: true,
                  padding: EdgeInsets.zero,
                  child: RadioGroup<AppLanguage>(
                    groupValue: settings.language,
                    onChanged: (value) {
                      if (value != null) notifier.setLanguage(value);
                    },
                    child: Column(
                      children: [
                        for (final language in AppLanguage.values)
                          RadioListTile<AppLanguage>(
                            value: language,
                            title: Text(language.nativeName),
                            subtitle:
                                language.nativeName == language.englishName
                                ? null
                                : Text(language.englishName),
                          ),
                      ],
                    ),
                  ),
                ),
                SectionHeader(title: l10n.settingsAppearance),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.brightness_auto_outlined),
                      label: Text(l10n.settingsThemeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(l10n.settingsThemeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(l10n.settingsThemeDark),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (value) =>
                      notifier.setThemeMode(value.first),
                ),
                SectionHeader(title: l10n.settingsCalendar),
                AppCard(
                  outlined: true,
                  padding: EdgeInsets.zero,
                  child: RadioGroup<CalendarSystem>(
                    groupValue: settings.calendar,
                    onChanged: (value) {
                      if (value != null) notifier.setCalendar(value);
                    },
                    child: Column(
                      children: [
                        RadioListTile<CalendarSystem>(
                          value: CalendarSystem.auto,
                          title: Text(l10n.settingsCalendarAuto),
                          subtitle: Text(l10n.settingsCalendarAutoHint),
                        ),
                        RadioListTile<CalendarSystem>(
                          value: CalendarSystem.ethiopian,
                          title: Text(l10n.settingsCalendarEthiopian),
                        ),
                        RadioListTile<CalendarSystem>(
                          value: CalendarSystem.gregorian,
                          title: Text(l10n.settingsCalendarGregorian),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    l10n.settingsCalendarExample(
                      formatters.date(DateTime.now()),
                    ),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                SectionHeader(title: l10n.settingsNotifications),
                AppCard(
                  outlined: true,
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    value: settings.weatherAlerts,
                    onChanged: notifier.setWeatherAlerts,
                    secondary: const Icon(Icons.thunderstorm_outlined),
                    title: Text(l10n.settingsWeatherAlerts),
                    subtitle: Text(l10n.settingsWeatherAlertsHint),
                  ),
                ),
                SectionHeader(title: l10n.settingsAbout),
                AppCard(
                  outlined: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BrandMark(size: 48),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AbbAbiyo',
                                  style: context.textTheme.titleMedium,
                                ),
                                if (appInfo.isKnown)
                                  Text(
                                    l10n.settingsVersion(
                                      '${appInfo.version} '
                                      '(${appInfo.buildNumber})',
                                    ),
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color:
                                              context.colors.onSurfaceVariant,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(l10n.settingsAboutText),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${l10n.settingsDataSource}: '
                        '${Uri.parse(config.apiBaseUrl).authority}',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.lg,
                        children: [
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () => openExternalLink(
                              context,
                              config.privacyPolicyUrl,
                            ),
                            icon: const Icon(Icons.privacy_tip_outlined),
                            label: Text(l10n.settingsPrivacyPolicy),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () =>
                                openExternalLink(context, config.termsUrl),
                            icon: const Icon(Icons.gavel_outlined),
                            label: Text(l10n.settingsTermsOfUse),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                OutlinedButton.icon(
                  onPressed: () => _logout(context, ref),
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(l10n.settingsLogout),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
