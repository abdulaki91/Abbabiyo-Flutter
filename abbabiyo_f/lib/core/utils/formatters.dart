import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../settings/app_settings.dart';
import 'ethiopian_calendar.dart';

/// Locale-aware date/number formatting.
///
/// `intl` has no data for Afaan Oromo, so `om` uses built-in Oromo month and
/// weekday names and English number formatting. Dates follow the user's
/// calendar preference (Ethiopian by default for `om`/`am`).
final class AppFormatters {
  AppFormatters({
    required this.language,
    required this.useEthiopianCalendar,
    required this._l10n,
  });

  final AppLanguage language;
  final bool useEthiopianCalendar;
  final AppLocalizations _l10n;

  /// Locale for `intl` (falls back to English for Oromo).
  String get _intlLocale =>
      language == AppLanguage.oromo ? 'en' : language.code;

  /// e.g. "Meskerem 24, 2019" / "Oct 4, 2026".
  String date(DateTime value) {
    if (useEthiopianCalendar) {
      final e = EthiopianDate.fromGregorian(value);
      return '${_ethiopianMonth(e.month)} ${e.day}, ${e.year}';
    }
    if (language == AppLanguage.oromo) {
      return '${_omGregorianMonths[value.month - 1]} ${value.day}, ${value.year}';
    }
    return DateFormat.yMMMd(_intlLocale).format(value);
  }

  /// e.g. "Meskerem 24" / "Oct 4".
  String shortDate(DateTime value) {
    if (useEthiopianCalendar) {
      final e = EthiopianDate.fromGregorian(value);
      return '${_ethiopianMonth(e.month)} ${e.day}';
    }
    if (language == AppLanguage.oromo) {
      return '${_omGregorianMonths[value.month - 1]} ${value.day}';
    }
    return DateFormat.MMMd(_intlLocale).format(value);
  }

  /// Full weekday name, e.g. "Monday" / "Wiixata".
  String weekday(DateTime value) {
    if (language == AppLanguage.oromo) {
      return _omWeekdays[value.weekday % 7];
    }
    return DateFormat.EEEE(_intlLocale).format(value);
  }

  /// Short weekday name, e.g. "Mon" / "Wix".
  String weekdayShort(DateTime value) {
    if (language == AppLanguage.oromo) {
      return _omWeekdays[value.weekday % 7].substring(0, 3);
    }
    return DateFormat.E(_intlLocale).format(value);
  }

  /// 24-hour time, e.g. "14:05".
  String time(DateTime value) =>
      '${_twoDigits(value.hour)}:${_twoDigits(value.minute)}';

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');

  /// "Just now", "5 minutes ago", "Yesterday", or a short date.
  String relative(DateTime value, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(value);
    if (diff.isNegative || diff.inMinutes < 1) return _l10n.timeJustNow;
    if (diff.inHours < 1) return _l10n.timeMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1 && value.day == reference.day) {
      return _l10n.timeHoursAgo(diff.inHours);
    }
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(value.year, value.month, value.day);
    final days = today.difference(day).inDays;
    if (days <= 1) return _l10n.timeYesterday;
    if (days < 7) return _l10n.timeDaysAgo(days);
    return shortDate(value);
  }

  /// Number with a fixed number of decimals, grouping digits.
  String number(num value, {int decimals = 0}) {
    final format = NumberFormat.decimalPatternDigits(
      locale: _intlLocale,
      decimalDigits: decimals,
    );
    return format.format(value);
  }

  /// Rounded temperature with a degree sign, e.g. "26°".
  String temperature(num celsius) => '${celsius.round()}°';

  String percent(num value) => '${value.round()}%';

  String _ethiopianMonth(int month) {
    final names = switch (language) {
      AppLanguage.amharic => _amEthiopianMonths,
      AppLanguage.oromo => _omEthiopianMonths,
      AppLanguage.english => _enEthiopianMonths,
    };
    return names[(month - 1).clamp(0, 12)];
  }

  static const _enEthiopianMonths = [
    'Meskerem', 'Tikimt', 'Hidar', 'Tahsas', 'Tir', 'Yekatit', 'Megabit', //
    'Miyazya', 'Ginbot', 'Sene', 'Hamle', 'Nehase', 'Pagume',
  ];
  static const _amEthiopianMonths = [
    'መስከረም', 'ጥቅምት', 'ኅዳር', 'ታኅሣሥ', 'ጥር', 'የካቲት', 'መጋቢት', //
    'ሚያዝያ', 'ግንቦት', 'ሰኔ', 'ሐምሌ', 'ነሐሴ', 'ጳጉሜን',
  ];
  static const _omEthiopianMonths = [
    'Fulbaana', 'Onkololeessa', 'Sadaasa', 'Muddee', 'Amajjii', //
    'Guraandhala', 'Bitootessa', 'Eebila', 'Caamsaa', 'Waxabajjii', //
    'Adoolessa', 'Hagayya', 'Qaammee',
  ];
  static const _omGregorianMonths = [
    'Amajjii', 'Guraandhala', 'Bitootessa', 'Eebila', 'Caamsaa', //
    'Waxabajjii', 'Adoolessa', 'Hagayya', 'Fulbaana', 'Onkololeessa', //
    'Sadaasa', 'Muddee',
  ];

  /// Index 0 = Sunday (DateTime.weekday % 7).
  static const _omWeekdays = [
    'Dilbata', 'Wiixata', 'Qibxata', 'Roobii', 'Kamiisa', 'Jimaata', //
    'Sanbata',
  ];
}

final formattersProvider = Provider<AppFormatters>((ref) {
  final settings = ref.watch(appSettingsProvider);
  return AppFormatters(
    language: settings.language,
    useEthiopianCalendar: settings.usesEthiopianCalendar,
    l10n: lookupAppLocalizations(settings.language.locale),
  );
});
