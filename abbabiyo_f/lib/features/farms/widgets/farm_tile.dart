import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/farm_location.dart';

enum _FarmAction { edit, delete }

/// A farm in the farms list, with its active state and actions.
class FarmTile extends ConsumerWidget {
  const FarmTile({
    super.key,
    required this.farm,
    required this.isActive,
    required this.onSetActive,
    required this.onEdit,
    required this.onDelete,
  });

  final FarmLocation farm;
  final bool isActive;
  final VoidCallback onSetActive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final formatters = ref.watch(formattersProvider);
    final createdAt = farm.createdAt;

    return AppCard(
      onTap: isActive ? null : onSetActive,
      outlined: !isActive,
      color: isActive ? colors.primaryContainer.withValues(alpha: 0.45) : null,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          IconBadge(
            icon: Icons.agriculture_rounded,
            size: 48,
            backgroundColor: isActive ? colors.primary : null,
            color: isActive ? colors.onPrimary : null,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  farm.name,
                  style: context.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        farm.coordinatesLabel,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (createdAt != null)
                  Text(
                    l10n.farmsAddedOn(formatters.date(createdAt)),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (isActive)
                  StatusChip(
                    label: l10n.farmsActiveBadge,
                    icon: Icons.check_circle_rounded,
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  )
                else
                  TextButton.icon(
                    onPressed: onSetActive,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: const Icon(Icons.radio_button_unchecked, size: 18),
                    label: Text(l10n.farmsSetActive),
                  ),
              ],
            ),
          ),
          PopupMenuButton<_FarmAction>(
            tooltip: l10n.farmsOpenOnMapTooltip,
            onSelected: (action) => switch (action) {
              _FarmAction.edit => onEdit(),
              _FarmAction.delete => onDelete(),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _FarmAction.edit,
                child: ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.commonEdit),
                ),
              ),
              PopupMenuItem(
                value: _FarmAction.delete,
                child: ListTile(
                  leading: Icon(Icons.delete_outline, color: colors.error),
                  title: Text(
                    l10n.commonDelete,
                    style: TextStyle(color: colors.error),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
