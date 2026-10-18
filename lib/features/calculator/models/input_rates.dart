import 'package:flutter/foundation.dart';

import '../../../core/l10n/l10n.dart';

/// An amount per hectare (kg/ha), or a total amount in kg once multiplied by
/// a field size. The official recommendations often give a range; a single
/// value has `min == max`.
@immutable
final class Rate {
  const Rate(this.min, [double? max]) : max = max ?? min;

  static const none = Rate(0);

  final double min;
  final double max;

  bool get isRange => max != min;
  bool get isNone => max == 0;

  Rate times(double factor) => Rate(min * factor, max * factor);

  @override
  bool operator ==(Object other) =>
      other is Rate && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => isRange ? 'Rate($min–$max)' : 'Rate($min)';
}

/// Units a farmer can enter the field size in.
enum FieldUnit {
  hectare(1),

  /// The area a pair of oxen ploughs in a day. Counted as ¼ hectare, the
  /// usual extension figure; local timad sizes vary, which the screen says.
  timad(0.25);

  const FieldUnit(this.hectares);

  /// Hectares in one unit.
  final double hectares;
}

enum CalculatorCrop {
  teff,
  wheat,
  maize,
  sorghum,
  fabaBean,
  fieldPea,
  chickpea,
  lentil,
  haricotBean;

  String label(AppLocalizations l10n) => switch (this) {
    teff => l10n.cropTeff,
    wheat => l10n.cropWheat,
    maize => l10n.cropMaize,
    sorghum => l10n.cropSorghum,
    fabaBean => l10n.cropFabaBean,
    fieldPea => l10n.cropFieldPea,
    chickpea => l10n.cropChickpea,
    lentil => l10n.cropLentil,
    haricotBean => l10n.cropHaricotBean,
  };
}

/// Field conditions an official fertilizer rate depends on.
enum FieldCondition {
  teffBlackSoil,
  teffRedSoil,
  teffAfterPulse,
  wheatBlackSoil,
  wheatRedSoil,
  maizeOromiaSouth,
  maizeAmhara,
  maizeDryAreas,
  fabaMostSoils,
  fabaAcidSoil;

  String label(AppLocalizations l10n) => switch (this) {
    teffBlackSoil => l10n.calcTeffBlackSoil,
    teffRedSoil => l10n.calcTeffRedSoil,
    teffAfterPulse => l10n.calcTeffAfterPulse,
    wheatBlackSoil => l10n.calcWheatBlackSoil,
    wheatRedSoil => l10n.calcWheatRedSoil,
    maizeOromiaSouth => l10n.calcMaizeOromiaSouth,
    maizeAmhara => l10n.calcMaizeAmhara,
    maizeDryAreas => l10n.calcMaizeDryAreas,
    fabaMostSoils => l10n.calcFabaMostSoils,
    fabaAcidSoil => l10n.calcFabaAcidSoil,
  };
}

/// Sowing methods and seed sizes an official seed rate depends on.
enum SeedOption {
  teffHandSowing,
  teffRowPlanter,
  smallSeeds,
  mediumSeeds,
  largeSeeds,
  mediumOrLargeSeeds;

  String label(AppLocalizations l10n) => switch (this) {
    teffHandSowing => l10n.calcTeffHandSowing,
    teffRowPlanter => l10n.calcTeffRowPlanter,
    smallSeeds => l10n.calcSmallSeeds,
    mediumSeeds => l10n.calcMediumSeeds,
    largeSeeds => l10n.calcLargeSeeds,
    mediumOrLargeSeeds => l10n.calcMediumOrLargeSeeds,
  };
}

/// The Ministry of Agriculture documents the rates come from
/// (see docs/FERTILIZER_RATES.md for quotes and links).
enum RateSource {
  teffPackage2024,
  maizePackage2023,
  sorghumManual2024,
  pulsesPackage2024,
  cropPackage2018;

  String label(AppLocalizations l10n) => switch (this) {
    teffPackage2024 => l10n.calcSourceTeff,
    maizePackage2023 => l10n.calcSourceMaize,
    sorghumManual2024 => l10n.calcSourceSorghum,
    pulsesPackage2024 => l10n.calcSourcePulses,
    cropPackage2018 => l10n.calcSourceCropPackage,
  };
}

/// When to apply the fertilizer, as written in the source.
enum ApplicationTiming {
  teff,
  wheat,
  maize,
  sorghum,
  pulse,

  /// The source gives the NPS rate for low-fertility soils only.
  pulseLowFertility;

