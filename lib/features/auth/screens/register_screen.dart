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
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/links.dart';
import '../../../core/widgets/location_fields.dart';
import '../../../core/widgets/state_views.dart';
import '../models/user.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_widgets.dart';

/// Account registration with the farmer's region, zone and woreda.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _region;
  String? _zone;
  String? _woreda;
  var _showLocationErrors = false;
  var _submitting = false;
  var _phoneTaken = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final locationValid = LocationFields.isComplete(_region, _zone, _woreda);
    setState(() {
      _showLocationErrors = !locationValid;
      _phoneTaken = false;
    });
    if (!formValid || !locationValid) return;

    TextInput.finishAutofillContext();
    setState(() => _submitting = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            RegistrationRequest(
              name: _name.text.trim(),
              phoneNumber: Validators.normalizePhone(_phone.text),
              password: _password.text,
              region: _region!,
              zone: _zone!,
              woreda: _woreda!.trim(),
            ),
          );
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.code == ApiErrorCode.phoneAlreadyRegistered) {
        setState(() => _phoneTaken = true);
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

    return Scaffold(
      appBar: AppBar(actions: const [LanguageMenuButton()]),
      body: AuthBody(
        children: [
          AuthHeader(
            title: l10n.authRegisterTitle,
            subtitle: l10n.authRegisterSubtitle,
          ),
          AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: l10n.authAccountSection,
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  ),
                  AppTextField(
                    controller: _name,
                    label: l10n.authFullNameLabel,
                    hint: l10n.authFullNameHint,
                    prefixIcon: Icons.person_outline_rounded,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: validators.fullName,
                  ),
                  const SizedBox(height: AppSpacing.lg),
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
                    autofillHints: const [AutofillHints.newPassword],
                    validator: validators.confirmPassword(() => _password.text),
                  ),
                  SectionHeader(title: l10n.authLocationSection),
                  LocationFields(
                    region: _region,
                    zone: _zone,
                    woreda: _woreda,
                    showErrors: _showLocationErrors,
                    enabled: !_submitting,
                    onChanged: (region, zone, woreda) => setState(() {
                      _region = region;
                      _zone = zone;
                      _woreda = woreda;
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_phoneTaken) ...[
            InfoBanner(
              message: l10n.errorPhoneAlreadyRegistered,
              tone: InfoBannerTone.error,
              icon: Icons.error_outline_rounded,
              action: TextButton(
                onPressed: context.goLogin,
                child: Text(l10n.authLoginLink),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text(
            l10n.authTerms,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const LegalNotice(),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.authCreateAccount,
            isLoading: _submitting,
            expand: true,
            onPressed: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          AuthFooterLink(
            question: l10n.authHaveAccountQuestion,
            action: l10n.authLoginLink,
            onPressed: context.goLogin,
          ),
        ],
      ),
    );
  }
}
