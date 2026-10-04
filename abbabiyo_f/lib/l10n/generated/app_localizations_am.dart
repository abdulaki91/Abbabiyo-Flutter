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

  @override
  String get farmsTitle => 'የእርሻ ቦታዎቼ';

  @override
  String get farmsAdd => 'እርሻ ጨምር';

  @override
  String get farmsAddTitle => 'የእርሻ ቦታ ጨምር';

  @override
  String get farmsEditTitle => 'የእርሻ ቦታ አርትዕ';

  @override
  String get farmsEmptyTitle => 'እስካሁን የእርሻ ቦታ የለም';

  @override
  String get farmsEmptyMessage =>
      'ለእርሻዎ የአካባቢ የአየር ሁኔታና የግብርና ምክር ለማግኘት የእርሻዎን ቦታ ያክሉ።';

  @override
  String get farmsActiveHint => 'ንቁ እርሻዎ ለአየር ሁኔታና ለAI ምክሮች ጥቅም ላይ ይውላል።';

  @override
  String get farmsActiveBadge => 'ንቁ እርሻ';

  @override
  String get farmsSetActive => 'ንቁ አድርግ';

  @override
  String farmsActiveChanged(String name) {
    return '$name አሁን ንቁ እርሻዎ ነው';
  }

  @override
  String get farmsDeleteTitle => 'ይህን እርሻ ይሰርዙ?';

  @override
  String farmsDeleteMessage(String name) {
    return '$name ከእርሻዎችዎ ይወገዳል።';
  }

  @override
  String get farmsDeleted => 'እርሻው ተሰርዟል';

  @override
  String get farmsSaved => 'እርሻው ተቀምጧል';

  @override
  String get farmsNameLabel => 'የእርሻ ስም';

  @override
  String get farmsNameHint => 'ለምሳሌ፦ ከወንዙ አጠገብ ያለው የበቆሎ ማሳ';

  @override
  String get farmsLocationSection => 'የእርሻው ቦታ';

  @override
  String get farmsLocationSectionHint =>
      'ለትክክለኛነት በእርሻዎ ላይ ቆመው የአሁኑን ቦታዎን ይጠቀሙ።';

  @override
  String get farmsUseCurrentLocation => 'የአሁኑን ቦታዬን ተጠቀም';

  @override
  String get farmsLocationFound => 'ቦታው ተገኝቷል';

  @override
  String get farmsManualEntry => 'ወይም መጋጠሚያዎቹን በእጅ ያስገቡ';

  @override
  String get farmsLatitude => 'ኬክሮስ';

  @override
  String get farmsLongitude => 'ኬንትሮስ';

  @override
  String get farmsCoordinatesHelper =>
      'በኢትዮጵያ ኬክሮስ ከ3 እስከ 15፣ ኬንትሮስ ደግሞ ከ33 እስከ 48 አካባቢ ነው።';

  @override
  String get farmsSave => 'እርሻውን አስቀምጥ';

  @override
  String get farmsNotFound => 'ይህ እርሻ ከእንግዲህ የለም።';

  @override
  String farmsAddedOn(String date) {
    return 'የተጨመረው $date';
  }

  @override
  String farmsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count እርሻዎች',
      one: '1 እርሻ',
      zero: 'ምንም እርሻ የለም',
    );
    return '$_temp0';
  }

  @override
  String get farmsOpenOnMapTooltip => 'የእርሻ አማራጮች';

  @override
  String get weatherTitle => 'የአየር ሁኔታ';

  @override
  String get weatherClear => 'ጥርት ያለ ሰማይ';

  @override
  String get weatherMainlyClear => 'በአብዛኛው ጥርት ያለ';

  @override
  String get weatherPartlyCloudy => 'ከፊል ደመናማ';

  @override
  String get weatherOvercast => 'ደመናማ';

  @override
  String get weatherFog => 'ጭጋግ';

  @override
  String get weatherDrizzle => 'ካፊያ';

  @override
  String get weatherFreezingDrizzle => 'ቀዝቃዛ ካፊያ';

  @override
  String get weatherRain => 'ዝናብ';

  @override
  String get weatherFreezingRain => 'ቀዝቃዛ ዝናብ';

  @override
  String get weatherSnow => 'በረዶ';

  @override
  String get weatherRainShowers => 'ጊዜያዊ ዝናብ';

  @override
  String get weatherSnowShowers => 'ጊዜያዊ በረዶ';

  @override
  String get weatherThunderstorm => 'ነጎድጓዳማ ዝናብ';

  @override
  String get weatherThunderstormHail => 'ነጎድጓድና በረዶ';

  @override
  String get weatherUnknown => 'ያልታወቀ';

  @override
  String weatherFeelsLike(String temperature) {
    return 'የሚሰማው $temperature';
  }

  @override
  String weatherHighLow(String high, String low) {
    return 'ከፍተኛ $high · ዝቅተኛ $low';
  }

  @override
  String get weatherHumidity => 'እርጥበት';

  @override
  String get weatherWind => 'ንፋስ';

  @override
  String get weatherRainfall => 'የዝናብ መጠን';

  @override
  String get weatherRainChance => 'የዝናብ ዕድል';

  @override
  String get weatherNow => 'አሁን';

  @override
  String get weatherNext24Hours => 'የሚቀጥሉት 24 ሰዓታት';

  @override
  String weatherDailyForecast(int days) {
    return 'የ$days ቀናት ትንበያ';
  }

  @override
  String weatherWindSpeed(String speed) {
    return '$speed ኪ.ሜ/ሰ';
  }

  @override
  String weatherMillimeters(String amount) {
    return '$amount ሚ.ሜ';
  }

  @override
  String get weatherNoFarmTitle => 'የአየር ሁኔታን ለማየት እርሻዎን ያክሉ';

  @override
  String get weatherNoFarmMessage => 'ትንበያዎችን ለእርሻዎ ትክክለኛ ቦታ እናሳያለን።';

  @override
  String get weatherAddFarm => 'እርሻ ጨምር';

  @override
  String get weatherManageFarms => 'እርሻዎችን አስተዳድር';

  @override
  String get weatherSeasonTipBega =>
      'ደረቅ ወቅት፦ መስኖን ያቅዱ፣ መሬቱን ያዘጋጁ፣ የተከማቸ እህልን ከተባይ ይጠብቁ።';

  @override
  String get weatherSeasonTipBelg =>
      'አጭር የዝናብ ወቅት፦ ቀደምት ሰብሎችን ለመዝራትና ማዳበሪያ ለመጨመር ጥሩ ጊዜ ነው።';

  @override
  String get weatherSeasonTipKiremt =>
      'ዋና የዝናብ ወቅት፦ የውሃ መቋጠርን፣ አረምንና የፈንገስ በሽታዎችን ይከታተሉ።';

  @override
  String get weatherSeasonTipMeher =>
      'የመከር ወቅት፦ በደረቅ ቀናት ይሰብስቡና ከማከማቸትዎ በፊት እህሉን በደንብ ያድርቁ።';

  @override
  String get weatherAlertHeavyRainTitle => 'ከባድ ዝናብ ይጠበቃል';

  @override
  String weatherAlertHeavyRainBody(String amount, String day, String farm) {
    return '$day በ$farm $amount ሚ.ሜ ዝናብ ይጠበቃል። የውሃ መውረጃን ያረጋግጡና መርጨትን ያዘግዩ።';
  }

  @override
  String get weatherAlertHeatTitle => 'በጣም ሞቃታማ ቀናት ይጠበቃሉ';

  @override
  String weatherAlertHeatBody(String temperature, String day, String farm) {
    return '$day በ$farm እስከ $temperature ይደርሳል። በማለዳ ውሃ ያጠጡና ወጣት ተክሎችን ይጠብቁ።';
  }

  @override
  String get weatherAlertFrostTitle => 'የውርጭ ስጋት';

  @override
  String weatherAlertFrostBody(String temperature, String day, String farm) {
    return '$day በ$farm የሙቀት መጠኑ እስከ $temperature ሊወርድ ይችላል። ስሱ ሰብሎችን በሌሊት ይጠብቁ።';
  }

  @override
  String get weatherAlertWindTitle => 'ኃይለኛ ንፋስ';

  @override
  String weatherAlertWindBody(String speed, String day, String farm) {
    return '$day በ$farm እስከ $speed ኪ.ሜ/ሰ የሚደርስ ንፋስ። መርጨትን ያስወግዱና መጠለያዎችን ያጠናክሩ።';
  }

  @override
  String get weatherOpenDetails => 'የአየር ሁኔታ ዝርዝር ክፈት';
}
