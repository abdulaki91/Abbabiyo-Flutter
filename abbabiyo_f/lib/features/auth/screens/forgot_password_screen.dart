import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/state_views.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Step 1 of password recovery: request an SMS code.
///
/// BACKEND GAP: the backend has no reset endpoints yet; with the real API the
/// screen explains that the feature is not available (mock mode simulates
/// the full flow).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  var _submitting = false;
  var _unavailable = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final phone = Validators.normalizePhone(_phone.text);
    try {
      await ref.read(passwordResetRepositoryProvider).requestResetCode(phone);
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.authCodeSent,
        type: SnackType.success,
      );
      context.pushResetPassword(phone);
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
    return Scaffold(
      appBar: AppBar(),
      body: AuthBody(
        children: [
          AuthHeader(
            icon: Icons.lock_reset_rounded,
            title: l10n.authForgotTitle,
            subtitle: l10n.authForgotSubtitle,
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
            child: AppTextField(
              controller: _phone,
              label: l10n.authPhoneLabel,
              hint: '09XXXXXXXX',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
              ],
              onFieldSubmitted: (_) => _submit(),
              validator: context.validators.phone,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: l10n.authSendCode,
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
