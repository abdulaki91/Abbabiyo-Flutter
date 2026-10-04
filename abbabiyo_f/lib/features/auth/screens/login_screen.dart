import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/config/app_config.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/state_views.dart';
import '../data/mock/auth_mock_data.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Phone + password login. Navigation after success is handled by the
/// router's auth redirect.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  var _submitting = false;
  var _invalidCredentials = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _invalidCredentials = false);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    setState(() => _submitting = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(
            phoneNumber: Validators.normalizePhone(_phone.text),
            password: _password.text,
          );
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.code == ApiErrorCode.invalidCredentials) {
        setState(() => _invalidCredentials = true);
      } else {
        showErrorSnackBar(context, error);
      }
    } on Object catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = context.validators;
    final auth = ref.watch(authControllerProvider);
    final isDemo = ref.watch(appConfigProvider).useMockData;
    final exitReason = auth is Unauthenticated ? auth.reason : null;

    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenuButton()]),
      body: AuthBody(
        children: [
          AuthHeader(
            title: l10n.authLoginTitle,
            subtitle: l10n.authLoginSubtitle,
          ),
          if (exitReason == AuthExitReason.sessionExpired)
            _Banner(
              message: l10n.errorUnauthorized,
              tone: InfoBannerTone.warning,
            ),
          if (exitReason == AuthExitReason.accountDeleted)
            _Banner(
              message: l10n.authAccountDeleted,
              tone: InfoBannerTone.info,
            ),
          if (isDemo)
            _Banner(
              message: l10n.authDemoHint(
                AuthMockData.demoPhone,
                AuthMockData.demoPassword,
              ),
              tone: InfoBannerTone.info,
            ),
          AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: _phone,
                    label: l10n.authPhoneLabel,
                    hint: '09XXXXXXXX',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
                    ],
                    validator: validators.phone,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PasswordField(
                    controller: _password,
                    label: l10n.authPasswordLabel,
                    showTooltip: l10n.authShowPassword,
                    hideTooltip: l10n.authHidePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: validators.password,
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: context.pushForgotPassword,
              child: Text(l10n.authForgotPassword),
            ),
          ),
          if (_invalidCredentials)
            _Banner(
              message: l10n.errorInvalidCredentials,
              tone: InfoBannerTone.error,
            ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.authLoginButton,
            isLoading: _submitting,
            expand: true,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.lg),
          AuthFooterLink(
            question: l10n.authNoAccount,
            action: l10n.authRegisterLink,
            onPressed: context.goRegister,
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, required this.tone});

  final String message;
  final InfoBannerTone tone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: InfoBanner(
        message: message,
        tone: tone,
        icon: switch (tone) {
          InfoBannerTone.error => Icons.error_outline_rounded,
          InfoBannerTone.warning => Icons.lock_clock_outlined,
          _ => Icons.info_outline_rounded,
        },
      ),
    );
  }
}
