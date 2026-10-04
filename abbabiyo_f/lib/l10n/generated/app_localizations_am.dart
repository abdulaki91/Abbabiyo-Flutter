// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTagline => 'የእርስዎ የ AI የግብርና ረዳት';

  @override
  String get navHome => 'መነሻ';

  @override
  String get navDiagnose => 'ምርመራ';

  @override
  String get navChat => 'AI ውይይት';

  @override
  String get navCommunity => 'ማህበረሰብ';

  @override
  String get navProfile => 'መገለጫ';

  @override
  String get commonRetry => 'እንደገና ሞክር';

  @override
  String get commonCancel => 'ይቅር';

  @override
  String get commonSave => 'አስቀምጥ';

  @override
  String get commonDelete => 'ሰርዝ';

  @override
  String get commonEdit => 'አርትዕ';

  @override
  String get commonConfirm => 'አረጋግጥ';

  @override
  String get commonContinue => 'ቀጥል';

  @override
  String get commonDone => 'ተጠናቋል';

  @override
  String get commonOk => 'እሺ';

  @override
  String get commonClose => 'ዝጋ';

  @override
  String get commonBack => 'ተመለስ';

  @override
  String get commonNext => 'ቀጣይ';

  @override
  String get commonSkip => 'ዝለል';

  @override
  String get commonSeeAll => 'ሁሉንም እይ';

  @override
  String get commonLoading => 'በመጫን ላይ…';

  @override
  String get commonSearch => 'ፈልግ';

  @override
  String get commonNoResults => 'ምንም ውጤት አልተገኘም';

  @override
  String get commonCamera => 'ካሜራ';

  @override
  String get commonGallery => 'የፎቶ ማዕከል';

  @override
  String get commonChoosePhoto => 'ፎቶ ይምረጡ';

  @override
  String get commonTakePhoto => 'ፎቶ አንሳ';

  @override
  String get commonRemove => 'አስወግድ';

  @override
  String get commonYes => 'አዎ';

  @override
  String get commonNo => 'አይ';

  @override
  String get commonOptional => 'አማራጭ';

  @override
  String get commonCopied => 'ተቀድቷል';

  @override
  String get commonComingSoon => 'በቅርቡ ይመጣል';

  @override
  String get commonShowMore => 'ተጨማሪ አሳይ';

  @override
  String get commonShowLess => 'ያነሰ አሳይ';

  @override
  String commonUpdatedAt(String time) {
    return '$time ተዘምኗል';
  }

  @override
  String get commonDemoMode => 'የሙከራ ሁኔታ፦ የናሙና መረጃ እየታየ ነው';

  @override
  String get errorTitle => 'የሆነ ችግር ተፈጥሯል';

  @override
  String get errorNetwork => 'የኢንተርኔት ግንኙነት የለም። ግንኙነትዎን ያረጋግጡና እንደገና ይሞክሩ።';

  @override
  String get errorTimeout => 'ጥያቄው በጣም ረጅም ጊዜ ወስዷል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get errorUnauthorized => 'የመግቢያ ጊዜዎ አብቅቷል። እባክዎ እንደገና ይግቡ።';

  @override
  String get errorForbidden => 'ይህን ለማድረግ ፈቃድ የለዎትም።';

  @override
  String get errorNotFound => 'የፈለጉት ነገር አልተገኘም።';

  @override
  String get errorValidation => 'እባክዎ ያስገቡትን መረጃ ያረጋግጡ።';

  @override
  String get errorInvalidCredentials => 'የስልክ ቁጥር ወይም የይለፍ ቃል ትክክል አይደለም።';

  @override
  String get errorPhoneAlreadyRegistered =>
      'ይህ ስልክ ቁጥር ቀድሞ ተመዝግቧል። ለመግባት ይሞክሩ።';

  @override
  String get errorCurrentPasswordIncorrect => 'የአሁኑ የይለፍ ቃልዎ ትክክል አይደለም።';

  @override
  String get errorPasswordChangeUnavailable =>
      'የይለፍ ቃል መቀየር ለጊዜው አይገኝም። እባክዎ ቆየት ብለው ይሞክሩ።';

  @override
  String get errorAiQuotaExceeded =>
      'የዕለታዊ AI አጠቃቀም ገደብ ደርሷል። እባክዎ ነገ እንደገና ይሞክሩ።';

  @override
  String get errorAiRateLimited => 'በጣም ብዙ ጥያቄዎች። እባክዎ ትንሽ ይጠብቁና እንደገና ይሞክሩ።';

  @override
  String get errorAiUnavailable =>
      'የAI አገልግሎት ለጊዜው አይገኝም። እባክዎ ቆየት ብለው እንደገና ይሞክሩ።';

  @override
  String get errorAiFailed => 'AI ጥያቄዎን ማጠናቀቅ አልቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get errorInvalidImage =>
      'ይህ የምስል አይነት አይደገፍም። እባክዎ JPG ወይም PNG ፎቶ ይጠቀሙ።';

  @override
  String get errorImageTooLarge => 'ምስሉ በጣም ትልቅ ነው። እባክዎ ከ10 ሜባ በታች የሆነ ይምረጡ።';

  @override
  String get errorFarmCoordinatesMissing =>
      'ይህ እርሻ ገና ቦታ የለውም። እርሻውን አርትዕ አድርገው ቦታውን ያክሉ።';

  @override
  String get errorFeatureUnavailable => 'ይህ አገልግሎት ገና አልቀረበም።';

  @override
  String get errorLocationPermissionDenied =>
      'የቦታ ፈቃድ ያስፈልጋል። እባክዎ በመሣሪያዎ ቅንብሮች ውስጥ ይፍቀዱ።';

  @override
  String get errorLocationServiceDisabled =>
      'የቦታ አገልግሎት ጠፍቷል። እባክዎ ያብሩትና እንደገና ይሞክሩ።';

  @override
  String get errorServer => 'አገልጋያችን አሁን ችግር አጋጥሞታል። እባክዎ ቆየት ብለው ይሞክሩ።';

  @override
  String get errorUnknown => 'የሆነ ችግር ተፈጥሯል። እባክዎ እንደገና ይሞክሩ።';

  @override
  String get validationRequired => 'ይህ መስክ ያስፈልጋል';

  @override
  String get validationPhoneInvalid =>
      'ትክክለኛ የኢትዮጵያ ስልክ ቁጥር ያስገቡ (ለምሳሌ 0912345678)';

  @override
  String get validationPasswordTooShort => 'የይለፍ ቃል ቢያንስ 6 ቁምፊዎች መሆን አለበት';

  @override
  String get validationPasswordsDontMatch => 'የይለፍ ቃሎቹ አይመሳሰሉም';

  @override
  String get validationNameTooShort => 'እባክዎ ሙሉ ስምዎን ያስገቡ';

  @override
  String validationTooLong(int max) {
    return 'ከ$max ቁምፊዎች መብለጥ የለበትም';
  }

  @override
  String get validationInvalidNumber => 'ትክክለኛ ቁጥር ያስገቡ';

  @override
  String validationOutOfRange(String min, String max) {
    return 'በ$min እና በ$max መካከል መሆን አለበት';
  }

  @override
  String get timeJustNow => 'አሁን';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ከ$count ደቂቃዎች በፊት',
      one: 'ከ1 ደቂቃ በፊት',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ከ$count ሰዓታት በፊት',
      one: 'ከ1 ሰዓት በፊት',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'ትናንት';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ከ$count ቀናት በፊት',
      one: 'ከ1 ቀን በፊት',
    );
    return '$_temp0';
  }

  @override
  String get timeToday => 'ዛሬ';

  @override
  String get timeTomorrow => 'ነገ';

  @override
  String get seasonBega => 'በጋ (ደረቅ ወቅት)';

  @override
  String get seasonBelg => 'በልግ (አጭር የዝናብ ወቅት)';

  @override
  String get seasonKiremt => 'ክረምት (ዋና የዝናብ ወቅት)';

  @override
  String get seasonMeher => 'መኸር (የመከር ወቅት)';

  @override
  String get seasonCurrent => 'የአሁኑ ወቅት';
}
