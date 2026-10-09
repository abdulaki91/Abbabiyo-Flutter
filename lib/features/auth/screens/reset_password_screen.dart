import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Step 2 of password recovery: the SMS code + a new password. The code can
/// be sent again once the resend countdown ends.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _submitting = false;
  var _resending = false;

  /// The backend allows a new code once a minute.
  static const _resendDelay = Duration(seconds: 60);
  Timer? _resendTimer;
  var _resendSeconds = _resendDelay.inSeconds;

  @override
  void initState() {
    super.initState();
    _startResendCountdown(_resendDelay);
  }

  void _startResendCountdown(Duration delay) {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = delay.inSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSeconds <= 1) timer.cancel();
      setState(() => _resendSeconds--);
    });
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      final delay = await ref
          .read(passwordResetRepositoryProvider)
          .requestResetCode(
            widget.phone,
            languageCode: ref.read(appLanguageProvider).code,
          );
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.authCodeSent,
        type: SnackType.success,
      );
      _startResendCountdown(delay);
    } on ApiException catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(passwordResetRepositoryProvider)
          .resetPassword(
            phoneNumber: widget.phone,
            code: _code.text.trim(),
            newPassword: _password.text,
          );
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.authResetSuccess,
        type: SnackType.success,
      );
      context.goLogin();
    } on ApiException catch (error) {
      if (!mounted) return;
      showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = context.validators;
    return Scaffold(
      appBar: AppBar(),
      body: AuthBody(
        children: [
          AuthHeader(
            icon: Icons.sms_outlined,
            title: l10n.authResetTitle,
            subtitle: l10n.authResetSubtitle(widget.phone),
          ),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _code,
                  label: l10n.authCodeLabel,
                  prefixIcon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) =>
                      RegExp(r'^\d{6}$').hasMatch(value?.trim() ?? '')
                      ? null
                      : l10n.authCodeInvalid,
                ),
                const SizedBox(height: AppSpacing.sm),
                PasswordField(
                  controller: _password,
                  label: l10n.authNewPasswordLabel,
                  showTooltip: l10n.authShowPassword,
                  hideTooltip: l10n.authHidePassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: validators.password,
                ),
                const SizedBox(height: AppSpacing.lg),
                PasswordField(
                  controller: _confirm,
                  label: l10n.authConfirmPasswordLabel,
                  showTooltip: l10n.authShowPassword,
                  hideTooltip: l10n.authHidePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: validators.confirmPassword(() => _password.text),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: l10n.authResetButton,
            isLoading: _submitting,
            expand: true,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton.text(
            label: _resendSeconds > 0
                ? l10n.authResendCodeIn(_resendSeconds)
                : l10n.authResendCode,
            isLoading: _resending,
            onPressed: _resendSeconds > 0 ? null : _resend,
          ),
          AppButton.text(label: l10n.authGoToLogin, onPressed: context.goLogin),
        ],
      ),
    );
  }
}
