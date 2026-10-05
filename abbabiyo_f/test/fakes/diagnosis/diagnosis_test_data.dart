import 'package:abbabiyo_f/features/diagnosis/models/diagnosis.dart';

/// Realistic advice for tests, in the three app languages.
abstract final class DiagnosisTestData {
  static Prescription prescriptionFor(String label, String languageCode) {
    final healthy = label.toLowerCase().contains('healthy');
    return switch ((healthy, languageCode)) {
      (true, 'am') => _healthyAm,
      (true, 'om') => _healthyOm,
      (true, _) => _healthyEn,
      (false, 'am') => _rustAm,
      (false, 'om') => _rustOm,
      (false, _) => _rustEn,
    };
  }

  static const _rustEn = Prescription(
    disease: 'Common rust (Puccinia sorghi)',
    description:
        'Common rust is a fungal disease of maize. It causes small, '
        'cinnamon-brown pustules on both sides of the leaves. It spreads by '
        'wind and is favoured by cool (16–23 °C), humid weather. Severe '
        'infection before tasseling can reduce yield.',
    medications: [
      'Mancozeb 80% WP: 2.5 kg per hectare in 300–400 L of water, every 7–10 days',
      'Propiconazole 250 EC (Tilt): 0.5 L per hectare at the first signs of pustules',
      'Tebuconazole 250 EW: 0.5–0.75 L per hectare; do not exceed 2 applications per season',
    ],
    farmerRecommendations: [
      'Plant rust-tolerant maize varieties recommended for your area.',
      'Remove and destroy heavily infected leaves and crop residues after harvest.',
      'Avoid very dense planting so leaves dry quickly after rain.',
      'Rotate maize with legumes such as haricot bean or faba bean.',
      'Scout your field every week during the rainy season.',
    ],
  );

  static const _rustAm = Prescription(
    disease: 'የበቆሎ ዋግ (Puccinia sorghi)',
    description:
        'የበቆሎ ዋግ በፈንገስ የሚመጣ በሽታ ነው። በቅጠሎቹ በሁለቱም በኩል ትናንሽ ቡናማ '
        'ቁስሎችን ያስከትላል። በንፋስ ይዛመታል፤ ቀዝቃዛና እርጥበታማ የአየር ሁኔታ ያባብሰዋል።',
    medications: [
      'ማንኮዜብ 80% WP: በሄክታር 2.5 ኪ.ግ በ300–400 ሊትር ውሃ፣ በየ7–10 ቀኑ',
      'ፕሮፒኮናዞል 250 EC (ቲልት): በሄክታር 0.5 ሊትር፣ የመጀመሪያ ምልክቶች ሲታዩ',
    ],
    farmerRecommendations: [
      'ዋግን የሚቋቋሙ የበቆሎ ዝርያዎችን ይዝሩ።',
      'በጣም የተጠቁ ቅጠሎችንና ከምርት በኋላ የቀሩ ቅሪቶችን ያስወግዱ።',
      'በቆሎን ከጥራጥሬ ሰብሎች ጋር በፈረቃ ይዝሩ።',
    ],
  );

  static const _rustOm = Prescription(
    disease: 'Daamee boqqolloo (Puccinia sorghi)',
    description:
        'Daameen boqqolloo dhukkuba fangasiidhaan dhufu dha. Baala irratti '
        'tuqaalee xixiqqoo magaala qilleensaan babal\'atu fida. Haalli '
        'qilleensaa qabbanaa\'aa fi jiidhaa ni hammeessa.',
    medications: [
      'Maankozeeb 80% WP: hektaara tokkotti kg 2.5 bishaan liitira 300–400 keessatti, guyyaa 7–10 tokko',
      'Proopikonaazool 250 EC (Tilt): hektaara tokkotti liitira 0.5, mallattoo jalqabaa irratti',
    ],
    farmerRecommendations: [
      'Sanyii boqqolloo daamee dandamatu facaasi.',
      'Baala baay\'ee miidhame fi hambaa midhaanii erga galfatanii booda balleessi.',
      'Boqqolloo midhaan akka baaqelaa waliin jijjiiraa facaasi.',
    ],
  );

  static const _healthyEn = Prescription(
    disease: 'Healthy maize',
    description:
        'No disease symptoms were detected on this leaf. The plant looks '
        'healthy.',
    farmerRecommendations: [
      'Keep scouting the field weekly, especially after rain.',
      'Apply fertilizer at the recommended rate and time.',
      'Control weeds early to reduce competition and pest hiding places.',
    ],
  );

  static const _healthyAm = Prescription(
    disease: 'ጤናማ በቆሎ',
    description: 'በዚህ ቅጠል ላይ የበሽታ ምልክት አልተገኘም። ተክሉ ጤናማ ይመስላል።',
    farmerRecommendations: [
      'በተለይ ከዝናብ በኋላ ማሳዎን በየሳምንቱ ይጎብኙ።',
      'ማዳበሪያ በሚመከረው መጠንና ጊዜ ይጨምሩ።',
    ],
  );

  static const _healthyOm = Prescription(
    disease: 'Boqqolloo fayyaa',
    description:
        'Baala kana irratti mallattoon dhukkubaa hin argamne. Biqiltuun fayyaa '
        'fakkaata.',
    farmerRecommendations: [
      'Keessumaa erga roobee booda torbanitti al tokko maasii kee daawwadhu.',
      'Xaa\'oo hamma fi yeroo gorfameen itti naqi.',
    ],
  );
}