  String text(AppLocalizations l10n) => switch (this) {
    teff => l10n.calcTimingTeff,
    wheat => l10n.calcTimingWheat,
    maize => l10n.calcTimingMaize,
    sorghum => l10n.calcTimingSorghum,
    pulse => l10n.calcTimingPulse,
    pulseLowFertility => l10n.calcTimingPulseLowFertility,
  };
}

/// Urea a pulse crop gets only when the field needs it.
enum ExtraUrea {
  fabaBean,
  haricotBean;

  /// [amount] is the already formatted total for the field.
  String text(AppLocalizations l10n, String amount) => switch (this) {
    fabaBean => l10n.calcExtraUreaFabaBean(amount),
    haricotBean => l10n.calcExtraUreaHaricotBean(amount),
  };
}

/// Fertilizer (and sometimes seed) rates for one field condition.
@immutable
final class ConditionRates {
  const ConditionRates({
    this.condition,
    required this.nps,
    this.urea = Rate.none,
    this.seed,
  });

  /// Null when the crop has a single set of rates.
  final FieldCondition? condition;
  final Rate nps;
  final Rate urea;

  /// Set when the seed rate depends on the condition (wheat: soil type).
  final Rate? seed;
}

@immutable
final class SeedRate {
  const SeedRate(this.option, this.rate);

  final SeedOption option;
  final Rate rate;
}

/// Official seed and fertilizer recommendation for one crop.
@immutable
final class CropGuide {
  const CropGuide({
    required this.crop,
    required this.source,
    required this.timing,
    required this.conditions,
    this.seed,
    this.seedOptions = const [],
    this.extraUrea,
    this.extraUreaRate,
  });

  final CalculatorCrop crop;
  final RateSource source;
  final ApplicationTiming timing;

  /// At least one; the first is preselected.
  final List<ConditionRates> conditions;

  /// The seed rate when it depends neither on the condition nor on an option.
  final Rate? seed;

  /// Seed rates by sowing method or seed size (first is preselected).
  final List<SeedRate> seedOptions;

  /// Optional urea for pulses, with [extraUreaRate] per hectare.
  final ExtraUrea? extraUrea;
  final Rate? extraUreaRate;

  Rate seedRate(ConditionRates rates, SeedRate? option) =>
      rates.seed ?? option?.rate ?? seed ?? Rate.none;
}

/// Amounts for a whole field.
@immutable
final class InputAmounts {
  const InputAmounts({
    required this.hectares,
    required this.seed,
    required this.nps,
    required this.urea,
    this.extraUrea,
  });

  final double hectares;
  final Rate seed;
  final Rate nps;
  final Rate urea;
  final Rate? extraUrea;
}

InputAmounts calculateInputs({
  required CropGuide guide,
  required ConditionRates rates,
  SeedRate? seedOption,
  required double hectares,
}) {
  return InputAmounts(
    hectares: hectares,
    seed: guide.seedRate(rates, seedOption).times(hectares),
    nps: rates.nps.times(hectares),
    urea: rates.urea.times(hectares),
    extraUrea: guide.extraUreaRate?.times(hectares),
  );
}

/// Fertilizer is sold in Ethiopia in 50 kg bags.
const fertilizerBagKg = 50.0;

/// Largest field the calculator accepts, in hectares.
const maxFieldHectares = 1000.0;

