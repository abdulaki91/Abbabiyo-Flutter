import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/input_rates.dart';
import '../widgets/amount_format.dart';

/// Works out seed, NPS and urea for a field from the Ministry of
/// Agriculture's general recommendations ([cropGuides]).
class FertilizerCalculatorScreen extends ConsumerStatefulWidget {
  const FertilizerCalculatorScreen({super.key});

  @override
  ConsumerState<FertilizerCalculatorScreen> createState() =>
      _FertilizerCalculatorScreenState();
}

class _FertilizerCalculatorScreenState
    extends ConsumerState<FertilizerCalculatorScreen> {
  final _area = TextEditingController();
  var _guide = cropGuides.first;
  var _unit = FieldUnit.hectare;
  late ConditionRates _rates = _guide.conditions.first;
  late SeedRate? _seedOption = _guide.seedOptions.firstOrNull;

  @override
  void initState() {
    super.initState();
    _area.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _area.dispose();
    super.dispose();
  }

  void _selectCrop(CropGuide guide) => setState(() {
    _guide = guide;
    _rates = guide.conditions.first;
    _seedOption = guide.seedOptions.firstOrNull;
  });

  /// The entered size in the chosen unit; null when empty or not a number.
  double? get _enteredSize =>
      double.tryParse(_area.text.trim().replaceAll(',', '.'));

  double get _maxSize => maxFieldHectares / _unit.hectares;

  String? _sizeError(AppFormatters formatters) {
    final size = _enteredSize;
    if (_area.text.trim().isEmpty || size == null) return null;
    if (size <= 0) return context.l10n.calculatorAreaInvalid;
    if (size > _maxSize) {
      return context.l10n.calculatorAreaTooLarge(formatters.number(_maxSize));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final size = _enteredSize;
    final sizeError = _sizeError(formatters);
    final amounts = size != null && size > 0 && sizeError == null
        ? calculateInputs(
            guide: _guide,
            rates: _rates,
            seedOption: _seedOption,
            hectares: size * _unit.hectares,
          )
        : null;
    final conditions = _guide.conditions;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.calculatorTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: l10n.calculatorCrop,
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final guide in cropGuides)
                      ChoiceChip(
                        label: Text(guide.crop.label(l10n)),
                        selected: guide == _guide,
                        onSelected: (_) => _selectCrop(guide),
                      ),
                  ],
                ),
                SectionHeader(title: l10n.calculatorFieldSize),
                SegmentedButton<FieldUnit>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: FieldUnit.hectare,
                      label: Text(l10n.calculatorHectares),
                    ),
                    ButtonSegment(
                      value: FieldUnit.timad,
                      label: Text(l10n.calculatorTimad),
                    ),
                  ],
                  selected: {_unit},
                  onSelectionChanged: (selection) =>
                      setState(() => _unit = selection.first),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  key: const ValueKey('calculator-area'),
                  controller: _area,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*[.,]?\d{0,3}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.calculatorAreaLabel,
                    hintText: '0.5',
                    suffixText: _unit == FieldUnit.hectare
                        ? l10n.calculatorHectares
                        : l10n.calculatorTimad,
                    errorText: sizeError,
                    errorMaxLines: 2,
                  ),
                ),
                if (_unit == FieldUnit.timad) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.calculatorTimadNote,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (conditions.length > 1) ...[
                  SectionHeader(title: l10n.calculatorFieldCondition),
                  _OptionList<ConditionRates>(
                    options: conditions,
                    selected: _rates,
                    label: (rates) => rates.condition!.label(l10n),
                    onSelected: (rates) => setState(() => _rates = rates),
                  ),
                ],
                if (_guide.seedOptions.length > 1) ...[
                  SectionHeader(title: l10n.calculatorSeedType),
                  _OptionList<SeedRate>(
                    options: _guide.seedOptions,
                    selected: _seedOption,
                    label: (option) => option.option.label(l10n),
                    onSelected: (option) =>
                        setState(() => _seedOption = option),
                  ),
                ],
                SectionHeader(title: l10n.calculatorResultsTitle),
                if (amounts == null)
                  InfoBanner(
                    message: l10n.calculatorEnterArea,
                    icon: Icons.straighten_rounded,
                  )
                else
                  _Results(
                    guide: _guide,
                    rates: _rates,
                    seedOption: _seedOption,
                    amounts: amounts,
                  ),
                SectionHeader(title: l10n.calculatorWhenToApply),
                Text(
                  _guide.timing.text(l10n),
                  style: context.textTheme.bodyMedium,
                ),
                if ((_guide.extraUrea, amounts?.extraUrea) case (
                  final extra?,
                  final amount?,
                )) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    extra.text(l10n, formatAmount(amount, l10n, formatters)),
                    style: context.textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                InfoBanner(
                  message: l10n.calculatorDisclaimer,
                  icon: Icons.support_agent_rounded,
                  tone: InfoBannerTone.warning,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.calculatorSourceLabel(_guide.source.label(l10n)),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                SizedBox(
                  height: AppSpacing.xxl + MediaQuery.paddingOf(context).bottom,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mutually exclusive options with labels that may wrap over several lines
/// (the official condition names are long).
class _OptionList<T> extends StatelessWidget {
  const _OptionList({
    required this.options,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<T> options;
  final T? selected;
  final String Function(T option) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (final option in options)
          Semantics(
            selected: option == selected,
            inMutuallyExclusiveGroup: true,
            button: true,
            label: label(option),
            excludeSemantics: true,
            child: Material(
              color: option == selected
                  ? colors.secondaryContainer
                  : colors.surfaceContainerLow,
              borderRadius: AppRadius.lgAll,
              child: InkWell(
                borderRadius: AppRadius.lgAll,
                onTap: () => onSelected(option),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        option == selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: option == selected
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          label(option),
                          style: context.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({
    required this.guide,
    required this.rates,
    required this.seedOption,
    required this.amounts,
  });

  final CropGuide guide;
  final ConditionRates rates;
  final SeedRate? seedOption;
  final InputAmounts amounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formatters = ref.watch(formattersProvider);
    final colors = context.colors;
    String perHectare(Rate rate) =>
        l10n.calculatorKgPerHectare(formatKgNumber(rate, formatters));
    String? bags(Rate amount) => switch (formatBags(amount, formatters)) {
      final count? => l10n.calculatorBags(count),
      null => null,
    };

    return AppCard(
      outlined: true,
      child: Column(
        spacing: AppSpacing.lg,
        children: [
          _AmountRow(
            icon: Icons.grass_rounded,
            iconColor: colors.primary,
            title: l10n.calculatorSeed,
            amount: formatAmount(amounts.seed, l10n, formatters),
            details: [perHectare(guide.seedRate(rates, seedOption))],
          ),
          _AmountRow(
            icon: Icons.science_outlined,
            iconColor: colors.tertiary,
            title: l10n.calculatorNps,
            amount: formatAmount(amounts.nps, l10n, formatters),
            details: [perHectare(rates.nps), ?bags(amounts.nps)],
          ),
          _AmountRow(
            icon: Icons.science_rounded,
            iconColor: colors.secondary,
            title: l10n.calculatorUrea,
            amount: amounts.urea.isNone
                ? l10n.calculatorUreaNotNeeded
                : formatAmount(amounts.urea, l10n, formatters),
            details: amounts.urea.isNone
                ? const []
                : [perHectare(rates.urea), ?bags(amounts.urea)],
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.amount,
    required this.details,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String amount;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: icon,
            size: 44,
            color: iconColor,
            backgroundColor: iconColor.withValues(alpha: 0.14),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(amount, style: context.textTheme.titleLarge),
                for (final detail in details)
                  Text(
                    detail,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
