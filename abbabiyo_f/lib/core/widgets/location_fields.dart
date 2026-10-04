import 'package:material_ui/material_ui.dart';

import '../constants/ethiopian_locations.dart';
import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import 'app_text_field.dart';
import 'searchable_picker.dart';

/// Cascading region → zone → woreda fields (registration, profile).
///
/// Values are the strings the backend stores. When no woreda list is known
/// for the chosen zone, a text field lets the user type it.
class LocationFields extends StatelessWidget {
  const LocationFields({
    super.key,
    required this.region,
    required this.zone,
    required this.woreda,
    required this.onChanged,
    this.showErrors = false,
    this.enabled = true,
  });

  final String? region;
  final String? zone;
  final String? woreda;

  /// Called with the full new selection (children reset when a parent
  /// changes).
  final void Function(String? region, String? zone, String? woreda) onChanged;

  /// Shows "required" errors for empty fields (after a submit attempt).
  final bool showErrors;
  final bool enabled;

  static bool isComplete(String? region, String? zone, String? woreda) =>
      (region?.isNotEmpty ?? false) &&
      (zone?.isNotEmpty ?? false) &&
      (woreda?.trim().isNotEmpty ?? false);

  String? _labelOf(List<LocationOption> options, String? value) {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final zones = EthiopianLocations.zonesFor(region);
    final woredas = EthiopianLocations.woredasFor(zone);
    final required = l10n.validationRequired;

    Future<void> pick({
      required String title,
      required List<LocationOption> options,
      required String? selected,
      required void Function(String value) onPicked,
    }) async {
      final value = await showSearchablePicker<String>(
        context,
        title: title,
        selected: selected,
        options: [
          for (final option in options)
            PickerOption(value: option.value, label: option.label),
        ],
      );
      if (value != null) onPicked(value);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickerField(
          label: l10n.authRegion,
          value: _labelOf(EthiopianLocations.regions, region),
          prefixIcon: Icons.map_outlined,
          enabled: enabled,
          errorText: showErrors && (region?.isEmpty ?? true) ? required : null,
          onTap: () => pick(
            title: l10n.authSelectRegion,
            options: EthiopianLocations.regions,
            selected: region,
            onPicked: (value) {
              if (value != region) onChanged(value, null, null);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PickerField(
          label: region == null ? l10n.authSelectRegionFirst : l10n.authZone,
          value: _labelOf(zones, zone),
          prefixIcon: Icons.layers_outlined,
          enabled: enabled && region != null,
          errorText: showErrors && region != null && (zone?.isEmpty ?? true)
              ? required
              : null,
          onTap: () => pick(
            title: l10n.authSelectZone,
            options: zones,
            selected: zone,
            onPicked: (value) {
              if (value != zone) onChanged(region, value, null);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (zone != null && woredas.isEmpty)
          AppTextField(
            key: ValueKey('woreda-$zone'),
            label: l10n.authWoreda,
            initialValue: woreda,
            prefixIcon: Icons.place_outlined,
            enabled: enabled,
            textCapitalization: TextCapitalization.words,
            onChanged: (value) => onChanged(region, zone, value),
            validator: (value) =>
                (value?.trim().isEmpty ?? true) ? required : null,
          )
        else
          PickerField(
            label: zone == null ? l10n.authSelectZoneFirst : l10n.authWoreda,
            value: _labelOf(woredas, woreda),
            prefixIcon: Icons.place_outlined,
            enabled: enabled && zone != null,
            errorText: showErrors && zone != null && (woreda?.isEmpty ?? true)
                ? required
                : null,
            onTap: () => pick(
              title: l10n.authSelectWoreda,
              options: woredas,
              selected: woreda,
              onPicked: (value) => onChanged(region, zone, value),
            ),
          ),
      ],
    );
  }
}
