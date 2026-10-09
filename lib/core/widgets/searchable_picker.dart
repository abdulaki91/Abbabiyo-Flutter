import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../utils/extensions.dart';

/// An option shown by [showSearchablePicker].
final class PickerOption<T> {
  const PickerOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Full-height bottom sheet with a search box, for long lists such as
/// regions, zones and woredas. Returns the chosen value or null.
Future<T?> showSearchablePicker<T>(
  BuildContext context, {
  required String title,
  required List<PickerOption<T>> options,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _PickerSheet<T>(title: title, options: options, selected: selected),
  );
}

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<PickerOption<T>> options;
  final T? selected;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.trim().toLowerCase();
    final visible = query.isEmpty
        ? widget.options
        : widget.options
              .where((o) => o.label.toLowerCase().contains(query))
              .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title, style: context.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  autofocus: widget.options.length > 12,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: l10n.commonSearch,
                    prefixIcon: const Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: visible.isEmpty
                ? Center(child: Text(l10n.commonNoResults))
                : ListView.builder(
                    controller: scrollController,
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final option = visible[index];
                      final isSelected = option.value == widget.selected;
                      return ListTile(
                        title: Text(option.label),
                        selected: isSelected,
                        trailing: isSelected
                            ? const Icon(Icons.check_rounded)
                            : null,
                        onTap: () => Navigator.of(context).pop(option.value),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// A read-only form field that opens a picker when tapped.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.prefixIcon,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final IconData? prefixIcon;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: AppRadius.mdAll,
        child: InputDecorator(
          isEmpty: value == null || value!.isEmpty,
          decoration: InputDecoration(
            labelText: label,
            enabled: enabled,
            errorText: errorText,
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
            suffixIcon: const Icon(Icons.expand_more_rounded),
          ),
          child: Text(
            value ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
