import 'package:abbabiyo_f/core/l10n/l10n.dart';
import 'package:abbabiyo_f/core/settings/app_settings.dart';
import 'package:abbabiyo_f/core/storage/key_value_store.dart';
import 'package:abbabiyo_f/core/network/api_exception.dart';
import 'package:abbabiyo_f/features/auth/data/auth_repository.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/auth/screens/forgot_password_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/login_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/register_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/reset_password_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/welcome_screen.dart';
import 'package:abbabiyo_f/features/settings/screens/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/auth/auth_test_data.dart';
import '../../fakes/auth/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

/// Records reset-code requests and fails them with [error].
final class _FailingReset implements PasswordResetRepository {
  _FailingReset(this.error);

  final ApiErrorCode error;
  final languages = <String>[];

  @override
  Future<Duration> requestResetCode(
    String phoneNumber, {
    required String languageCode,
  }) async {
    languages.add(languageCode);
    throw ApiException(error);
  }

  @override
  Future<void> resetPassword({
    required String phoneNumber,
    required String code,
    required String newPassword,
  }) async => throw ApiException(error);
}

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

      await tester.enterText(
        find.widgetWithText(TextFormField, enL10n.authPhoneLabel),
        '+251 911 223 344',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, enL10n.authPasswordLabel),
        AuthTestData.demoPassword,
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

  testWidgets('forgot password sends the SMS language and shows errors', (
    tester,
  ) async {
    final reset = _FailingReset(ApiErrorCode.tooManyRequests);
    await pumpApp(
      tester,
      const ForgotPasswordScreen(),
      language: AppLanguage.oromo,
      repositories: fakeRepositoryOverrides(passwordReset: reset),
    );
    await tester.enterText(find.byType(TextFormField), '0911223344');
    final om = lookupAppLocalizations(AppLanguage.oromo.locale);
    await tester.tap(find.text(om.authSendCode));
    await tester.pumpAndSettle();
    expect(reset.languages, ['om']);
    expect(find.text(om.errorTooManyRequests), findsOneWidget);
  });

  testWidgets('reset screen rejects a wrong code and allows a resend', (
    tester,
  ) async {
    final reset = FakePasswordResetRepository();
    await pumpApp(
      tester,
      const ResetPasswordScreen(phone: AuthTestData.demoPhone),
      repositories: fakeRepositoryOverrides(passwordReset: reset),
    );
    expect(find.text(enL10n.authResendCodeIn(60)), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(enL10n.authResendCodeIn(59)), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, enL10n.authCodeLabel),
      '000000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, enL10n.authNewPasswordLabel),
      'newpass1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, enL10n.authConfirmPasswordLabel),
      'newpass1',
    );
    await tester.tap(find.text(enL10n.authResetButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(enL10n.errorResetCodeInvalid), findsOneWidget);

    // The countdown timer stops at zero, so the screen can settle.
    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(enL10n.authResendCode));
    await tester.tap(find.text(enL10n.authResendCode));
    await tester.pump();
    expect(reset.requests.single.languageCode, 'en');
    expect(find.text(enL10n.authResendCodeIn(60)), findsOneWidget);

    // Dispose the screen so its countdown timer is cancelled.
    await tester.pumpWidget(const SizedBox());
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
