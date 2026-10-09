import 'package:flutter/foundation.dart';

/// A date in the Ethiopian (Ge'ez) calendar: 12 months of 30 days plus
/// Pagumē (month 13) with 5 or 6 days.
@immutable
final class EthiopianDate {
  const EthiopianDate(this.year, this.month, this.day);

  /// Converts a Gregorian date using Julian Day Numbers.
  factory EthiopianDate.fromGregorian(DateTime date) {
    final jdn = _gregorianToJdn(date.year, date.month, date.day);
    final offset = jdn - _epochOffset;
    final quadrennium = offset ~/ 1461;
    final r = offset % 1461;
    final n = (r % 365) + 365 * (r ~/ 1460);
    final year = 4 * quadrennium + r ~/ 365 - r ~/ 1460;
    return EthiopianDate(year, n ~/ 30 + 1, n % 30 + 1);
  }

  /// JDN offset of the Amete Mihret era used by the conversion formula.
  static const _epochOffset = 1723856;

  final int year;

  /// 1..13 (13 = Pagumē).
  final int month;
  final int day;

  static int _gregorianToJdn(int year, int month, int day) {
    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;
    return day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  @override
  bool operator ==(Object other) =>
      other is EthiopianDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => 'EthiopianDate($year-$month-$day)';
}

/// Ethiopian agricultural seasons. The boundaries match the backend's
/// recommendation service (Gregorian months).
enum EthiopianSeason {
  bega,
  belg,
  kiremt,
  meher;

  static EthiopianSeason fromDate(DateTime date) => switch (date.month) {
    12 || 1 || 2 => bega,
    3 || 4 || 5 => belg,
    6 || 7 || 8 || 9 => kiremt,
    _ => meher,
  };

  /// Parses the backend's English season text, e.g. "Kiremt (main rainy
  /// season)".
  static EthiopianSeason? tryParse(String? text) {
    final value = (text ?? '').toLowerCase();
    for (final season in values) {
      if (value.contains(season.name)) return season;
    }
    return null;
  }
}
