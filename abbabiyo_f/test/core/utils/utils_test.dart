import 'package:abbabiyo_f/core/l10n/l10n.dart';
import 'package:abbabiyo_f/core/utils/ethiopian_calendar.dart';
import 'package:abbabiyo_f/core/utils/formatters.dart';
import 'package:abbabiyo_f/core/utils/validators.dart';
import 'package:abbabiyo_f/core/widgets/simple_markdown.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('EthiopianDate', () {
    test('converts known dates', () {
      // Ethiopian New Year 2019 E.C.
      expect(
        EthiopianDate.fromGregorian(DateTime(2026, 9, 11)),
        const EthiopianDate(2019, 1, 1),
      );
      expect(
        EthiopianDate.fromGregorian(DateTime(2026, 10, 4)),
        const EthiopianDate(2019, 1, 24),
      );
      // Last day of 2018 E.C. (Pagume 5).
      expect(
        EthiopianDate.fromGregorian(DateTime(2026, 9, 10)),
        const EthiopianDate(2018, 13, 5),
      );
      // Leap year: Pagume 6, 2015 E.C. was 11 Sep 2023.
      expect(
        EthiopianDate.fromGregorian(DateTime(2023, 9, 11)),
        const EthiopianDate(2015, 13, 6),
      );
      expect(
        EthiopianDate.fromGregorian(DateTime(2024, 1, 7)),
        const EthiopianDate(2016, 4, 28),
      );
    });

    test('seasons follow the backend month boundaries', () {
      expect(
        EthiopianSeason.fromDate(DateTime(2026, 1, 5)),
        EthiopianSeason.bega,
      );
      expect(
        EthiopianSeason.fromDate(DateTime(2026, 4, 5)),
        EthiopianSeason.belg,
      );
      expect(
        EthiopianSeason.fromDate(DateTime(2026, 7, 5)),
        EthiopianSeason.kiremt,
      );
      expect(
        EthiopianSeason.fromDate(DateTime(2026, 10, 5)),
        EthiopianSeason.meher,
      );
      expect(
        EthiopianSeason.tryParse('Kiremt (main rainy season)'),
        EthiopianSeason.kiremt,
      );
    });
  });

  group('Validators', () {
    test('normalizes Ethiopian phone numbers to the local form', () {
      expect(Validators.normalizePhone('+251 912 345 678'), '0912345678');
      expect(Validators.normalizePhone('251712345678'), '0712345678');
      expect(Validators.normalizePhone('912345678'), '0912345678');
      expect(Validators.normalizePhone('0912-345-678'), '0912345678');
    });

    test('accepts 09/07 mobile numbers only', () {
      expect(Validators.isValidPhone('0912345678'), isTrue);
      expect(Validators.isValidPhone('+251712345678'), isTrue);
      expect(Validators.isValidPhone('0112345678'), isFalse);
      expect(Validators.isValidPhone('09123'), isFalse);
    });
  });

  group('AppFormatters', () {
    AppFormatters formatters(AppLanguage language, {bool ethiopian = false}) =>
        AppFormatters(
          language: language,
          useEthiopianCalendar: ethiopian,
          l10n: lookupAppLocalizations(language.locale),
        );

    test('formats Ethiopian calendar dates per language', () {
      final date = DateTime(2026, 10, 4);
      expect(
        formatters(AppLanguage.english, ethiopian: true).date(date),
        'Meskerem 24, 2019',
      );
      expect(
        formatters(AppLanguage.oromo, ethiopian: true).shortDate(date),
        'Fulbaana 24',
      );
      expect(
        formatters(AppLanguage.amharic, ethiopian: true).shortDate(date),
        'መስከረም 24',
      );
    });

    test('never asks intl for Oromo locale data', () {
      final om = formatters(AppLanguage.oromo);
      final date = DateTime(2026, 10, 4, 14, 5);
      expect(om.date(date), 'Onkololeessa 4, 2026');
      expect(om.weekday(date), 'Dilbata');
      expect(om.time(date), '14:05');
      expect(om.number(1234.5, decimals: 1), '1,234.5');
    });

    test('relative times', () {
      final en = formatters(AppLanguage.english);
      final now = DateTime(2026, 10, 4, 12);
      expect(
        en.relative(now.subtract(const Duration(seconds: 20)), now: now),
        'Just now',
      );
      expect(
        en.relative(now.subtract(const Duration(minutes: 5)), now: now),
        '5 minutes ago',
      );
      expect(
        en.relative(now.subtract(const Duration(hours: 2)), now: now),
        '2 hours ago',
      );
      expect(en.relative(DateTime(2026, 10, 3, 20), now: now), 'Yesterday');
      expect(en.relative(DateTime(2026, 10, 1), now: now), '3 days ago');
    });
  });

  group('SimpleMarkdown', () {
    test('parses headings, bullets and numbered items', () {
      final blocks = parseMarkdownBlocks(
        '## Tips\n\n* **Water** early\n1. Plant teff\n2) Weed often\nDone.',
      );
      expect(blocks.map((b) => b.kind), [
        MarkdownBlockKind.heading,
        MarkdownBlockKind.bullet,
        MarkdownBlockKind.numbered,
        MarkdownBlockKind.numbered,
        MarkdownBlockKind.paragraph,
      ]);
      expect(blocks[2].marker, '1.');
      expect(stripMarkdown('**Water** early'), 'Water early');
    });
  });

  test('l10n has every supported locale', () {
    for (final language in AppLanguage.values) {
      expect(lookupAppLocalizations(Locale(language.code)).navHome, isNotEmpty);
    }
  });
}
