// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTagline => 'የእርስዎ የAI የግብርና ረዳት';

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
  String get commonClose => 'ዝጋ';

  @override
  String get commonSeeAll => 'ሁሉንም እይ';

  @override
  String get commonLoading => 'በመጫን ላይ…';

  @override
  String get commonSearch => 'ፈልግ';

  @override
  String get commonNoResults => 'ምንም ውጤት አልተገኘም';

  @override
  String get commonGallery => 'ጋለሪ';

  @override
  String get commonChoosePhoto => 'ፎቶ ይምረጡ';

  @override
  String get commonTakePhoto => 'ፎቶ አንሳ';

  @override
  String get commonRemove => 'አስወግድ';

  @override
  String get commonNo => 'አይ';

  @override
  String get commonCopied => 'ተቀድቷል';

  @override
  String get commonShowMore => 'ተጨማሪ አሳይ';

  @override
  String get commonShowLess => 'ያነሰ አሳይ';

  @override
  String commonUpdatedAt(String time) {
    return '$time ተዘምኗል';
  }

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
    return '$day በ$farm እስከ $speed ኪ.ሜ/ሰ የሚደርስ ንፋስ ይጠበቃል። መርጨትን ያስወግዱና መጠለያዎችን ያጠናክሩ።';
  }

  @override
  String get weatherOpenDetails => 'የአየር ሁኔታ ዝርዝር ክፈት';

  @override
  String get diagnosisTitle => 'የሰብል ሐኪም';

  @override
  String get diagnosisSubtitle => 'የሰብል በሽታዎችን ከፎቶ ይለዩ';

  @override
  String get diagnosisSupportedCrops =>
      'በአሁኑ ጊዜ የበቆሎ ቅጠሎችን ብቻ ይደግፋል። ውጤቶቹ አስተማማኝ የሚሆኑት የአንድ ቅጠል ጥርት ያለ ፎቶ ሲሆን ብቻ ነው።';

  @override
  String get diagnosisPickTitle => 'የተጎዳውን ቅጠል ፎቶ ያንሱ';

  @override
  String get diagnosisPickMessage =>
      'በቀን ብርሃን ጥርት ያለ የቅርብ ፎቶ ያንሱ ወይም ከፎቶዎችዎ ይምረጡ።';

  @override
  String get diagnosisRetake => 'እንደገና አንሳ';

  @override
  String get diagnosisAnalyze => 'ፎቶውን መርምር';

  @override
  String get diagnosisAnalyzingTitle => 'ሰብልዎን በመመርመር ላይ…';

  @override
  String get diagnosisStepUploading => 'ፎቶ በመላክ ላይ';

  @override
  String get diagnosisStepDetecting => 'በሽታውን በመለየት ላይ';

  @override
  String get diagnosisStepAdvice => 'የሕክምና ምክር በማዘጋጀት ላይ';

  @override
  String get diagnosisFailed => 'ምርመራው አልተሳካም';

  @override
  String get diagnosisTipsTitle => 'ለጥሩ ፎቶ ምክሮች';

  @override
  String get diagnosisTipLight => 'ጥሩ የቀን ብርሃን ይጠቀሙ፤ ጠንካራ ጥላን ያስወግዱ';

  @override
  String get diagnosisTipCloseUp => 'አንድ የተጎዳ ቅጠል ፎቶውን እንዲሞላ ያድርጉ';

  @override
  String get diagnosisTipFocus => 'ፎቶው ጥርት እንዲል ስልኩን አይነቅንቁ';

  @override
  String get diagnosisTipSymptoms => 'ነጠብጣቦቹን፣ ቁስሎቹን ወይም የቀለም ለውጡን በግልጽ ያሳዩ';

  @override
  String get diagnosisHistoryTitle => 'የምርመራ ታሪክ';

  @override
  String get diagnosisRecent => 'የቅርብ ጊዜ ምርመራዎች';

  @override
  String get diagnosisHistoryEmptyTitle => 'እስካሁን ምርመራ የለም';

  @override
  String get diagnosisHistoryEmptyMessage => 'የሰብል ምርመራዎችዎ እዚህ ይታያሉ።';

  @override
  String get diagnosisStart => 'ሰብል መርምር';

  @override
  String get diagnosisClearHistory => 'ታሪኩን አጽዳ';

  @override
  String get diagnosisClearHistoryConfirm => 'ሁሉንም የተቀመጡ ምርመራዎች ይሰርዙ?';

  @override
  String get diagnosisDeleteConfirm => 'ይህን ምርመራ ይሰርዙ?';

  @override
  String get diagnosisDeleted => 'ምርመራው ተሰርዟል';

  @override
  String get diagnosisHealthyTitle => 'ሰብልዎ ጤናማ ይመስላል';

  @override
  String get diagnosisDiseaseDetected => 'በሽታ ተገኝቷል';

  @override
  String get diagnosisConfidence => 'የእርግጠኝነት መጠን';

  @override
  String get diagnosisLowConfidence =>
      'ዝቅተኛ እርግጠኝነት። ለማረጋገጥ የአንድ የተጎዳ ቅጠል ጥርት ያለ ፎቶ እንደገና ያንሱ።';

  @override
  String get diagnosisAbout => 'ስለዚህ በሽታ';

  @override
  String get diagnosisAboutHealthy => 'ስለ ሰብልዎ';

  @override
  String get diagnosisTreatments => 'የሚመከሩ ሕክምናዎች';

  @override
  String get diagnosisNoTreatmentHealthy => 'ሕክምና አያስፈልግም። ሰብልዎን መከታተልዎን ይቀጥሉ።';

  @override
  String get diagnosisNoTreatment =>
      'ምንም መድሃኒት አልተጠቆመም። የAI ረዳቱን ወይም የግብርና ባለሙያን ይጠይቁ።';

  @override
  String get diagnosisAdvice => 'መከላከያና የእርሻ ምክር';

  @override
  String get diagnosisSafetyNotice =>
      'ሁልጊዜ የምርቱን መለያ ያንብቡና መከላከያ ይልበሱ። ሕክምናዎችን በግብርና ባለሙያ ወይም ፈቃድ ባለው የግብርና ግብዓት አቅራቢ ያረጋግጡ።';

  @override
  String get diagnosisAskAi => 'ስለዚህ AIን ጠይቅ';

  @override
  String diagnosisAskAiPrompt(String crop, String disease) {
    return 'የእኔ $crop $disease አለበት። እንዴት ላክመውና እንዳይስፋፋ ልከላከል እችላለሁ?';
  }

  @override
  String diagnosisAskAiHealthyPrompt(String crop) {
    return 'የእኔ $crop ጤናማ ይመስላል። በዚህ ወቅት ጤናማ ሆኖ እንዲቆይ ምን ማድረግ አለብኝ?';
  }

  @override
  String get diagnosisDiagnoseAnother => 'ሌላ ሰብል መርምር';

  @override
  String get diagnosisNotFound => 'ይህ ምርመራ አልተገኘም።';

  @override
  String get diagnosisCropMaize => 'በቆሎ';

  @override
  String get diagnosisHealthy => 'ጤናማ';

  @override
  String get diagnosisCommonRust => 'የበቆሎ ዋግ';

  @override
  String get diagnosisGrayLeafSpot => 'ግራጫ የቅጠል ነጠብጣብ';

  @override
  String get diagnosisNorthernLeafBlight => 'የሰሜን ቅጠል ጠውልግ';

  @override
  String get diagnosisCameraError =>
      'ካሜራውን ወይም ፎቶዎቹን መክፈት አልተቻለም። እባክዎ የመተግበሪያውን ፈቃዶች ያረጋግጡ።';

  @override
  String get diagnosisPhotoSemantic => 'የተመረመረው ሰብል ፎቶ';

  @override
  String get treatmentsTitle => 'ሕክምናዎች';

  @override
  String get treatmentsEmptyTitle => 'እስካሁን የሕክምና ዕቅድ የለም';

  @override
  String get treatmentsEmptyMessage => 'የሚመከሩ መድሃኒቶችንና ምክሮችን ለማግኘት ሰብል ይመርምሩ።';

  @override
  String get treatmentsSafetyTitle => 'ፀረ-ተባይ መድሃኒቶችን በጥንቃቄ ይጠቀሙ';

  @override
  String get treatmentsSafetySummary =>
      'መከላከያ ልብስ ይልበሱ፣ በመለያው ላይ ያለውን መጠን ይከተሉ፣ ኬሚካሎችን ከልጆች፣ ከእንስሳትና ከውሃ ያርቁ።';

  @override
  String treatmentsMedicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መድሃኒቶች',
      one: '1 መድሃኒት',
    );
    return '$_temp0';
  }

  @override
  String get treatmentsHowToUse => 'አጠቃቀም';

  @override
  String get treatmentsNoInstructions => 'የመጠን ዝርዝር አልተሰጠም። የምርቱን መለያ ይከተሉ።';

  @override
  String get treatmentsRelatedDisease => 'ተዛማጅ በሽታ';

  @override
  String get treatmentsAdvice => 'የእርሻ ምክር';

  @override
  String get treatmentsWarnings => 'የደህንነት ማስጠንቀቂያዎች';

  @override
  String get treatmentsWarningPpe => 'ሲቀላቅሉና ሲረጩ ጓንት፣ ማስክና ረጅም እጅጌ ይልበሱ።';

  @override
  String get treatmentsWarningLabel =>
      'በምርቱ መለያ ላይ ያለውን መጠንና የጊዜ ልዩነት ይከተሉ። ከሚመከረው በላይ በፍጹም አይጠቀሙ።';

  @override
  String get treatmentsWarningHarvest =>
      'ከመሰብሰብ ወይም እንስሳትን ከማሰማራት በፊት የሚጠበቀውን ጊዜ ያክብሩ።';

  @override
  String get treatmentsWarningChildren =>
      'ኬሚካሎችን ከልጆች፣ ከእንስሳትና ከምግብ ርቀው በተቆለፈ ቦታ ያስቀምጡ።';

  @override
  String get treatmentsWarningWater =>
      'በጉድጓድ፣ በወንዝ ወይም በኩሬ አጠገብ አይርጩ፤ መርጫዎችንም በውስጣቸው አያጥቡ።';

  @override
  String get treatmentsWarningWind => 'በኃይለኛ ንፋስ ወይም ዝናብ ከመዝነቡ ቀደም ብሎ አይርጩ።';

  @override
  String get treatmentsWarningExpert =>
      'ምርቱን በግብርና ባለሙያ ወይም ፈቃድ ባለው የግብዓት አቅራቢ ያረጋግጡ።';

  @override
  String get treatmentsAiNotice =>
      'የመጠን መረጃው ከAI ረዳቱ የመጣ ስለሆነ ያልተሟላ ሊሆን ይችላል። ሁልጊዜ የምርቱን መለያ ያረጋግጡ።';

  @override
  String get treatmentsAskAi => 'ስለዚህ መድሃኒት AIን ጠይቅ';

  @override
  String treatmentsAskAiPrompt(String medicine, String disease) {
    return '$medicineን በ$disease ላይ በደህንነት እንዴት ልጠቀም? የሚመከረው መጠንና የመርጨት የጊዜ ልዩነት ምንድን ነው?';
  }

  @override
  String get treatmentsNotFound => 'ይህ ሕክምና አልተገኘም።';

  @override
  String treatmentsFor(String disease) {
    return 'ለ$disease';
  }

  @override
  String get chatTitle => 'አባቢዮ AI';

  @override
  String get chatSubtitle => 'የእርስዎ የግብርና ረዳት';

  @override
  String get chatGreetingTitle => 'ዛሬ እርሻዎን እንዴት ልርዳ?';

  @override
  String get chatGreetingMessage =>
      'ስለ ሰብሎች፣ ተባዮች፣ በሽታዎች፣ አፈር፣ የአየር ሁኔታ ወይም እንስሳት በራስዎ ቋንቋ ይጠይቁ።';

  @override
  String get chatSuggestionArmyworm => 'በበቆሎ ላይ የሚከሰተውን ተምች እንዴት መቆጣጠር እችላለሁ?';

  @override
  String get chatSuggestionTeff => 'ጤፍ ለመዝራት ምርጡ ጊዜ መቼ ነው?';

  @override
  String get chatSuggestionFertilizer => 'ስንዴ በሄክታር ምን ያህል ማዳበሪያ ያስፈልገዋል?';

  @override
  String get chatSuggestionCoffee => 'የቡና ፍሬ በሽታን እንዴት መከላከል እችላለሁ?';

  @override
  String get chatSuggestionSoil => 'የአፈሬን ለምነት በተፈጥሯዊ መንገድ እንዴት ማሻሻል እችላለሁ?';

  @override
  String get chatSuggestionStorage => 'ከምርት በኋላ እህልን በደህንነት እንዴት ማከማቸት እችላለሁ?';

  @override
  String get chatInputHint => 'የግብርና ጥያቄ ይጠይቁ…';

  @override
  String get chatSend => 'ላክ';

  @override
  String get chatTyping => 'አባቢዮ እየጻፈ ነው…';

  @override
  String get chatNotSent => 'አልተላከም';

  @override
  String get chatCopy => 'ቅዳ';

  @override
  String get chatDisclaimer =>
      'የAI መልሶች ሊሳሳቱ ይችላሉ። አስፈላጊ ውሳኔዎችን ከአካባቢዎ የግብርና ባለሙያ ጋር ያረጋግጡ።';

  @override
  String get chatNewChat => 'አዲስ ውይይት';

  @override
  String get chatHistoryTitle => 'የውይይት ታሪክ';

  @override
  String get chatHistoryEmptyTitle => 'እስካሁን ውይይት የለም';

  @override
  String get chatHistoryEmptyMessage => 'ለአባቢዮ AI ያቀረቧቸው ጥያቄዎች እዚህ ይቀመጣሉ።';

  @override
  String get chatStartChat => 'ውይይት ጀምር';

  @override
  String get chatDeleteConversation => 'ይህን ውይይት ይሰርዙ?';

  @override
  String get chatConversationDeleted => 'ውይይቱ ተሰርዟል';

  @override
  String get chatClearAll => 'ሁሉንም አጽዳ';

  @override
  String get chatClearAllConfirm => 'ሁሉንም ውይይቶች ይሰርዙ?';

  @override
  String chatMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መልዕክቶች',
      one: '1 መልዕክት',
    );
    return '$_temp0';
  }

  @override
  String get chatYou => 'እርስዎ';

  @override
  String get communityTitle => 'ማህበረሰብ';

  @override
  String get communityMyPosts => 'የእኔ ልጥፎች';

  @override
  String get communityNewPost => 'አዲስ ልጥፍ';

  @override
  String get communityComposerPrompt => 'ለሌሎች ገበሬዎች አንድ ነገር ያጋሩ…';

  @override
  String get communityEmptyTitle => 'እስካሁን ልጥፍ የለም';

  @override
  String get communityEmptyMessage => 'ጥያቄ ወይም ምክር በማጋራት የመጀመሪያው ይሁኑ።';

  @override
  String get communityLike => 'ውደድ';

  @override
  String get communityUnlike => 'መውደድ አንሳ';

  @override
  String communityLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count መውደዶች',
      one: '1 መውደድ',
      zero: 'ምንም መውደድ የለም',
    );
    return '$_temp0';
  }

  @override
  String communityComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አስተያየቶች',
      one: '1 አስተያየት',
      zero: 'አስተያየት የለም',
    );
    return '$_temp0';
  }

  @override
  String get communityComment => 'አስተያየት';

  @override
  String get communityCommentsTitle => 'አስተያየቶች';

  @override
  String get communityNoComments =>
      'እስካሁን ምንም አስተያየት የለም። የመጀመሪያውን አስተያየት ይስጡ!';

  @override
  String get communityWriteComment => 'አስተያየት ይጻፉ…';

  @override
  String get communitySendComment => 'አስተያየት ላክ';

  @override
  String get communityEditComment => 'አስተያየት አርትዕ';

  @override
  String get communityDeleteComment => 'ይህን አስተያየት ይሰርዙ?';

  @override
  String get communityCommentDeleted => 'አስተያየቱ ተሰርዟል';

  @override
  String get communityCommentPosted => 'አስተያየቱ ተለጥፏል';

  @override
  String get communityEditPost => 'ልጥፍ አርትዕ';

  @override
  String get communityDeletePost => 'ልጥፍ ሰርዝ';

  @override
  String get communityDeletePostConfirm => 'ይህን ልጥፍ ይሰርዙ? አስተያየቶቹም አብረው ይሰረዛሉ።';

  @override
  String get communityPostDeleted => 'ልጥፉ ተሰርዟል';

  @override
  String get communityPostPublished => 'ልጥፉ ታትሟል';

  @override
  String get communityPostUpdated => 'ልጥፉ ተዘምኗል';

  @override
  String get communityPublish => 'ለጥፍ';

  @override
  String get communityTextHint => 'ምን ማጋራት ወይም መጠየቅ ይፈልጋሉ?';

  @override
  String get communityAddPhoto => 'ፎቶ ጨምር';

  @override
  String get communityReplacePhoto => 'ፎቶ ቀይር';

  @override
  String get communityPhotoReplaceNote => 'የአሁኑ ፎቶ ሊቀየር ይችላል እንጂ ሊወገድ አይችልም።';

  @override
  String get communityDiscardTitle => 'ለውጦችዎን ይተዉ?';

  @override
  String get communityDiscard => 'ተው';

  @override
  String communityUploading(String percent) {
    return 'በመስቀል ላይ… $percent';
  }

  @override
  String get communityPostNotFound => 'ይህ ልጥፍ ከእንግዲህ አይገኝም።';

  @override
  String get communityMyPostsEmptyTitle => 'እስካሁን አልለጠፉም';

  @override
  String get communityMyPostsEmptyMessage =>
      'ልምድዎን ያጋሩ፣ ጥያቄ ይጠይቁ ወይም ሌላ ገበሬን ይርዱ።';

  @override
  String get communityWriteFirstPost => 'የመጀመሪያ ልጥፍዎን ይጻፉ';

  @override
  String get communityPostOptions => 'የልጥፍ አማራጮች';

  @override
  String get communityCommentOptions => 'የአስተያየት አማራጮች';

  @override
  String get communityLoadMoreError => 'ተጨማሪ ልጥፎችን መጫን አልተቻለም።';

  @override
  String get communityEdited => 'ተስተካክሏል';

  @override
  String communityPhotoSemantic(String name) {
    return 'በ$name የተጋራ ፎቶ';
  }

  @override
  String get authWelcomeTitle => 'ብልህ እርሻ ከዚህ ይጀምራል';

  @override
  String get authWelcomeSubtitle => 'ለኢትዮጵያ ገበሬዎች የAI ምክር፣ በራስዎ ቋንቋ።';

  @override
  String get authBenefitDiagnose => 'የሰብል በሽታዎችን ከፎቶ ይለዩ';

  @override
  String get authBenefitAssistant => 'የAI የግብርና ረዳቱን ማንኛውንም ነገር ይጠይቁ';

  @override
  String get authBenefitWeather => 'የአካባቢ የአየር ሁኔታና የእርሻ ምክር';

  @override
  String get authChooseLanguage => 'ቋንቋዎን ይምረጡ';

  @override
  String get authCreateAccount => 'መለያ ፍጠር';

  @override
  String get authHaveAccount => 'መለያ አለኝ';

  @override
  String get authLoginTitle => 'እንኳን በደህና ተመለሱ';

  @override
  String get authLoginSubtitle => 'በስልክ ቁጥርዎ ይግቡ';

  @override
  String get authPhoneLabel => 'ስልክ ቁጥር';

  @override
  String get authPasswordLabel => 'የይለፍ ቃል';

  @override
  String get authShowPassword => 'የይለፍ ቃሉን አሳይ';

  @override
  String get authHidePassword => 'የይለፍ ቃሉን ደብቅ';

  @override
  String get authForgotPassword => 'የይለፍ ቃልዎን ረሱ?';

  @override
  String get authLoginButton => 'ግባ';

  @override
  String get authNoAccount => 'መለያ የለዎትም?';

  @override
  String get authRegisterLink => 'ይፍጠሩ';

  @override
  String get authAccountDeleted => 'መለያዎ ተሰርዟል።';

  @override
  String get authLanguageMenu => 'ቋንቋ ቀይር';

  @override
  String get authRegisterTitle => 'መለያዎን ይፍጠሩ';

  @override
  String get authRegisterSubtitle => 'ከአንድ ደቂቃ ያነሰ ጊዜ ይወስዳል።';

  @override
  String get authFullNameLabel => 'ሙሉ ስም';

  @override
  String get authFullNameHint => 'ለምሳሌ፦ አበበ ከበደ';

  @override
  String get authConfirmPasswordLabel => 'የይለፍ ቃል ያረጋግጡ';

  @override
  String get authAccountSection => 'የመለያ ዝርዝሮች';

  @override
  String get authLocationSection => 'የት ነው የሚያርሱት?';

  @override
  String get authRegion => 'ክልል';

  @override
  String get authZone => 'ዞን';

  @override
  String get authWoreda => 'ወረዳ';

  @override
  String get authSelectRegion => 'ክልል ይምረጡ';

  @override
  String get authSelectZone => 'ዞን ይምረጡ';

  @override
  String get authSelectWoreda => 'ወረዳ ይምረጡ';

  @override
  String get authSelectRegionFirst => 'መጀመሪያ ክልል ይምረጡ';

  @override
  String get authSelectZoneFirst => 'መጀመሪያ ዞን ይምረጡ';

  @override
  String get authTerms =>
      'አባቢዮ ምክር ይሰጣል እንጂ ዋስትና አይሰጥም። አስፈላጊ ውሳኔዎችን ሁልጊዜ ከአካባቢዎ ባለሙያ ጋር ያረጋግጡ።';

  @override
  String get authHaveAccountQuestion => 'መለያ አለዎት?';

  @override
  String get authLoginLink => 'ይግቡ';

  @override
  String get authForgotTitle => 'የይለፍ ቃልዎን ዳግም ያስጀምሩ';

  @override
  String get authForgotSubtitle => 'ስልክ ቁጥርዎን ያስገቡ፤ ባለ 6 አሃዝ ኮድ እንልክልዎታለን።';

  @override
  String get authSendCode => 'ኮድ ላክ';

  @override
  String get authCodeSent => 'ኮዱ ተልኳል';

  @override
  String get authResetTitle => 'ኮዱን ያስገቡ';

  @override
  String authResetSubtitle(String phone) {
    return 'ወደ $phone ባለ 6 አሃዝ ኮድ ልከናል።';
  }

  @override
  String get authCodeLabel => 'ባለ 6 አሃዝ ኮድ';

  @override
  String get authCodeInvalid => 'ባለ 6 አሃዝ ኮዱን ያስገቡ';

  @override
  String get authNewPasswordLabel => 'አዲስ የይለፍ ቃል';

  @override
  String get authResetButton => 'የይለፍ ቃል ቀይር';

  @override
  String get authResetSuccess => 'የይለፍ ቃልዎ ተቀይሯል። እባክዎ ይግቡ።';

  @override
  String get authGoToLogin => 'ወደ መግቢያ ተመለስ';

  @override
  String get settingsTitle => 'ቅንብሮች';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsAppearance => 'ገጽታ';

  @override
  String get settingsThemeSystem => 'እንደ ስልኩ';

  @override
  String get settingsThemeLight => 'ብሩህ';

  @override
  String get settingsThemeDark => 'ጨለማ';

  @override
  String get settingsCalendar => 'የቀን መቁጠሪያ';

  @override
  String get settingsCalendarAuto => 'ራስ-ሰር';

  @override
  String get settingsCalendarAutoHint =>
      'ለአፋን ኦሮሞና ለአማርኛ የኢትዮጵያ፣ ለእንግሊዝኛ የግሪጎሪያን ቀን መቁጠሪያ';

  @override
  String get settingsCalendarEthiopian => 'የኢትዮጵያ';

  @override
  String get settingsCalendarGregorian => 'ግሪጎሪያን';

  @override
  String settingsCalendarExample(String date) {
    return 'ዛሬ፦ $date';
  }

  @override
  String get settingsNotifications => 'ማሳወቂያዎች';

  @override
  String get settingsWeatherAlerts => 'የአየር ሁኔታ ማስጠንቀቂያዎች';

  @override
  String get settingsWeatherAlertsHint =>
      'ለእርሻዎ የከባድ ዝናብ፣ የሙቀት፣ የውርጭና የንፋስ ማስጠንቀቂያዎች';

  @override
  String get settingsAbout => 'ስለ መተግበሪያው';

  @override
  String get settingsAboutText =>
      'አባቢዮ የኢትዮጵያ ገበሬዎች የሰብል በሽታዎችን እንዲለዩ፣ የAI የግብርና ምክር እንዲያገኙና በአየር ሁኔታ መሰረት እንዲያቅዱ ይረዳል።';

  @override
  String settingsVersion(String version) {
    return 'ስሪት $version';
  }

  @override
  String get settingsDataSource => 'የመረጃ ምንጭ';

  @override
  String get settingsPrivacyPolicy => 'የግላዊነት ፖሊሲ';

  @override
  String settingsLinkFailed(String url) {
    return 'ገጹን መክፈት አልተቻለም። $url ን በአሳሽዎ ይክፈቱ።';
  }

  @override
  String get settingsLogout => 'ውጣ';

  @override
  String get settingsLogoutConfirm => 'ከአባቢዮ ይውጡ?';

  @override
  String get profileEdit => 'መገለጫ አርትዕ';

  @override
  String get profileChangePhoto => 'ፎቶ ቀይር';

  @override
  String get profilePhoneReadOnly => 'ስልክ ቁጥርዎ ሊቀየር አይችልም።';

  @override
  String get profileSaved => 'መገለጫው ተዘምኗል';

  @override
  String get profileStatFarms => 'እርሻዎች';

  @override
  String get profileStatDiagnoses => 'ምርመራዎች';

  @override
  String get profileStatPosts => 'ልጥፎች';

  @override
  String get profileAccountSection => 'መለያ';

  @override
  String get profileFarmingSection => 'የእኔ እርሻ';

  @override
  String get profilePreferencesSection => 'ምርጫዎች';

  @override
  String get profileChangePassword => 'የይለፍ ቃል ቀይር';

  @override
  String get profileDeleteAccount => 'መለያ ሰርዝ';

  @override
  String get profileDeleteAccountTitle => 'መለያዎን ይሰርዙ?';

  @override
  String get profileDeleteAccountMessage =>
      'ይህ መለያዎን፣ ልጥፎችዎን፣ አስተያየቶችዎንና እርሻዎችዎን እስከመጨረሻው ይሰርዛል። ሊመለስ አይችልም።';

  @override
  String get profileCurrentPassword => 'የአሁኑ የይለፍ ቃል';

  @override
  String get profilePasswordChanged => 'የይለፍ ቃሉ ተቀይሯል';

  @override
  String get profileChangePasswordHint => 'ለመገመት አስቸጋሪ የሆኑ ቢያንስ 6 ቁምፊዎችን ይጠቀሙ።';

  @override
  String profileMemberSince(String date) {
    return 'ከ$date ጀምሮ አባል';
  }

  @override
  String get profileSaveChanges => 'ለውጦችን አስቀምጥ';

  @override
  String get notificationsTitle => 'ማሳወቂያዎች';

  @override
  String get notificationsMarkAllRead => 'ሁሉንም እንደተነበበ ምልክት አድርግ';

  @override
  String get notificationsClearAll => 'ሁሉንም አጽዳ';

  @override
  String get notificationsClearConfirm => 'ሁሉንም ማሳወቂያዎች ይሰርዙ?';

  @override
  String get notificationsEmptyTitle => 'ሁሉንም አይተዋል';

  @override
  String get notificationsEmptyMessage =>
      'የአየር ሁኔታ ማስጠንቀቂያዎች፣ የምርመራ ውጤቶችና በልጥፎችዎ ላይ ያሉ እንቅስቃሴዎች እዚህ ይታያሉ።';

  @override
  String get notificationsEarlier => 'ቀደም ሲል';

  @override
  String get notificationsUnread => 'ያልተነበበ';

  @override
  String get notificationsDeleted => 'ማሳወቂያው ተሰርዟል';

  @override
  String get notificationsMoreOptions => 'ተጨማሪ አማራጮች';

  @override
  String get notificationsWelcomeTitle => 'እንኳን ወደ አባቢዮ በደህና መጡ!';

  @override
  String get notificationsWelcomeBody =>
      'የአየር ሁኔታ ማስጠንቀቂያ ለማግኘት እርሻዎን ያክሉ፣ ወይም የሕክምና ምክር ለማግኘት የታመመ ተክል ፎቶ ያንሱ።';

  @override
  String get notificationsDiagnosisTitle => 'የምርመራ ውጤት ዝግጁ ነው';

  @override
  String notificationsDiagnosisBody(
    String disease,
    String crop,
    String percent,
  ) {
    return '$disease በ$crop ላይ · $percent እርግጠኝነት';
  }

  @override
  String notificationsDiagnosisHealthyBody(String crop, String percent) {
    return '$cropዎ ጤናማ ይመስላል · $percent እርግጠኝነት';
  }

  @override
  String get notificationsCommunityTitle => 'በልጥፍዎ ላይ አዲስ እንቅስቃሴ';

  @override
  String notificationsNewComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አዲስ አስተያየቶች',
      one: '1 አዲስ አስተያየት',
    );
    return '$_temp0';
  }

  @override
  String notificationsNewLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count አዲስ መውደዶች',
      one: '1 አዲስ መውደድ',
    );
    return '$_temp0';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'እንደምን አደሩ፣ $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'እንደምን ዋሉ፣ $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'እንደምን አመሹ፣ $name';
  }

  @override
  String get homeSubtitle => 'በእርሻዎ ላይ እየሆነ ያለው ይኸውና';

  @override
  String get homeQuickActions => 'ፈጣን ተግባራት';

  @override
  String get homeActionDiagnose => 'ሰብል መርምር';

  @override
  String get homeActionAskAi => 'AIን ጠይቅ';

  @override
  String get homeRecommendations => 'የእርሻ ምክሮች';

  @override
  String homeRecommendationsFor(String farm) {
    return 'ለ$farm';
  }

  @override
  String get homeRecommendationsLoading =>
      'ለእርሻዎ ምክር በማዘጋጀት ላይ። ጥቂት ሰከንዶች ሊወስድ ይችላል…';

  @override
  String get homeRecommendationsNoFarm =>
      'በወቅትዎና በአየር ሁኔታዎ ላይ የተመሰረተ ምክር ለማግኘት እርሻዎን ያክሉ።';

  @override
  String get homeRecommendationsEmpty =>
      'በአሁኑ ጊዜ ምክር የለም። ቆየት ብለው ለማደስ ወደ ታች ይጎትቱ።';

  @override
  String get homeAiGenerated => 'በAI የተዘጋጀ';

  @override
  String get homeRecentActivity => 'የቅርብ ጊዜ እንቅስቃሴ';

  @override
  String get homeRecentEmptyTitle => 'እስካሁን እንቅስቃሴ የለም';

  @override
  String get homeRecentEmptyMessage => 'ምርመራዎችዎ፣ ጥያቄዎችዎና ልጥፎችዎ እዚህ ይታያሉ።';

  @override
  String get homeActivityDiagnosis => 'የሰብል ምርመራ';

  @override
  String get homeActivityChat => 'AI ውይይት';

  @override
  String get homeActivityPost => 'የእርስዎ ልጥፍ';

  @override
  String get errorResetCodeInvalid =>
      'ኮዱ ትክክል አይደለም ወይም ጊዜው አልፏል። መልዕክቱን ያረጋግጡ ወይም አዲስ ኮድ ይጠይቁ።';

  @override
  String get errorTooManyRequests =>
      'በጣም ብዙ ሙከራዎች ተደርገዋል። እባክዎ ትንሽ ቆይተው እንደገና ይሞክሩ።';

  @override
  String get errorSmsFailed => 'መልዕክቱን አሁን መላክ አልተቻለም። እባክዎ ቆይተው እንደገና ይሞክሩ።';

  @override
  String get authResendCode => 'ኮዱን እንደገና ላክ';

  @override
  String authResendCodeIn(int seconds) {
    return 'እንደገና ለመላክ $seconds ሰከንድ ይጠብቁ';
  }

  @override
  String get settingsTermsOfUse => 'የአጠቃቀም ደንቦች';

  @override
  String legalAgreement(String terms, String privacy) {
    return 'መለያ በመፍጠር $termsን እና $privacyን ይቀበላሉ።';
  }

  @override
  String get updateRequiredTitle => 'ማዘመን ያስፈልጋል';

  @override
  String get updateRequiredMessage =>
      'ይህ የአባቢዮ ስሪት ከአሁን በኋላ አይደገፍም። መጠቀምዎን ለመቀጠል መተግበሪያውን ያዘምኑ።';

  @override
  String get updateAvailable => 'አዲስ የአባቢዮ ስሪት ወጥቷል።';

  @override
  String get updateNow => 'አዘምን';

  @override
  String get errorCommunityBanned =>
      'ደንቦችን በመጣስዎ ምክንያት በማህበረሰቡ ውስጥ መለጠፍም ሆነ አስተያየት መስጠት አይችሉም። ስህተት ነው ብለው ካሰቡ ድጋፍ ሰጪውን ያነጋግሩ።';

  @override
  String get moderationReportPost => 'ልጥፉን ሪፖርት አድርግ';

  @override
  String get moderationReportComment => 'አስተያየቱን ሪፖርት አድርግ';

  @override
  String get moderationReportUser => 'ተጠቃሚውን ሪፖርት አድርግ';

  @override
  String get moderationReportQuestion => 'ይህን ለምን ሪፖርት ያደርጋሉ?';

  @override
  String get moderationReasonSpam => 'አይፈለጌ መልዕክት ወይም ማጭበርበር';

  @override
  String get moderationReasonAbuse => 'ትንኮሳ ወይም ጥላቻ';

  @override
  String get moderationReasonMisinformation => 'የተሳሳተ ወይም አደገኛ ምክር';

  @override
  String get moderationReasonInappropriate => 'ወሲባዊ ወይም ጥቃት የሚያሳይ ይዘት';

  @override
  String get moderationReasonOther => 'ሌላ';

  @override
  String get moderationReportDetailsHint => 'ዝርዝር ይጨምሩ (አማራጭ)';

  @override
  String get moderationReportSubmit => 'ሪፖርቱን ላክ';

  @override
  String get moderationReportSent => 'እናመሰግናለን። ሪፖርቱን እንገመግማለን።';

  @override
  String get moderationBlock => 'አግድ';

  @override
  String moderationBlockUser(String name) {
    return '$nameን አግድ';
  }

  @override
  String moderationBlockConfirmTitle(String name) {
    return '$nameን ያግዱ?';
  }

  @override
  String get moderationBlockConfirmMessage =>
      'ልጥፎቻቸውንና አስተያየቶቻቸውን አያዩም። እነርሱ አይነገራቸውም።';

  @override
  String moderationBlocked(String name) {
    return '$name ታግዷል።';
  }

  @override
  String get moderationUnblock => 'እገዳ አንሳ';

  @override
  String moderationUnblocked(String name) {
    return 'የ$name እገዳ ተነስቷል።';
  }

  @override
  String get moderationBlockedUsersTitle => 'የታገዱ ተጠቃሚዎች';

  @override
  String get moderationBlockedUsersEmpty => 'ማንንም አላገዱም';

  @override
  String get moderationBlockedUsersHint =>
      'ከልጥፋቸው ወይም ከአስተያየታቸው ምናሌ ማገድ ይችላሉ። የሚጽፉትን አያዩም።';

  @override
  String get moderationUnderReview => 'በግምገማ ላይ';

  @override
  String get moderationUnderReviewHint =>
      'ሪፖርት ስለተደረገ አወያይ እስኪገመግመው ድረስ ከሌሎች ተደብቋል።';

  @override
  String get guidelinesTitle => 'የማህበረሰብ ደንቦች';

  @override
  String get guidelinesIntro =>
      'ማህበረሰቡ ገበሬዎች እርስ በርስ የሚረዳዱበት ነው። ከመለጠፍዎ በፊት እነዚህን ደንቦች ይቀበሉ፦';

  @override
  String get guidelinesRuleRespect => 'አክብሮት ይኑርዎ፦ ስድብ፣ ዛቻ፣ ትንኮሳ ወይም ጥላቻ የለም።';

  @override
  String get guidelinesRuleSafe => 'ወሲባዊ፣ ጥቃት የሚያሳይ ወይም አስደንጋጭ ይዘት አይለጥፉ።';

  @override
  String get guidelinesRuleSpam => 'አይፈለጌ መልዕክት፣ ማጭበርበር ወይም ማስታወቂያ አይለጥፉ።';

  @override
  String get guidelinesRuleAdvice =>
      'ታማኝ ምክር ያካፍሉ። አደገኛ የፀረ-ተባይ አጠቃቀምን በፍጹም አይምከሩ።';

  @override
  String get guidelinesRulePrivacy => 'የሌሎችን የግል መረጃ ወይም ፎቶ ያለፈቃዳቸው አያጋሩ።';

  @override
  String get guidelinesEnforcement =>
      'ደንቦቹን የሚጥስ ነገር ሪፖርት ያድርጉ። የሚጥስ ይዘት ይወገዳል፤ የለጠፉትም ይታገዳሉ።';

  @override
  String get guidelinesReadTerms => 'ሙሉውን የአጠቃቀም ደንብ ያንብቡ';

  @override
  String get guidelinesAgree => 'እስማማለሁ';

  @override
  String get shareAction => 'አጋራ';

  @override
  String get shareSheetTitle => 'አጋራ';

  @override
  String get shareFormatText => 'ጽሑፍ';

  @override
  String get shareFormatImage => 'ምስል';

  @override
  String get shareTelegram => 'ቴሌግራም';

  @override
  String get shareWhatsApp => 'ዋትስአፕ';

  @override
  String get shareSms => 'አጭር መልዕክት';

  @override
  String get shareMoreApps => 'ሌሎች መተግበሪያዎች';

  @override
  String get shareImageButton => 'ምስሉን አጋራ';

  @override
  String get shareImageHint => 'በሚቀጥለው ደረጃ ቴሌግራምን፣ ዋትስአፕን ወይም ሌላ መተግበሪያ ይምረጡ።';

  @override
  String get shareFailed => 'ማጋራት አልተቻለም። እባክዎ እንደገና ይሞክሩ።';

  @override
  String shareFooter(String url) {
    return 'ከአባቢዮ የተላከ፣ ነፃ የAI የግብርና ረዳት፦ $url';
  }

  @override
  String get shareGetApp => 'አባቢዮን ከGoogle Play በነፃ ያውርዱ';

  @override
  String get shareAiDisclaimer =>
      'የAI ምክር ነው። ማንኛውንም ኬሚካል ከመጠቀምዎ በፊት ከአካባቢዎ የግብርና ባለሙያ ጋር ያረጋግጡ።';

  @override
  String get shareKindDiagnosis => 'የሰብል ምርመራ';

  @override
  String get shareKindTreatment => 'ሕክምና';

  @override
  String get shareKindAnswer => 'ከአባቢዮ AI የተሰጠ መልስ';

  @override
  String shareQuestion(String question) {
    return 'ጥያቄ፦ $question';
  }

  @override
  String shareConfidence(String percent) {
    return 'የእርግጠኝነት መጠን፦ $percent';
  }

  @override
  String get widgetSignedOut => 'የእርሻዎን የአየር ሁኔታ እዚህ ለማየት ወደ አባቢዮ ይግቡ።';

  @override
  String get widgetOutOfDate => 'ይህ የአየር ሁኔታ መረጃ የቆየ ነው። ለማደስ ↻ን ይንኩ።';

  @override
  String get calculatorTitle => 'የማዳበሪያና የዘር ማስሊያ';

  @override
  String get calculatorShortcutSubtitle =>
      'ለማሳዎ የሚያስፈልገውን ዩሪያ፣ NPS እና ዘር በግብርና ሚኒስቴር ምክረ ሀሳብ መሠረት ያስሉ';

  @override
  String get calculatorCrop => 'ሰብል';

  @override
  String get calculatorFieldSize => 'የማሳ ስፋት';

  @override
  String get calculatorAreaLabel => 'ስፋት';

  @override
  String get calculatorHectares => 'ሄክታር';

  @override
  String get calculatorTimad => 'ጥማድ';

  @override
  String get calculatorTimadNote =>
      '1 ጥማድ እንደ ¼ ሄክታር ተቆጥሯል። የጥማድ ስፋት ከአካባቢ አካባቢ ይለያያል። የእርስዎ የተለየ ከሆነ ስፋቱን በሄክታር ያስገቡ።';

  @override
  String get calculatorAreaInvalid => 'ከ0 የሚበልጥ ስፋት ያስገቡ።';

  @override
  String calculatorAreaTooLarge(String max) {
    return 'እስከ $max የሚደርስ ስፋት ያስገቡ።';
  }

  @override
  String get calculatorFieldCondition => 'የማሳዎ ሁኔታ';

  @override
  String get calculatorSeedType => 'የአዘራር ዘዴ ወይም የዘር ፍሬ መጠን';

  @override
  String get calculatorEnterArea => 'ምን ያህል እንደሚያስፈልግዎ ለማየት የማሳዎን ስፋት ያስገቡ።';

  @override
  String get calculatorResultsTitle => 'የሚያስፈልግዎ';

  @override
  String get calculatorSeed => 'ዘር';

  @override
  String get calculatorNps => 'NPS ማዳበሪያ';

  @override
  String get calculatorUrea => 'ዩሪያ ማዳበሪያ';

  @override
  String calculatorKg(String amount) {
    return '$amount ኪ.ግ';
  }

  @override
  String calculatorGrams(String amount) {
    return '$amount ግራም';
  }

  @override
  String calculatorKgPerHectare(String amount) {
    return 'በሄክታር $amount ኪ.ግ';
  }

  @override
  String calculatorBags(String count) {
    return 'ወደ $count ከረጢት (50 ኪ.ግ) ገደማ';
  }

  @override
  String get calculatorUreaNotNeeded => 'ለዚህ ሰብል አያስፈልግም';

  @override
  String get calculatorWhenToApply => 'መቼ እንደሚጨመር';

  @override
  String calculatorSourceLabel(String source) {
    return 'ምንጭ፦ $source';
  }

  @override
  String get calculatorDisclaimer =>
      'እነዚህ የግብርና ሚኒስቴር አጠቃላይ ምክረ ሀሳቦች ሲሆኑ የአካባቢ ምክረ ሀሳብ ለሌላቸው ቦታዎች ያገለግላሉ። ወረዳዎ በአፈር ምርመራ ላይ የተመሠረተ ምክረ ሀሳብ ካለው ወይም የግብርና ባለሙያዎ የተለየ መጠን ከሰጠዎት እሱን ይጠቀሙ።';

  @override
  String get cropTeff => 'ጤፍ';

  @override
  String get cropWheat => 'ስንዴ';

  @override
  String get cropMaize => 'በቆሎ';

  @override
  String get cropSorghum => 'ማሽላ';

  @override
  String get cropFabaBean => 'ባቄላ';

  @override
  String get cropFieldPea => 'አተር';

  @override
  String get cropChickpea => 'ሽምብራ';

  @override
  String get cropLentil => 'ምስር';

  @override
  String get cropHaricotBean => 'ቦሎቄ';

  @override
  String get calcTeffBlackSoil => 'ኮትቻ (ጥቁር) ወይም ደለላማ አፈር';

  @override
  String get calcTeffRedSoil => 'ቀይ ወይም ገምቦሬ አፈር';

  @override
  String get calcTeffAfterPulse =>
      'እንደ ባቄላ ወይም አተር ካሉ የጥራጥሬ ሰብሎች በኋላ፣ ቃርሚያው በማሳው ላይ ሲቀር';

  @override
  String get calcWheatBlackSoil => 'ኮትቻ (ጥቁር) አፈር፣ በመደብ ላይ የሚዘራ';

  @override
  String get calcWheatRedSoil => 'ቀይ (ቀላል) አፈር፣ በመስመር የሚዘራ';

  @override
  String get calcMaizeOromiaSouth =>
      'በቂ ዝናብ የሚያገኝ ወይና ደጋ ወይም ቆላ፣ በኦሮሚያ ወይም በደቡብ ክልሎች';

  @override
  String get calcMaizeAmhara => 'በቂ ዝናብ የሚያገኝ ወይና ደጋ ወይም ቆላ፣ በአማራ ክልል';

  @override
  String get calcMaizeDryAreas => 'ዝናብ አጠር አካባቢዎች';

  @override
  String get calcFabaMostSoils => 'አብዛኛው አፈር';

  @override
  String get calcFabaAcidSoil => 'አሲዳማ አፈር፣ እንደ ወልመራ ወይም ደብረ ማርቆስ አካባቢ';

  @override
  String get calcTeffHandSowing => 'በብተና ወይም በእጅ በመስመር የሚዘራ';

  @override
  String get calcTeffRowPlanter => 'በመስመር መዝሪያ ማሽን የሚዘራ';

  @override
  String get calcSmallSeeds => 'ትንሽ ፍሬ ያለው ዝርያ';

  @override
  String get calcMediumSeeds => 'መካከለኛ ፍሬ ያለው ዝርያ';

  @override
  String get calcLargeSeeds => 'ትልቅ ፍሬ ያለው ዝርያ';

  @override
  String get calcMediumOrLargeSeeds => 'መካከለኛ ወይም ትልቅ ፍሬ ያለው ዝርያ';

  @override
  String get calcSourceTeff => 'ግብርና ሚኒስቴር፣ የጤፍ አመራረት ፓኬጅ (የካቲት 2016 ዓ.ም.)';

  @override
  String get calcSourceMaize =>
      'ግብርና ሚኒስቴር፣ በዝናብና በመስኖ የበቆሎ ሰብል አመራረት ፓኬጅ (መስከረም 2016 ዓ.ም.)';

  @override
  String get calcSourceSorghum =>
      'ግብርና ሚኒስቴር፣ የማሽላ አመራረት ማንዋል (የካቲት 2016 ዓ.ም.)';

  @override
  String get calcSourcePulses =>
      'ግብርና ሚኒስቴር፣ የጥራጥሬ ሰብሎች አመራረት ፓኬጅ (የካቲት 2016 ዓ.ም.)';

  @override
  String get calcSourceCropPackage =>
      'ግብርና እና እንስሳት ሀብት ሚኒስቴር፣ የሰብል አመራረት ፓኬጅ (ሰኔ 2010 ዓ.ም.)';

  @override
  String get calcTimingTeff =>
      'NPSን በሙሉ በዘር ወቅት በቦዩ ውስጥ ያስቀምጡ። ግማሹን ዩሪያ ጤፉ ከበቀለ ከ15–18 ቀናት በኋላ የመጀመሪያው አረም እንደታረመ፣ ቀሪውን ግማሽ ደግሞ ከበቀለ ከ35–40 ቀናት በኋላ ይጨምሩ።';

  @override
  String get calcTimingWheat =>
      'NPSን በሙሉ በዘር ወቅት ይጨምሩ። የዩሪያውን አንድ ሦስተኛ በዘር ወቅት፣ ሁለት ሦስተኛውን ደግሞ ከተዘራ ከ30–35 ቀናት በኋላ አረሙ ከታረመ በኋላ ይጨምሩ።';

  @override
  String get calcTimingMaize =>
      'NPSን በሙሉ በዘር ወቅት ከዘሩ ጎን ሳይነካካ ያስቀምጡ። መካከለኛና ዘግይተው ለሚደርሱ ዝርያዎች፦ የዩሪያውን አንድ ሦስተኛ ከተዘራ ከ20–25 ቀናት፣ ሁለት ሦስተኛውን ደግሞ ከ40–45 ቀናት በኋላ። ዝናብ አጠር አካባቢ ቀድመው ለሚደርሱ ዝርያዎች፦ ግማሹን ከ20–25 ቀናት፣ ግማሹን ከ40–45 ቀናት በኋላ። ዩሪያ ከመጨመርዎ በፊት ያርሙ፤ የሚጨመረውም አፈሩ እርጥበት ሲኖረው ብቻ ነው።';

  @override
  String get calcTimingSorghum =>
      'NPSን በሙሉ በዘር ወቅት ይጨምሩ። አፈሩ እርጥበት ሲኖረው ግማሹን ዩሪያ በዘር ወቅት፣ ግማሹን ደግሞ ከሁለተኛው አረም በኋላ (ከ35–40 ቀናት) ይጨምሩ።';

  @override
  String get calcTimingPulse =>
      'NPSን በሙሉ በዘር ወቅት ይጨምሩ። ጥራጥሬዎች ናይትሮጅንን ራሳቸው ስለሚያመርቱ ብዙውን ጊዜ ዩሪያ አያስፈልጋቸውም።';

  @override
  String calcExtraUreaFabaBean(String amount) {
    return 'ለምነቱ በጣም አነስተኛ በሆነ አፈር ላይ ሰብሉ ደካማ ከሆነ በኩትኳቶ ወቅት (ከበቀለ በአራተኛው ሳምንት ገደማ) $amount ዩሪያ መጨመር ይችላሉ።';
  }

  @override
  String calcExtraUreaHaricotBean(String amount) {
    return 'ለምነቱ በጣም አነስተኛ በሆነና ሕያው ማዳበሪያ (ራይዞቢየም) ባልተጨመረበት ማሳ ላይ ቅጠሎቹ ቢጫ ከሆኑ ከተዘራ ከ15–21 ቀናት በኋላ $amount ዩሪያ ይጨምሩ።';
  }

  @override
  String get calcTimingPulseLowFertility =>
      'ሚኒስቴሩ ይህንን የNPS መጠን የሰጠው ለምነታቸው አነስተኛ ለሆኑ አፈሮች ነው። በሙሉ በዘር ወቅት ይጨምሩ። ጥራጥሬዎች ናይትሮጅንን ራሳቸው ስለሚያመርቱ ብዙውን ጊዜ ዩሪያ አያስፈልጋቸውም።';
}
