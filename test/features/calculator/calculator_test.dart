import 'package:abbabiyo/core/l10n/l10n.dart';
import 'package:abbabiyo/core/utils/formatters.dart';
import 'package:abbabiyo/features/calculator/models/input_rates.dart';
import 'package:abbabiyo/features/calculator/screens/fertilizer_calculator_screen.dart';
import 'package:abbabiyo/features/calculator/widgets/amount_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

/// (crop, condition, seed option) → (seed, NPS, urea) in kg/ha, copied from
/// docs/FERTILIZER_RATES.md. A change here must come from an official source.
final _official =
    <(CalculatorCrop, FieldCondition?, SeedOption?), (Rate, Rate, Rate)>{
      (
        CalculatorCrop.teff,
        FieldCondition.teffBlackSoil,
        SeedOption.teffHandSowing,
      ): (
        const Rate(10, 15),
        const Rate(100, 150),
        const Rate(100, 150),
      ),
      (
        CalculatorCrop.teff,
        FieldCondition.teffRedSoil,
        SeedOption.teffRowPlanter,
      ): (
        const Rate(3, 5),
        const Rate(100),
        const Rate(50, 100),
      ),
      (
        CalculatorCrop.teff,
        FieldCondition.teffAfterPulse,
        SeedOption.teffHandSowing,
      ): (
        const Rate(10, 15),
        const Rate(100),
        const Rate(50),
      ),
      (CalculatorCrop.wheat, FieldCondition.wheatBlackSoil, null): (
        const Rate(100, 120),
        const Rate(100),
        const Rate(250),
      ),
      (CalculatorCrop.wheat, FieldCondition.wheatRedSoil, null): (
        const Rate(100),
        const Rate(100),
        const Rate(200),
      ),
      (CalculatorCrop.maize, FieldCondition.maizeOromiaSouth, null): (
        const Rate(25, 30),
        const Rate(150),
        const Rate(250),
      ),
      (CalculatorCrop.maize, FieldCondition.maizeAmhara, null): (
        const Rate(25, 30),
        const Rate(200),
        const Rate(300),
      ),
      (CalculatorCrop.maize, FieldCondition.maizeDryAreas, null): (
        const Rate(25, 30),
        const Rate(100),
        const Rate(150),
      ),
      (CalculatorCrop.sorghum, null, null): (
        const Rate(10, 12),
        const Rate(121),
        const Rate(100),
      ),
      (
        CalculatorCrop.fabaBean,
        FieldCondition.fabaMostSoils,
        SeedOption.smallSeeds,
      ): (
        const Rate(175),
        const Rate(121),
        Rate.none,
      ),
      (
        CalculatorCrop.fabaBean,
        FieldCondition.fabaAcidSoil,
        SeedOption.mediumOrLargeSeeds,
      ): (
        const Rate(200, 250),
        const Rate(181),
        Rate.none,
      ),
      (CalculatorCrop.fieldPea, null, null): (
        const Rate(125, 150),
        const Rate(121),
        Rate.none,
      ),
      (CalculatorCrop.chickpea, null, null): (
        const Rate(120, 150),
        const Rate(121),
        Rate.none,
      ),
      (CalculatorCrop.lentil, null, SeedOption.smallSeeds): (
        const Rate(50, 60),
        const Rate(121),
        Rate.none,
      ),
      (CalculatorCrop.lentil, null, SeedOption.mediumSeeds): (
        const Rate(60, 80),
        const Rate(121),
        Rate.none,
      ),
      (CalculatorCrop.lentil, null, SeedOption.largeSeeds): (
        const Rate(80, 120),
        const Rate(121),
        Rate.none,
      ),
      (CalculatorCrop.haricotBean, null, SeedOption.smallSeeds): (
        const Rate(80, 90),
        const Rate(121),
        Rate.none,
      ),
      (CalculatorCrop.haricotBean, null, SeedOption.largeSeeds): (
        const Rate(100, 110),
        const Rate(121),
        Rate.none,
      ),
    };

AppFormatters _formatters(AppLanguage language) {
  final l10n = lookupAppLocalizations(language.locale);
  return AppFormatters(
    language: language,
    useEthiopianCalendar: false,
    l10n: l10n,
  );
}

