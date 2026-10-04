import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/images.dart';

/// First screen for signed-out users: brand, benefits, language choice.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _continue(WidgetRef ref, VoidCallback navigate) async {
    await ref.read(appSettingsProvider.notifier).completeOnboarding();
    navigate();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = ref.watch(appLanguageProvider);
    final textTheme = context.textTheme;
    const onPhoto = Colors.white;

    return Scaffold(
      backgroundColor: AppColors.brandNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            BrandAssets.welcomeHero,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.brandNavy.withValues(alpha: 0.35),
                  AppColors.brandNavy.withValues(alpha: 0.75),
                  AppColors.brandNavy.withValues(alpha: 0.96),
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: BrandMark(size: 84, full: true)),
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        l10n.authWelcomeTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineMedium?.copyWith(
                          color: onPhoto,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        l10n.authWelcomeSubtitle,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge?.copyWith(
                          color: onPhoto.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      _Benefit(
                        icon: Icons.center_focus_strong_rounded,
                        text: l10n.authBenefitDiagnose,
                      ),
                      _Benefit(
                        icon: Icons.chat_bubble_rounded,
                        text: l10n.authBenefitAssistant,
                      ),
                      _Benefit(
                        icon: Icons.wb_sunny_rounded,
                        text: l10n.authBenefitWeather,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        l10n.authChooseLanguage,
                        style: textTheme.labelLarge?.copyWith(color: onPhoto),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          for (final option in AppLanguage.values) ...[
                            if (option != AppLanguage.values.first)
                              const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: _LanguageOption(
                                language: option,
                                selected: option == language,
                                onTap: () => ref
                                    .read(appSettingsProvider.notifier)
                                    .setLanguage(option),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.brandGold,
                          foregroundColor: AppColors.brandNavy,
                        ),
                        onPressed: () => _continue(ref, context.goRegister),
                        child: Text(l10n.authCreateAccount),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: onPhoto,
                          side: BorderSide(
                            color: onPhoto.withValues(alpha: 0.7),
                          ),
                        ),
                        onPressed: () => _continue(ref, context.goLogin),
                        child: Text(l10n.authHaveAccount),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.brandGold.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.brandGold, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodyLarge?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: language.nativeName,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? AppColors.brandGold
            : Colors.white.withValues(alpha: 0.12),
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadius.mdAll,
              border: Border.all(
                color: selected
                    ? AppColors.brandGold
                    : Colors.white.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              language.nativeName,
              textAlign: TextAlign.center,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected ? AppColors.brandNavy : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
