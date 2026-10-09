import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/links.dart';
import '../../community/models/post.dart';
import '../models/moderation.dart';
import '../providers/moderation_providers.dart';

/// Asks why [target] is reported, sends the report and thanks the user.
Future<void> reportContent(
  BuildContext context,
  WidgetRef ref,
  ReportTarget target,
) async {
  final choice = await showModalBottomSheet<(ReportReason, String)>(
    context: context,
    // Above the tab bar when opened from the community tab.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _ReportSheet(target: target),
  );
  if (choice == null || !context.mounted) return;
  final (reason, details) = choice;
  try {
    await ref
        .read(moderationRepositoryProvider)
        .report(target, reason, details: details);
    if (context.mounted) {
      showAppSnackBar(
        context,
        context.l10n.moderationReportSent,
        type: SnackType.success,
      );
    }
  } on Object catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
  }
}

/// Confirms and blocks [author]. Returns true when blocked.
Future<bool> confirmAndBlockUser(
  BuildContext context,
  WidgetRef ref,
  PostAuthor author,
) async {
  final l10n = context.l10n;
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.moderationBlockConfirmTitle(author.name),
    message: l10n.moderationBlockConfirmMessage,
    confirmLabel: l10n.moderationBlock,
    destructive: true,
    icon: Icons.block_rounded,
  );
  if (!confirmed || !context.mounted) return false;
  try {
    await ref.read(blockedUsersProvider.notifier).block(author);
    if (context.mounted) {
      showAppSnackBar(
        context,
        l10n.moderationBlocked(author.name),
        type: SnackType.success,
      );
    }
    return true;
  } on Object catch (error) {
    if (context.mounted) showErrorSnackBar(context, error);
    return false;
  }
}

/// Shows the community rules once per user (before their first post or
/// comment). Returns true when the user has agreed.
Future<bool> ensureGuidelinesAccepted(
  BuildContext context,
  WidgetRef ref,
) async {
  if (ref.read(guidelinesAcceptedProvider)) return true;
  final agreed = await showDialog<bool>(
    context: context,
    builder: (context) => const _GuidelinesDialog(),
  );
  if (agreed != true) return false;
  await ref.read(guidelinesAcceptedProvider.notifier).accept();
  return true;
}

class _ReportSheet extends StatefulWidget {
  const _ReportSheet({required this.target});

  final ReportTarget target;

  @override
  State<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<_ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (widget.target.type) {
      ReportTargetType.post => l10n.moderationReportPost,
      ReportTargetType.comment => l10n.moderationReportComment,
      ReportTargetType.user => l10n.moderationReportUser,
    };
    String label(ReportReason reason) => switch (reason) {
      ReportReason.spam => l10n.moderationReasonSpam,
      ReportReason.abuse => l10n.moderationReasonAbuse,
      ReportReason.misinformation => l10n.moderationReasonMisinformation,
      ReportReason.inappropriate => l10n.moderationReasonInappropriate,
      ReportReason.other => l10n.moderationReasonOther,
    };

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: context.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.moderationReportQuestion,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              RadioGroup<ReportReason>(
                groupValue: _reason,
                onChanged: (value) => setState(() => _reason = value),
                child: Column(
                  children: [
                    for (final reason in ReportReason.values)
                      RadioListTile<ReportReason>(
                        value: reason,
                        contentPadding: EdgeInsets.zero,
                        title: Text(label(reason)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _details,
                minLines: 1,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l10n.moderationReportDetailsHint,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton(
                onPressed: _reason == null
                    ? null
                    : () =>
                          Navigator.of(context).pop((_reason!, _details.text)),
                child: Text(l10n.moderationReportSubmit),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidelinesDialog extends ConsumerWidget {
  const _GuidelinesDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);
    final rules = [
      (Icons.handshake_outlined, l10n.guidelinesRuleRespect),
      (Icons.no_adult_content_outlined, l10n.guidelinesRuleSafe),
      (Icons.campaign_outlined, l10n.guidelinesRuleSpam),
      (Icons.health_and_safety_outlined, l10n.guidelinesRuleAdvice),
      (Icons.lock_person_outlined, l10n.guidelinesRulePrivacy),
    ];
    return AlertDialog(
      icon: Icon(Icons.groups_outlined, color: context.colors.primary),
      title: Text(l10n.guidelinesTitle, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.guidelinesIntro),
            const SizedBox(height: AppSpacing.md),
            for (final (icon, rule) in rules)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: context.colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(rule)),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.guidelinesEnforcement,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openExternalLink(context, config.termsUrl),
              child: Text(l10n.guidelinesReadTerms),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.guidelinesAgree),
        ),
      ],
    );
  }
}
