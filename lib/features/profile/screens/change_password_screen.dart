import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/profile_providers.dart';

/// Change the account password.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _saving = false;
  ApiException? _error;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final token = await ref
          .read(profileRepositoryProvider)
          .changePassword(
            currentPassword: _current.text,
            newPassword: _password.text,
          );
      if (token != null) {
        await ref.read(authControllerProvider.notifier).replaceToken(token);
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.profilePasswordChanged,
        type: SnackType.success,
      );
      context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      final inline =
          error.code == ApiErrorCode.currentPasswordIncorrect ||
          error.code == ApiErrorCode.passwordChangeUnavailable;
      if (inline) {
        setState(() => _error = error);
      } else {
        showErrorSnackBar(context, error);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = context.validators;
    final error = _error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileChangePassword)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        children: [
          PageBody(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InfoBanner(message: l10n.profileChangePasswordHint),
                  const SizedBox(height: AppSpacing.xl),
                  PasswordField(
                    controller: _current,
                    label: l10n.profileCurrentPassword,
                    showTooltip: l10n.authShowPassword,
                    hideTooltip: l10n.authHidePassword,
                    textInputAction: TextInputAction.next,
                    validator: validators.required,
                  ),
                  const SizedBox(height: AppSpacing.lg),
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
                  if (error != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    InfoBanner(
                      message: context.errorMessage(error),
                      tone: error.code == ApiErrorCode.passwordChangeUnavailable
                          ? InfoBannerTone.warning
                          : InfoBannerTone.error,
                      icon: Icons.error_outline_rounded,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xxl),
                  AppButton(
                    label: l10n.profileChangePassword,
                    isLoading: _saving,
                    expand: true,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
