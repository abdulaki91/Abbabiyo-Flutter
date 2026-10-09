import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../../chat/providers/chat_providers.dart';
import '../../diagnosis/widgets/diagnosis_widgets.dart';
import '../providers/home_providers.dart';

/// Latest diagnoses, chats and own posts.
class RecentActivitySection extends ConsumerWidget {
  const RecentActivitySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final activity = ref.watch(recentActivityProvider).take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.homeRecentActivity),
        if (activity.isEmpty)
          AppCard(
            outlined: true,
            child: EmptyView(
              icon: Icons.timeline_rounded,
              title: l10n.homeRecentEmptyTitle,
              message: l10n.homeRecentEmptyMessage,
              compact: true,
            ),
          )
        else
          AppCard(
            outlined: true,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < activity.length; i++) ...[
                  if (i > 0) const Divider(indent: 64),
                  _ActivityTile(activity: activity[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ActivityTile extends ConsumerWidget {
  const _ActivityTile({required this.activity});

  final RecentActivity activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    final semantic = context.semanticColors;
    final time = formatters.relative(activity.date);

    final (icon, color, title, type, onTap) = switch (activity) {
      DiagnosisActivity(:final diagnosis) => (
        diagnosis.isHealthy
            ? Icons.verified_outlined
            : Icons.coronavirus_outlined,
        diagnosis.isHealthy ? semantic.success : semantic.warning,
        diagnosis.diseaseName(l10n),
        l10n.homeActivityDiagnosis,
        () => context.pushDiagnosisResult(diagnosis.id),
      ),
      ChatActivity(:final conversation) => (
        Icons.chat_bubble_outline_rounded,
        semantic.info,
        conversation.title,
        l10n.homeActivityChat,
        () {
          ref
              .read(chatControllerProvider.notifier)
              .openConversation(conversation.id);
          context.goChat();
        },
      ),
      PostActivity(:final post) => (
        Icons.article_outlined,
        colors.tertiary,
        post.text,
        l10n.homeActivityPost,
        () => context.pushPostDetail(post.id),
      ),
    };

    return ListTile(
      onTap: onTap,
      leading: IconBadge(
        icon: icon,
        size: 40,
        color: color,
        backgroundColor: color.withValues(alpha: 0.14),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('$type · $time'),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
