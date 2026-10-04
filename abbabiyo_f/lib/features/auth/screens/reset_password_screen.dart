import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/state_views.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Step 2 of password recovery: code + new password. BACKEND GAP (see
/// [ForgotPasswordScreen]).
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
  var _unavailable = false;

  @override
  void dispose() {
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
      if (error.code == ApiErrorCode.featureUnavailable) {
        setState(() => _unavailable = true);
      } else {
        showErrorSnackBar(context, error);
      }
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
          if (_unavailable) ...[
            InfoBanner(
              message: l10n.authResetUnavailable,
              tone: InfoBannerTone.warning,
              icon: Icons.construction_rounded,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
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
          AppButton.text(label: l10n.authGoToLogin, onPressed: context.goLogin),
        ],
      ),
    );
  }
}
