import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/images.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/models/user.dart';
import '../../auth/providers/auth_providers.dart';
import '../../community/providers/community_providers.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';
import '../../farms/providers/farms_providers.dart';
import '../providers/profile_providers.dart';

/// Profile tab: account summary, shortcuts, preferences and sign-out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(farmsProvider)
      ..invalidate(myPostsProvider)
      ..invalidate(diagnosisHistoryProvider);
    await ref.read(authControllerProvider.notifier).refreshUser();
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.settingsLogoutConfirm,
      confirmLabel: l10n.settingsLogout,
      icon: Icons.logout_rounded,
    );
    if (confirmed) await ref.read(authControllerProvider.notifier).logout();
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.profileDeleteAccountTitle,
      message: l10n.profileDeleteAccountMessage,
      confirmLabel: l10n.profileDeleteAccount,
      destructive: true,
      icon: Icons.warning_amber_rounded,
    );
    if (!confirmed || !context.mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(canPop: false, child: LoadingView()),
    );
    try {
      await ref.read(profileRepositoryProvider).deleteAccount();
      navigator.pop();
      await ref.read(authControllerProvider.notifier).accountDeleted();
    } on Object catch (error) {
      navigator.pop();
      if (context.mounted) showErrorSnackBar(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider);
    final stats = ref.watch(profileStatsProvider);
    final language = ref.watch(appLanguageProvider);

    if (user == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _ProfileHeader(user: user)),
            SliverPageBody(
              vertical: AppSpacing.lg,
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      _StatTile(
                        icon: Icons.agriculture_outlined,
                        value: stats.farms,
                        label: l10n.profileStatFarms,
                        onTap: context.pushFarms,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatTile(
                        icon: Icons.center_focus_strong_outlined,
                        value: stats.diagnoses,
                        label: l10n.profileStatDiagnoses,
                        onTap: context.pushDiagnosisHistory,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatTile(
                        icon: Icons.article_outlined,
                        value: stats.posts,
                        label: l10n.profileStatPosts,
                        onTap: context.pushMyPosts,
                      ),
                    ],
                  ),
                  SectionHeader(title: l10n.profileAccountSection),
                  _MenuGroup(
                    children: [
                      _MenuTile(
                        icon: Icons.edit_outlined,
                        title: l10n.profileEdit,
                        onTap: context.pushEditProfile,
                      ),
                      _MenuTile(
                        icon: Icons.lock_outline_rounded,
                        title: l10n.profileChangePassword,
                        onTap: context.pushChangePassword,
                      ),
                      _MenuTile(
                        icon: Icons.block_rounded,
                        title: l10n.moderationBlockedUsersTitle,
                        onTap: context.pushBlockedUsers,
                      ),
                    ],
                  ),
                  SectionHeader(title: l10n.profileFarmingSection),
                  _MenuGroup(
                    children: [
                      _MenuTile(
                        icon: Icons.agriculture_outlined,
                        title: l10n.farmsTitle,
                        onTap: context.pushFarms,
                      ),
                      _MenuTile(
                        icon: Icons.medication_outlined,
                        title: l10n.treatmentsTitle,
                        onTap: context.pushTreatments,
                      ),
                      _MenuTile(
                        icon: Icons.history_rounded,
                        title: l10n.diagnosisHistoryTitle,
                        onTap: context.pushDiagnosisHistory,
                      ),
                      _MenuTile(
                        icon: Icons.forum_outlined,
                        title: l10n.chatHistoryTitle,
                        onTap: context.pushChatHistory,
                      ),
                      _MenuTile(
                        icon: Icons.article_outlined,
                        title: l10n.communityMyPosts,
                        onTap: context.pushMyPosts,
                      ),
                    ],
                  ),
                  SectionHeader(title: l10n.profilePreferencesSection),
                  _MenuGroup(
                    children: [
                      _MenuTile(
                        icon: Icons.settings_outlined,
                        title: l10n.settingsTitle,
                        subtitle: language.nativeName,
                        onTap: context.pushSettings,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _MenuGroup(
                    children: [
                      _MenuTile(
                        icon: Icons.logout_rounded,
                        title: l10n.settingsLogout,
                        onTap: () => _logout(context, ref),
                      ),
                      _MenuTile(
                        icon: Icons.delete_forever_outlined,
                        title: l10n.profileDeleteAccount,
                        destructive: true,
                        onTap: () => _deleteAccount(context, ref),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader({required this.user});

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final textTheme = context.textTheme;
    final onBrand = context.semanticColors.onBrandGradient;
    final createdAt = user.createdAt;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: context.semanticColors.brandGradient,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: UserAvatar(
                  name: user.name,
                  imageUrl: user.profilePicture,
                  radius: 44,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                user.name,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(color: onBrand),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                user.phoneNumber,
                style: textTheme.bodyMedium?.copyWith(
                  color: onBrand.withValues(alpha: 0.85),
                ),
              ),
              if (user.locationLabel.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: onBrand.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        user.locationLabel,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: onBrand.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (createdAt != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.profileMemberSince(formatters.date(createdAt)),
                  style: textTheme.labelSmall?.copyWith(
                    color: onBrand.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final int? value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        onTap: onTap,
        outlined: true,
        semanticLabel: '$label: ${value ?? ''}',
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md,
          horizontal: AppSpacing.sm,
        ),
        child: ExcludeSemantics(
          child: Column(
            children: [
              Icon(icon, color: context.colors.primary),
              const SizedBox(height: AppSpacing.xs),
              Text(
                value?.toString() ?? '–',
                style: context.textTheme.titleLarge,
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      outlined: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 56),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? context.colors.error : null;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: destructive ? null : const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
