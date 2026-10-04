import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/state_views.dart';
import '../models/farm_location.dart';
import '../providers/farms_providers.dart';

/// Create ([farmId] null) or edit a farm location.
class FarmFormScreen extends ConsumerWidget {
  const FarmFormScreen({super.key, this.farmId});

  final int? farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = farmId;
    final title = id == null ? l10n.farmsAddTitle : l10n.farmsEditTitle;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const _FarmForm(),
      );
    }
    final farm = ref.watch(farmByIdProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: switch (farm) {
        AsyncData(value: final value?) => _FarmForm(initial: value),
        AsyncData() => EmptyView(
          icon: Icons.search_off_rounded,
          title: l10n.farmsNotFound,
        ),
        AsyncError(:final error) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(farmsProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _FarmForm extends ConsumerStatefulWidget {
  const _FarmForm({this.initial});

  final FarmLocation? initial;

  @override
  ConsumerState<_FarmForm> createState() => _FarmFormState();
}

class _FarmFormState extends ConsumerState<_FarmForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _lat = TextEditingController(
    text: widget.initial?.lat.toStringAsFixed(6),
  );
  late final _lon = TextEditingController(
    text: widget.initial?.lon.toStringAsFixed(6),
  );
  var _locating = false;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _locating = true);
    try {
      final position = await ref
          .read(locationServiceProvider)
          .currentPosition();
      if (!mounted) return;
      _lat.text = position.lat.toStringAsFixed(6);
      _lon.text = position.lon.toStringAsFixed(6);
      showAppSnackBar(
        context,
        context.l10n.farmsLocationFound,
        type: SnackType.success,
      );
    } on Object catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final notifier = ref.read(farmsProvider.notifier);
    final name = _name.text.trim();
    final lat = double.parse(_lat.text.trim());
    final lon = double.parse(_lon.text.trim());
    try {
      final initial = widget.initial;
      if (initial == null) {
        await notifier.add(name: name, lat: lat, lon: lon);
      } else {
        await notifier.edit(farmId: initial.id, name: name, lat: lat, lon: lon);
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.farmsSaved,
        type: SnackType.success,
      );
      context.pop();
    } on Object catch (error) {
      if (mounted) showErrorSnackBar(context, error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final validators = context.validators;
    final numberFormatter = FilteringTextInputFormatter.allow(
      RegExp(r'^-?\d*\.?\d*'),
    );

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          PageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _name,
                  label: l10n.farmsNameLabel,
                  hint: l10n.farmsNameHint,
                  prefixIcon: Icons.agriculture_outlined,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  validator: validators.maxLength(255),
                ),
                SectionHeader(title: l10n.farmsLocationSection),
                Text(
                  l10n.farmsLocationSectionHint,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton.tonal(
                  label: l10n.farmsUseCurrentLocation,
                  icon: Icons.my_location_rounded,
                  isLoading: _locating,
                  expand: true,
                  onPressed: _saving ? null : _useCurrentLocation,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.farmsManualEntry,
                  style: context.textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _lat,
                        label: l10n.farmsLatitude,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [numberFormatter],
                        textInputAction: TextInputAction.next,
                        validator: validators.numberInRange(-90, 90),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppTextField(
                        controller: _lon,
                        label: l10n.farmsLongitude,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        inputFormatters: [numberFormatter],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _save(),
                        validator: validators.numberInRange(-180, 180),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.farmsCoordinatesHelper,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                AppButton(
                  label: l10n.farmsSave,
                  icon: Icons.check_rounded,
                  isLoading: _saving,
                  expand: true,
                  onPressed: _locating ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
