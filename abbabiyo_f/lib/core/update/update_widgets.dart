import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../utils/extensions.dart';
import '../widgets/images.dart';
import '../widgets/links.dart';
import '../widgets/state_views.dart';
import 'app_update.dart';

/// Shows [UpdateRequiredScreen] instead of the app when this build is below
/// the backend's minimum (wraps the router in `MaterialApp.builder`).
class UpdateGate extends ConsumerWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider).value;
    if (update?.status == AppUpdateStatus.required) {
      return UpdateRequiredScreen(policy: update!.policy);
    }
    return child;
  }
}

class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key, required this.policy});

  final AppUpdatePolicy policy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(size: 72),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    l10n.updateRequiredTitle,
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.updateRequiredMessage,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  FilledButton.icon(
                    onPressed: () =>
                        openExternalLink(context, policy.updateUrl),
                    icon: const Icon(Icons.system_update_rounded),
                    label: Text(l10n.updateNow),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "A new version is available" on the home screen, until closed.
class UpdateAvailableBanner extends ConsumerWidget {
  const UpdateAvailableBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider).value;
    final dismissed = ref.watch(dismissedUpdateProvider);
    if (update == null ||
        update.status != AppUpdateStatus.available ||
        dismissed >= update.policy.latestBuild) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: InfoBanner(
        icon: Icons.system_update_rounded,
        message: l10n.updateAvailable,
        action: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () =>
                  openExternalLink(context, update.policy.updateUrl),
              child: Text(l10n.updateNow),
            ),
            IconButton(
              tooltip: l10n.commonClose,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => ref
                  .read(dismissedUpdateProvider.notifier)
                  .dismiss(update.policy.latestBuild),
            ),
          ],
        ),
      ),
    );
  }
}
