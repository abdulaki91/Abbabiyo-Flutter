import 'package:abbabiyo_f/core/l10n/l10n.dart';
import 'package:abbabiyo_f/core/settings/app_settings.dart';
import 'package:abbabiyo_f/core/storage/key_value_store.dart';
import 'package:abbabiyo_f/features/auth/data/auth_api_repository.dart';
import 'package:abbabiyo_f/features/auth/data/mock/auth_mock_data.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/auth/screens/forgot_password_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/login_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/register_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/welcome_screen.dart';
import 'package:abbabiyo_f/features/settings/screens/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

ProviderContainer _container(WidgetTester tester, Type type) =>
    ProviderScope.containerOf(tester.element(find.byType(type)));

void main() {
  group('LoginScreen', () {
    testWidgets('validates the form', (tester) async {
      await pumpApp(tester, const LoginScreen());
      await tester.tap(find.text(enL10n.authLoginButton));
      await tester.pumpAndSettle();
      expect(find.text(enL10n.validationRequired), findsNWidgets(2));
    });

    testWidgets('logs in with the demo account', (tester) async {
      await pumpApp(tester, const LoginScreen());
      await tester.pumpAndSettle();
      expect(find.textContaining(AuthMockData.demoPhone), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, enL10n.authPhoneLabel),
        '+251 911 223 344',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, enL10n.authPasswordLabel),
        AuthMockData.demoPassword,
      );
      await tester.tap(find.text(enL10n.authLoginButton));
      await tester.pumpAndSettle();

      final container = _container(tester, LoginScreen);
      expect(container.read(authControllerProvider), isA<Authenticated>());
    });

    testWidgets('shows a generic message for wrong credentials', (
      tester,
    ) async {
      await pumpApp(tester, const LoginScreen());
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, enL10n.authPhoneLabel),
        '0911223344',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, enL10n.authPasswordLabel),
        'wrong-password',
      );
      await tester.tap(find.text(enL10n.authLoginButton));
      await tester.pumpAndSettle();
      expect(find.text(enL10n.errorInvalidCredentials), findsOneWidget);
    });
  });

  testWidgets('welcome screen switches the app language', (tester) async {
    await pumpApp(tester, const WelcomeScreen());
    await tester.tap(find.text(AppLanguage.amharic.nativeName));
    await tester.pumpAndSettle();
    final container = _container(tester, WelcomeScreen);
    expect(container.read(appLanguageProvider), AppLanguage.amharic);
  });

  testWidgets('register requires a name and a location', (tester) async {
    await pumpApp(tester, const RegisterScreen());
    await tester.ensureVisible(find.text(enL10n.authCreateAccount));
    await tester.tap(find.text(enL10n.authCreateAccount));
    await tester.pumpAndSettle();
    expect(find.text(enL10n.validationRequired), findsWidgets);
  });

  testWidgets('forgot password explains the missing backend support', (
    tester,
  ) async {
    await pumpApp(
      tester,
      const ForgotPasswordScreen(),
      overrides: [
        passwordResetRepositoryProvider.overrideWithValue(
          const ApiPasswordResetRepository(),
        ),
      ],
    );
    await tester.enterText(find.byType(TextFormField), '0911223344');
    await tester.tap(find.text(enL10n.authSendCode));
    await tester.pumpAndSettle();
    expect(find.text(enL10n.authResetUnavailable), findsOneWidget);
  });

  testWidgets('settings change the theme and the alerts', (tester) async {
    final store = InMemoryKeyValueStore();
    await pumpApp(tester, const SettingsScreen(), keyValueStore: store);
    await tester.tap(find.text(enL10n.settingsThemeDark));
    await tester.pumpAndSettle();
    final container = _container(tester, SettingsScreen);
    expect(container.read(appSettingsProvider).themeMode, ThemeMode.dark);
    expect(store.getString(StorageKeys.themeMode), 'dark');

    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(container.read(appSettingsProvider).weatherAlerts, isFalse);
  });
}