/// The Ministry of Agriculture's general recommendations, for areas without a
/// soil-test-based local recommendation. Quotes, page references and links to
/// the documents are in docs/FERTILIZER_RATES.md. Never change a number here
/// without updating that file from an official source.
///
/// Barley is left out on purpose: the newest MoA barley manual (February
/// 2024) changes the 2018 rates and could not be read reliably.
const cropGuides = <CropGuide>[
  // የጤፍ አመራረት ፓኬጅ, MoA, የካቲት 2016 (Feb 2024), §5.4.2 and §6.2.
  CropGuide(
    crop: CalculatorCrop.teff,
    source: RateSource.teffPackage2024,
    timing: ApplicationTiming.teff,
    seedOptions: [
      SeedRate(SeedOption.teffHandSowing, Rate(10, 15)),
      SeedRate(SeedOption.teffRowPlanter, Rate(3, 5)),
    ],
    conditions: [
      ConditionRates(
        condition: FieldCondition.teffBlackSoil,
        nps: Rate(100, 150),
        urea: Rate(100, 150),
      ),
      ConditionRates(
        condition: FieldCondition.teffRedSoil,
        nps: Rate(100),
        urea: Rate(50, 100),
      ),
      ConditionRates(
        condition: FieldCondition.teffAfterPulse,
        nps: Rate(100),
        urea: Rate(50),
      ),
    ],
  ),
  // የሰብል አመራረት ፓኬጅ, MoA, ሰኔ 2010 (June 2018), wheat, table 6. The newest
  // national rates for rain-fed wheat that MoA has published.
  CropGuide(
    crop: CalculatorCrop.wheat,
    source: RateSource.cropPackage2018,
    timing: ApplicationTiming.wheat,
    conditions: [
      ConditionRates(
        condition: FieldCondition.wheatBlackSoil,
        nps: Rate(100),
        urea: Rate(250),
        seed: Rate(100, 120),
      ),
      ConditionRates(
        condition: FieldCondition.wheatRedSoil,
        nps: Rate(100),
        urea: Rate(200),
        seed: Rate(100),
      ),
    ],
  ),
  // በዝናብ ና በመስኖ የበቆሎ ሰብል አመራረት ፓኬጅ, MoA, መስከረም 2016 (Sept 2023),
  // §4.6 and table 2.
  CropGuide(
    crop: CalculatorCrop.maize,
    source: RateSource.maizePackage2023,
    timing: ApplicationTiming.maize,
    seed: Rate(25, 30),
    conditions: [
      ConditionRates(
        condition: FieldCondition.maizeOromiaSouth,
        nps: Rate(150),
        urea: Rate(250),
      ),
      ConditionRates(
        condition: FieldCondition.maizeAmhara,
        nps: Rate(200),
        urea: Rate(300),
      ),
      ConditionRates(
        condition: FieldCondition.maizeDryAreas,
        nps: Rate(100),
        urea: Rate(150),
      ),
    ],
  ),
  // የማሽላ አመራረት ማንዋል, MoA, የካቲት 2016 (Feb 2024), §1.8.1 and §1.10.
  CropGuide(
    crop: CalculatorCrop.sorghum,
    source: RateSource.sorghumManual2024,
    timing: ApplicationTiming.sorghum,
    seed: Rate(10, 12),
    conditions: [ConditionRates(nps: Rate(121), urea: Rate(100))],
  ),
  // የጥራጥሬ ሰብሎች አመራረት ፓኬጅ, MoA, የካቲት 2016 (Feb 2024), §6.5–6.6.
  CropGuide(
    crop: CalculatorCrop.fabaBean,
    source: RateSource.pulsesPackage2024,
    timing: ApplicationTiming.pulse,
    seedOptions: [
      SeedRate(SeedOption.smallSeeds, Rate(175)),
      SeedRate(SeedOption.mediumOrLargeSeeds, Rate(200, 250)),
    ],
    conditions: [
      ConditionRates(condition: FieldCondition.fabaMostSoils, nps: Rate(121)),
      ConditionRates(condition: FieldCondition.fabaAcidSoil, nps: Rate(181)),
    ],
    extraUrea: ExtraUrea.fabaBean,
    extraUreaRate: Rate(25),
  ),
  // Same package, §7.5–7.6.
  CropGuide(
    crop: CalculatorCrop.fieldPea,
    source: RateSource.pulsesPackage2024,
    timing: ApplicationTiming.pulseLowFertility,
    seed: Rate(125, 150),
    conditions: [ConditionRates(nps: Rate(121))],
  ),
  // Same package, §8.6–8.7.
  CropGuide(
    crop: CalculatorCrop.chickpea,
    source: RateSource.pulsesPackage2024,
    timing: ApplicationTiming.pulseLowFertility,
    seed: Rate(120, 150),
    conditions: [ConditionRates(nps: Rate(121))],
  ),
  // Same package, §9.6–9.7.
  CropGuide(
    crop: CalculatorCrop.lentil,
    source: RateSource.pulsesPackage2024,
    timing: ApplicationTiming.pulseLowFertility,
    seedOptions: [
      SeedRate(SeedOption.smallSeeds, Rate(50, 60)),
      SeedRate(SeedOption.mediumSeeds, Rate(60, 80)),
      SeedRate(SeedOption.largeSeeds, Rate(80, 120)),
    ],
    conditions: [ConditionRates(nps: Rate(121))],
  ),
  // Same package, §10.7–10.8 (one seed per hole).
  CropGuide(
    crop: CalculatorCrop.haricotBean,
    source: RateSource.pulsesPackage2024,
    timing: ApplicationTiming.pulse,
    seedOptions: [
      SeedRate(SeedOption.smallSeeds, Rate(80, 90)),
      SeedRate(SeedOption.largeSeeds, Rate(100, 110)),
    ],
    conditions: [ConditionRates(nps: Rate(121))],
    extraUrea: ExtraUrea.haricotBean,
    extraUreaRate: Rate(50),
  ),
];

CropGuide guideFor(CalculatorCrop crop) =>
    cropGuides.firstWhere((guide) => guide.crop == crop);
