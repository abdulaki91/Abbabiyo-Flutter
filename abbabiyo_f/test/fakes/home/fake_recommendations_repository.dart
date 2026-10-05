import 'package:abbabiyo_f/core/utils/ethiopian_calendar.dart';

import 'package:abbabiyo_f/features/home/models/farm_recommendations.dart';
import 'package:abbabiyo_f/features/home/data/recommendations_repository.dart';

/// Realistic advice for tests (current season, three languages).
final class FakeRecommendationsRepository implements RecommendationsRepository {
  const FakeRecommendationsRepository();

  @override
  Future<FarmRecommendations> fetch({
    required int farmerId,
    required int farmId,
    required String languageCode,
  }) async {
    final season = EthiopianSeason.fromDate(DateTime.now());
    final text = switch (languageCode) {
      'am' => _amharic,
      'om' => _oromo,
      _ => _english,
    };
    return FarmRecommendations(
      season: season,
      seasonText: season.name,
      tips: FarmRecommendations.parseTips(text),
    );
  }

  static const _english = '''
Here are 5 recommendations for your farm:
1. **Heavy rain is expected in two days**: clear drainage channels so water does not stand in your maize field.
2. Delay fungicide spraying until after the rain so the product is not washed off.
3. Scout maize leaves for rust pustules; humid weather favours fungal diseases.
4. Weed your teff now while the soil is moist; weeds compete strongly in the first weeks.
5. Prepare dry storage and hermetic bags ahead of the harvest season.''';

  static const _amharic = '''
1. **ከሁለት ቀን በኋላ ከባድ ዝናብ ይጠበቃል**፦ ውሃ በበቆሎ ማሳዎ ላይ እንዳይቆም የውሃ መውረጃዎችን ያጽዱ።
2. መድሃኒቱ በዝናብ እንዳይታጠብ የፈንገስ መድሃኒት መርጨትን ከዝናቡ በኋላ ያድርጉ።
3. እርጥበታማው የአየር ሁኔታ የፈንገስ በሽታዎችን ስለሚያባብስ የበቆሎ ቅጠሎችን ለዋግ ይመርምሩ።
4. አፈሩ እርጥብ እያለ የጤፍ ማሳዎን አሁን ያረሙ።
5. ከመከር ወቅት በፊት ደረቅ ማከማቻና አየር የማያስገቡ ከረጢቶችን ያዘጋጁ።''';

  static const _oromo = '''
1. **Guyyaa lama booda roobni cimaan ni eegama**: akka bishaan maasii boqqolloo kee keessa hin dhaabbanneef boollawwan bishaan baasan qulqulleessi.
2. Qorichi rooban akka hin dhiqamneef biifuu qoricha fangasii hanga roobni darbutti turi.
3. Haalli qilleensaa jiidhaan dhukkuba fangasii waan hammeessuuf baala boqqolloo daamee irraa qoradhu.
4. Utuu biyyoon jiidhaa jiruu amma maasii xaafii kee aramaa irraa qulqulleessi.
5. Waqtii galanii dura kuusaa goggogaa fi qorsaa qilleensa hin seensifne qopheessi.''';
}
