import 'package:abbabiyo/core/config/app_config.dart';
import 'package:abbabiyo/core/config/app_info.dart';
import 'package:abbabiyo/core/l10n/l10n.dart';
import 'package:abbabiyo/core/widgets/links.dart';
import 'package:abbabiyo/features/settings/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('legal pages are served by the backend', () {
    const config = AppConfig(
      apiBaseUrl: 'https://api.example.com/',
      diseaseDetectorUrl: '',
      openMeteoBaseUrl: '',
    );
    expect(config.privacyPolicyUrl, 'https://api.example.com/privacy');
    expect(config.termsUrl, 'https://api.example.com/terms');
  });

  test('app info reads the installed version and build', () {
    final info = AppInfo.fromPackageInfo(
      PackageInfo(
        appName: 'Abbabiyo',
        packageName: 'com.abdulaki.Abbabiyo',
        version: '2.0.0',
        buildNumber: '9',
      ),
    );
    expect(info.version, '2.0.0');
    expect(info.buildNumber, 9);
    expect(info.isKnown, isTrue);
    expect(AppInfo.unknown.isKnown, isFalse);
  });

  for (final language in AppLanguage.values) {
    testWidgets(
      'the sign-up notice links both legal pages (${language.code})',
      (tester) async {
        await pumpApp(
          tester,
          const Scaffold(body: LegalNotice()),
          language: language,
        );
        final l10n = lookupAppLocalizations(language.locale);
        final text = tester
            .widget<RichText>(find.byType(RichText).first)
            .text
            .toPlainText();
        expect(text, contains(l10n.settingsTermsOfUse));
        expect(text, contains(l10n.settingsPrivacyPolicy));
        expect(text, isNot(contains('\u0001')));
        expect(text, isNot(contains('\u0002')));
      },
    );
  }

  testWidgets('About shows the version and links to the legal pages', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const SettingsScreen(),
      overrides: [
        appInfoProvider.overrideWithValue(
          const AppInfo(version: '2.0.0', buildNumber: 9),
        ),
      ],
    );
    final privacy = find.text(enL10n.settingsPrivacyPolicy);
    await tester.ensureVisible(privacy);
    expect(privacy, findsOneWidget);
    expect(find.text(enL10n.settingsTermsOfUse), findsOneWidget);
    expect(find.text(enL10n.settingsVersion('2.0.0 (9)')), findsOneWidget);
  });
}
