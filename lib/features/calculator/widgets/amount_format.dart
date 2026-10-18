import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';
import '../models/input_rates.dart';

/// Formats a total in kg: whole kilograms from 10 kg, one decimal below that,
/// and grams below 1 kg (small teff or pulse plots).
String formatAmount(Rate kg, AppLocalizations l10n, AppFormatters formatters) {
  if (kg.max < 1) {
    String grams(double value) => formatters.number((value * 1000).round());
    return l10n.calculatorGrams(_range(grams(kg.min), grams(kg.max)));
  }
  return l10n.calculatorKg(formatKgNumber(kg, formatters));
}

/// The number part of a kg amount or rate, e.g. "100–150" or "12.5".
String formatKgNumber(Rate kg, AppFormatters formatters) {
  String format(double value) =>
      formatters.number(value, decimals: _decimalsFor(value));
  return _range(format(kg.min), format(kg.max));
}

/// Number of 50 kg bags, e.g. "2–3" or "2.5"; null below one bag.
String? formatBags(Rate kg, AppFormatters formatters) {
  if (kg.max < fertilizerBagKg) return null;
  final bags = kg.times(1 / fertilizerBagKg);
  String format(double value) =>
      formatters.number(value, decimals: _isWhole(value) ? 0 : 1);
  return _range(format(bags.min), format(bags.max));
}

int _decimalsFor(double value) => value >= 10 || _isWhole(value) ? 0 : 1;

/// Whole once rounded to one decimal (9.96 shows as "10", not "10.0").
bool _isWhole(double value) {
  final tenths = (value * 10).round();
  return tenths % 10 == 0;
}

/// "a–b", or just "a" when both ends read the same once rounded.
String _range(String min, String max) => min == max ? min : '$min–$max';