void main() {
  group('official rates', () {
    test('match the Ministry of Agriculture documents', () {
      for (final MapEntry(key: (crop, condition, seedOption), value: expected)
          in _official.entries) {
        final guide = guideFor(crop);
        final rates = guide.conditions.firstWhere(
          (r) => r.condition == condition,
        );
        final seed = seedOption == null
            ? null
            : guide.seedOptions.firstWhere((s) => s.option == seedOption);
        final (seedRate, nps, urea) = expected;
        final label = '$crop $condition $seedOption';
        expect(guide.seedRate(rates, seed), seedRate, reason: label);
        expect(rates.nps, nps, reason: label);
        expect(rates.urea, urea, reason: label);
      }
    });

    test('cover every crop and option with a seed rate', () {
      expect(
        cropGuides.map((g) => g.crop).toSet(),
        CalculatorCrop.values.toSet(),
      );
      for (final guide in cropGuides) {
        expect(guide.conditions, isNotEmpty);
        // Unnamed conditions only when there is nothing to choose.
        if (guide.conditions.length > 1) {
          expect(guide.conditions.every((c) => c.condition != null), isTrue);
        }
        final seedChoices = guide.seedOptions.isEmpty
            ? const <SeedRate?>[null]
            : guide.seedOptions;
        for (final rates in guide.conditions) {
          for (final seed in seedChoices) {
            final rate = guide.seedRate(rates, seed);
            expect(rate.min, greaterThan(0), reason: '${guide.crop}');
            expect(rate.min, lessThanOrEqualTo(rate.max));
          }
          expect(rates.nps.min, greaterThan(0));
          expect(rates.urea.min, lessThanOrEqualTo(rates.urea.max));
        }
      }
    });

    test('only pulses go without urea, with the optional urea named', () {
      const pulses = {
        CalculatorCrop.fabaBean,
        CalculatorCrop.fieldPea,
        CalculatorCrop.chickpea,
        CalculatorCrop.lentil,
        CalculatorCrop.haricotBean,
      };
      for (final guide in cropGuides) {
        final noUrea = guide.conditions.every((c) => c.urea.isNone);
        expect(noUrea, pulses.contains(guide.crop), reason: '${guide.crop}');
        expect(guide.extraUrea == null, guide.extraUreaRate == null);
      }
      expect(guideFor(CalculatorCrop.fabaBean).extraUreaRate, const Rate(25));
      expect(
        guideFor(CalculatorCrop.haricotBean).extraUreaRate,
        const Rate(50),
      );
    });
  });

  group('calculateInputs', () {
    test('scales every rate by the field size', () {
      final guide = guideFor(CalculatorCrop.teff);
      final amounts = calculateInputs(
        guide: guide,
        rates: guide.conditions.first,
        seedOption: guide.seedOptions.first,
        hectares: 0.5,
      );
      expect(amounts.seed, const Rate(5, 7.5));
      expect(amounts.nps, const Rate(50, 75));
      expect(amounts.urea, const Rate(50, 75));
      expect(amounts.extraUrea, isNull);
    });

    test('a timad is a quarter hectare', () {
      expect(FieldUnit.timad.hectares * 4, FieldUnit.hectare.hectares);
    });
  });

  group('formatting', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final formatters = _formatters(AppLanguage.english);

    test('uses grams below 1 kg and whole kilograms from 10 kg', () {
      expect(
        formatAmount(const Rate(0.15, 0.25), l10n, formatters),
        '150–250 g',
      );
      expect(formatAmount(const Rate(7.5), l10n, formatters), '7.5 kg');
      expect(formatAmount(const Rate(9.96), l10n, formatters), '10 kg');
      expect(
        formatAmount(const Rate(37.5, 56.25), l10n, formatters),
        '38–56 kg',
      );
      expect(formatAmount(const Rate(1500), l10n, formatters), '1,500 kg');
    });

    test('shows a single value when both ends round the same', () {
      expect(formatAmount(const Rate(30.2, 30.4), l10n, formatters), '30 kg');
    });

    test('counts 50 kg bags from one bag up', () {
      expect(formatBags(const Rate(40), formatters), isNull);
      expect(formatBags(const Rate(100, 150), formatters), '2–3');
      expect(formatBags(const Rate(375), formatters), '7.5');
    });

    test('localizes units', () {
      final am = lookupAppLocalizations(const Locale('am'));
      expect(
        formatAmount(const Rate(100), am, _formatters(AppLanguage.amharic)),
        '100 ኪ.ግ',
      );
    });
  });

  group('FertilizerCalculatorScreen', () {
    Future<void> enterArea(WidgetTester tester, String text) async {
      await tester.enterText(
        find.byKey(const ValueKey('calculator-area')),
        text,
      );
      await tester.pump();
    }

    testWidgets('asks for the field size, then shows the amounts', (
      tester,
    ) async {
      await pumpApp(tester, const FertilizerCalculatorScreen());
      expect(find.text(enL10n.calculatorEnterArea), findsOneWidget);
      expect(
        find.text(enL10n.calculatorSourceLabel(enL10n.calcSourceTeff)),
        findsOneWidget,
      );

      // Teff on black soil, broadcast: 10–15 seed, 100–150 NPS and urea.
      await enterArea(tester, '2');
      expect(find.text(enL10n.calculatorEnterArea), findsNothing);
      expect(find.text('20–30 kg'), findsOneWidget);
      expect(find.text('200–300 kg'), findsNWidgets(2));
      expect(find.text(enL10n.calculatorBags('4–6')), findsNWidgets(2));
      expect(
        find.text(enL10n.calculatorKgPerHectare('100–150')),
        findsNWidgets(2),
      );

      // 2 timad = half a hectare.
      await tester.tap(find.text(enL10n.calculatorTimad));
      await tester.pump();
      expect(find.text(enL10n.calculatorTimadNote), findsOneWidget);
      expect(find.text('5–7.5 kg'), findsOneWidget);
      expect(find.text('50–75 kg'), findsNWidgets(2));
    });

    testWidgets('follows the chosen field condition', (tester) async {
      await pumpApp(tester, const FertilizerCalculatorScreen());
      await tester.tap(find.text(enL10n.cropMaize));
      await tester.pump();
      await enterArea(tester, '1');
      expect(find.text('150 kg'), findsOneWidget);
      expect(find.text('250 kg'), findsOneWidget);

      await tester.ensureVisible(find.text(enL10n.calcMaizeAmhara));
      await tester.tap(find.text(enL10n.calcMaizeAmhara));
      await tester.pump();
      expect(find.text('200 kg'), findsOneWidget);
      expect(find.text('300 kg'), findsOneWidget);
    });

    testWidgets('pulses need no urea, with the optional dose explained', (
      tester,
    ) async {
      await pumpApp(tester, const FertilizerCalculatorScreen());
      await tester.tap(find.text(enL10n.cropFabaBean));
      await tester.pump();
      await enterArea(tester, '2');
      expect(find.text(enL10n.calculatorUreaNotNeeded), findsOneWidget);
      // 175 kg/ha of small seeds, 121 kg/ha NPS, 25 kg/ha optional urea.
      expect(find.text('350 kg'), findsOneWidget);
      expect(find.text('242 kg'), findsOneWidget);
      expect(find.text(enL10n.calcExtraUreaFabaBean('50 kg')), findsOneWidget);
    });

    testWidgets('rejects an empty or too large field', (tester) async {
      await pumpApp(tester, const FertilizerCalculatorScreen());
      await enterArea(tester, '0');
      expect(find.text(enL10n.calculatorAreaInvalid), findsOneWidget);
      await enterArea(tester, '5000');
      expect(find.text(enL10n.calculatorAreaTooLarge('1,000')), findsOneWidget);
      expect(find.text(enL10n.calculatorEnterArea), findsOneWidget);
    });

    testWidgets('renders in Afaan Oromoo and Amharic', (tester) async {
      for (final language in [AppLanguage.oromo, AppLanguage.amharic]) {
        await pumpApp(
          tester,
          const FertilizerCalculatorScreen(),
          language: language,
        );
        final l10n = lookupAppLocalizations(language.locale);
        expect(find.text(l10n.calculatorTitle), findsOneWidget);
        await enterArea(tester, '1');
        expect(tester.takeException(), isNull);
      }
    });
  });
}
