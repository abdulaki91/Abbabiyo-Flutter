// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oromo (`om`).
class AppLocalizationsOm extends AppLocalizations {
  AppLocalizationsOm([String locale = 'om']) : super(locale);

  @override
  String get appTagline => 'Gargaaraa qonnaa AI kee';

  @override
  String get navHome => 'Mana';

  @override
  String get navDiagnose => 'Qorannoo';

  @override
  String get navChat => 'Haasaa AI';

  @override
  String get navCommunity => 'Hawaasa';

  @override
  String get navProfile => 'Profaayilii';

  @override
  String get commonRetry => 'Irra deebi\'ii yaali';

  @override
  String get commonCancel => 'Dhiisi';

  @override
  String get commonSave => 'Olkaa\'i';

  @override
  String get commonDelete => 'Haqi';

  @override
  String get commonEdit => 'Gulaali';

  @override
  String get commonConfirm => 'Mirkaneessi';

  @override
  String get commonClose => 'Cufi';

  @override
  String get commonSeeAll => 'Hunda ilaali';

  @override
  String get commonLoading => 'Fe\'amaa jira…';

  @override
  String get commonSearch => 'Barbaadi';

  @override
  String get commonNoResults => 'Bu\'aan hin argamne';

  @override
  String get commonGallery => 'Kuusaa suuraa';

  @override
  String get commonChoosePhoto => 'Suuraa filadhu';

  @override
  String get commonTakePhoto => 'Suuraa kaasi';

  @override
  String get commonRemove => 'Balleessi';

  @override
  String get commonNo => 'Lakki';

  @override
  String get commonCopied => 'Waraabameera';

  @override
  String get commonShowMore => 'Dabalataan agarsiisi';

  @override
  String get commonShowLess => 'Muraasa agarsiisi';

  @override
  String commonUpdatedAt(String time) {
    return '$time haaromfame';
  }

  @override
  String get errorTitle => 'Rakkoon uumameera';

  @override
  String get errorNetwork =>
      'Walqunnamtiin interneetii hin jiru. Walqunnamtii kee mirkaneeffadhuu irra deebi\'ii yaali.';

  @override
  String get errorTimeout =>
      'Gaaffiin yeroo dheeraa fudhate. Maaloo irra deebi\'ii yaali.';

  @override
  String get errorUnauthorized =>
      'Yeroon seenuu kee dhumateera. Maaloo irra deebi\'ii seeni.';

  @override
  String get errorForbidden => 'Kana gochuuf hayyama hin qabdu.';

  @override
  String get errorNotFound => 'Wanti barbaadde hin argamne.';

  @override
  String get errorValidation => 'Maaloo odeeffannoo galchite mirkaneeffadhu.';

  @override
  String get errorInvalidCredentials =>
      'Lakkoofsi bilbilaa ykn jechi darbii sirrii miti.';

  @override
  String get errorPhoneAlreadyRegistered =>
      'Lakkoofsi bilbilaa kun duraan galmaa\'eera. Seenuu yaali.';

  @override
  String get errorCurrentPasswordIncorrect =>
      'Jechi darbii kee ammaa sirrii miti.';

  @override
  String get errorPasswordChangeUnavailable =>
      'Jecha darbii jijjiiruun yeroof hin danda\'amu. Maaloo booda yaali.';

  @override
  String get errorAiQuotaExceeded =>
      'Daangaan itti fayyadama AI guyyaa kanaa dhumateera. Maaloo bori irra deebi\'ii yaali.';

  @override
  String get errorAiRateLimited =>
      'Gaaffiin baay\'ee dha. Maaloo xinnoo eegiitii irra deebi\'ii yaali.';

  @override
  String get errorAiUnavailable =>
      'Tajaajilli AI yeroof hin argamu. Maaloo booda irra deebi\'ii yaali.';

  @override
  String get errorAiFailed =>
      'AI\'n gaaffii kee xumuruu hin dandeenye. Maaloo irra deebi\'ii yaali.';

  @override
  String get errorInvalidImage =>
      'Gosti suuraa kanaa hin deeggaramu. Maaloo suuraa JPG ykn PNG fayyadami.';

  @override
  String get errorImageTooLarge =>
      'Suuraan kun baay\'ee guddaa dha. Maaloo kan MB 10 gadii filadhu.';

  @override
  String get errorFarmCoordinatesMissing =>
      'Qonni kun ammaaf bakka hin qabu. Qonna gulaaliitii bakka isaa dabali.';

  @override
  String get errorLocationPermissionDenied =>
      'Hayyamni bakkaa barbaachisa. Maaloo qindaa\'ina meeshaa kee keessatti hayyami.';

  @override
  String get errorLocationServiceDisabled =>
      'Tajaajilli bakkaa cufameera. Maaloo banii irra deebi\'ii yaali.';

  @override
  String get errorServer =>
      'Sarvarri keenya amma rakkoo qaba. Maaloo booda irra deebi\'ii yaali.';

  @override
  String get errorUnknown =>
      'Wanti tokko dogoggora ta\'eera. Maaloo irra deebi\'ii yaali.';

  @override
  String get validationRequired => 'Iddoon kun barbaachisaa dha';

  @override
  String get validationPhoneInvalid =>
      'Lakkoofsa bilbilaa Itoophiyaa sirrii galchi (fkn. 0912345678)';

  @override
  String get validationPasswordTooShort =>
      'Jechi darbii yoo xiqqaate qubee 6 qabaachuu qaba';

  @override
  String get validationPasswordsDontMatch => 'Jechoonni darbii wal hin siman';

  @override
  String get validationNameTooShort => 'Maaloo maqaa kee guutuu galchi';

  @override
  String validationTooLong(int max) {
    return 'Qubee $max caaluu hin qabu';
  }

  @override
  String get validationInvalidNumber => 'Lakkoofsa sirrii galchi';

  @override
  String validationOutOfRange(String min, String max) {
    return '$min fi $max gidduu ta\'uu qaba';
  }

  @override
  String get timeJustNow => 'Amma';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'daqiiqaa $count dura',
      one: 'daqiiqaa 1 dura',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sa\'aatii $count dura',
      one: 'sa\'aatii 1 dura',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Kaleessa';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'guyyaa $count dura',
      one: 'guyyaa 1 dura',
    );
    return '$_temp0';
  }

  @override
  String get timeToday => 'Har\'a';

  @override
  String get timeTomorrow => 'Boru';

  @override
  String get seasonBega => 'Bona (waqtii goggogaa)';

  @override
  String get seasonBelg => 'Arfaasaa (roobni gabaabaa)';

  @override
  String get seasonKiremt => 'Ganna (roobni guddaa)';

  @override
  String get seasonMeher => 'Birraa (yeroo sassaabbii)';

  @override
  String get seasonCurrent => 'Waqtii ammaa';

  @override
  String get farmsTitle => 'Iddoowwan qonnaa koo';

  @override
  String get farmsAdd => 'Qonna dabali';

  @override
  String get farmsAddTitle => 'Iddoo qonnaa dabali';

  @override
  String get farmsEditTitle => 'Iddoo qonnaa gulaali';

  @override
  String get farmsEmptyTitle => 'Hanga ammaatti iddoon qonnaa hin jiru';

  @override
  String get farmsEmptyMessage =>
      'Haala qilleensaa naannoo fi gorsa qonnaa argachuuf iddoo qonnaa kee dabali.';

  @override
  String get farmsActiveHint =>
      'Qonni kee ammaa haala qilleensaa fi gorsa AI\'f itti fayyadama.';

  @override
  String get farmsActiveBadge => 'Qonna ammaa';

  @override
  String get farmsSetActive => 'Kan ammaa godhi';

  @override
  String farmsActiveChanged(String name) {
    return '$name amma qonna kee kan ammaa ti';
  }

  @override
  String get farmsDeleteTitle => 'Qonna kana haquu?';

  @override
  String farmsDeleteMessage(String name) {
    return '$name qonnaawwan kee keessaa ni haqama.';
  }

  @override
  String get farmsDeleted => 'Qonni haqameera';

  @override
  String get farmsSaved => 'Qonni olkaa\'ameera';

  @override
  String get farmsNameLabel => 'Maqaa qonnaa';

  @override
  String get farmsNameHint => 'Fkn. Maasii boqqolloo laga bira jiru';

  @override
  String get farmsLocationSection => 'Bakka qonnaa';

  @override
  String get farmsLocationSectionHint =>
      'Sirriitti argachuuf qonna kee irra dhaabadhuu bakka amma jirtu fayyadami.';

  @override
  String get farmsUseCurrentLocation => 'Bakka ani amma jiru fayyadami';

  @override
  String get farmsLocationFound => 'Bakki argameera';

  @override
  String get farmsManualEntry => 'Ykn koordineetii harkaan galchi';

  @override
  String get farmsLatitude => 'Laatiitiyuudii';

  @override
  String get farmsLongitude => 'Longitiyuudii';

  @override
  String get farmsCoordinatesHelper =>
      'Itoophiyaa keessatti laatiitiyuudiin gara 3 hanga 15, longitiyuudiin immoo gara 33 hanga 48 ti.';

  @override
  String get farmsSave => 'Qonna olkaa\'i';

  @override
  String get farmsNotFound => 'Qonni kun hin jiru.';

  @override
  String farmsAddedOn(String date) {
    return '$date dabalame';
  }

  @override
  String get farmsOpenOnMapTooltip => 'Filannoowwan qonnaa';

  @override
  String get weatherTitle => 'Haala qilleensaa';

  @override
  String get weatherClear => 'Samii qulqulluu';

  @override
  String get weatherMainlyClear => 'Baay\'inaan qulqulluu';

  @override
  String get weatherPartlyCloudy => 'Duumessa gartokkee';

  @override
  String get weatherOvercast => 'Duumessaan uwwifame';

  @override
  String get weatherFog => 'Hurrii';

  @override
  String get weatherDrizzle => 'Rooba xixiqqaa';

  @override
  String get weatherFreezingDrizzle => 'Rooba xixiqqaa qorraa';

  @override
  String get weatherRain => 'Rooba';

  @override
  String get weatherFreezingRain => 'Rooba qorraa';

  @override
  String get weatherSnow => 'Cabbii';

  @override
  String get weatherRainShowers => 'Rooba yeroo gabaabaa';

  @override
  String get weatherSnowShowers => 'Cabbii yeroo gabaabaa';

  @override
  String get weatherThunderstorm => 'Bakakkaa fi rooba';

  @override
  String get weatherThunderstormHail => 'Bakakkaa fi cabbii';

  @override
  String get weatherUnknown => 'Hin beekamu';

  @override
  String weatherFeelsLike(String temperature) {
    return 'Akka $temperature itti dhaga\'ama';
  }

  @override
  String weatherHighLow(String high, String low) {
    return 'Ol $high · Gad $low';
  }

  @override
  String get weatherHumidity => 'Jiidhina';

  @override
  String get weatherWind => 'Qilleensa';

  @override
  String get weatherRainfall => 'Hamma roobaa';

  @override
  String get weatherRainChance => 'Carraa roobaa';

  @override
  String get weatherNow => 'Amma';

  @override
  String get weatherNext24Hours => 'Sa\'aatii 24 itti aanan';

  @override
  String weatherDailyForecast(int days) {
    return 'Tilmaama guyyaa $days';
  }

  @override
  String weatherWindSpeed(String speed) {
    return '$speed km/h';
  }

  @override
  String weatherMillimeters(String amount) {
    return '$amount mm';
  }

  @override
  String get weatherNoFarmTitle => 'Haala qilleensaa arguuf qonna kee dabali';

  @override
  String get weatherNoFarmMessage =>
      'Tilmaama bakka qonnaa kee sirrii sanaaf agarsiisna.';

  @override
  String get weatherAddFarm => 'Qonna dabali';

  @override
  String get weatherManageFarms => 'Qonnaawwan bulchi';

  @override
  String get weatherSeasonTipBega =>
      'Waqtii goggogaa: jallisii karoorfadhu, lafa qopheessi, midhaan kuufame ilbiisota irraa eegi.';

  @override
  String get weatherSeasonTipBelg =>
      'Roobni gabaabaan: midhaan jalqabaa facaasuu fi xaa\'oo itti naquuf yeroo gaarii dha.';

  @override
  String get weatherSeasonTipKiremt =>
      'Roobni guddaan: bishaan dhaabbachuu, aramaa fi dhukkuboota fangasii hordofi.';

  @override
  String get weatherSeasonTipMeher =>
      'Yeroo sassaabbii: guyyaa goggogaa sassaabiitii midhaan osoo hin kuusin dura sirriitti goggogsi.';

  @override
  String get weatherAlertHeavyRainTitle => 'Roobni cimaan ni eegama';

  @override
  String weatherAlertHeavyRainBody(String amount, String day, String farm) {
    return '$day $farm irratti rooba $amount mm tilmaamameera. Ba\'iinsa bishaanii mirkaneeffadhuu biifuu turi.';
  }

  @override
  String get weatherAlertHeatTitle => 'Guyyoonni baay\'ee ho\'aa ni dhufu';

  @override
  String weatherAlertHeatBody(String temperature, String day, String farm) {
    return '$day $farm irratti hanga $temperature ni ga\'a. Ganama obaasi, biqiltuu xixiqqaa eegi.';
  }

  @override
  String get weatherAlertFrostTitle => 'Sodaa dhaamocha';

  @override
  String weatherAlertFrostBody(String temperature, String day, String farm) {
    return '$day $farm irratti ho\'i hanga $temperature gadi bu\'uu danda\'a. Halkan midhaan qorraaf saaxilamaa ta\'e eegi.';
  }

  @override
  String get weatherAlertWindTitle => 'Qilleensa cimaa';

  @override
  String weatherAlertWindBody(String speed, String day, String farm) {
    return '$day $farm irratti qilleensi hanga $speed km/h ni bubbisa. Biifuu dhiisi, gaaddisa jabeessi.';
  }

  @override
  String get weatherOpenDetails => 'Bal\'ina haala qilleensaa bani';

  @override
  String get diagnosisTitle => 'Ogeessa fayyaa midhaanii';

  @override
  String get diagnosisSubtitle => 'Dhukkuba midhaanii suuraa irraa adda baasi';

  @override
  String get diagnosisSupportedCrops =>
      'Ammaaf baala boqqolloo qofa deeggara. Bu\'aan amanamaa kan ta\'u suuraa baala tokkoo ifaa qofaaf.';

  @override
  String get diagnosisPickTitle => 'Baala miidhame suuraa kaasi';

  @override
  String get diagnosisPickMessage =>
      'Ifa guyyaatiin suuraa dhiyoo ifaa kaasi, ykn kuusaa suuraa kee keessaa filadhu.';

  @override
  String get diagnosisRetake => 'Irra deebi\'ii kaasi';

  @override
  String get diagnosisAnalyze => 'Suuraa qoradhu';

  @override
  String get diagnosisAnalyzingTitle => 'Midhaan kee qorachaa jira…';

  @override
  String get diagnosisStepUploading => 'Suuraa ergaa jira';

  @override
  String get diagnosisStepDetecting => 'Dhukkuba adda baasaa jira';

  @override
  String get diagnosisStepAdvice => 'Gorsa yaalaa qopheessaa jira';

  @override
  String get diagnosisFailed => 'Qorannoon hin milkoofne';

  @override
  String get diagnosisTipsTitle => 'Gorsa suuraa gaariif';

  @override
  String get diagnosisTipLight =>
      'Ifa guyyaa gaarii fayyadami, gaaddisa cimaa irraa fagaadhu';

  @override
  String get diagnosisTipCloseUp => 'Baalli miidhame tokko suuraa haa guutu';

  @override
  String get diagnosisTipFocus => 'Suuraan akka ifu bilbila hin sochoosin';

  @override
  String get diagnosisTipSymptoms =>
      'Tuqaalee, madaa ykn jijjiirama halluu ifatti agarsiisi';

  @override
  String get diagnosisHistoryTitle => 'Seenaa qorannoo';

  @override
  String get diagnosisRecent => 'Qorannoowwan dhiyoo';

  @override
  String get diagnosisHistoryEmptyTitle => 'Hanga ammaatti qorannoon hin jiru';

  @override
  String get diagnosisHistoryEmptyMessage =>
      'Qorannoon midhaan keetii asitti mul\'ata.';

  @override
  String get diagnosisStart => 'Midhaan qoradhu';

  @override
  String get diagnosisClearHistory => 'Seenaa haqi';

  @override
  String get diagnosisClearHistoryConfirm =>
      'Qorannoowwan kuufaman hunda haquu?';

  @override
  String get diagnosisDeleteConfirm => 'Qorannoo kana haquu?';

  @override
  String get diagnosisDeleted => 'Qorannoon haqameera';

  @override
  String get diagnosisHealthyTitle => 'Midhaan kee fayyaa qabeessa fakkaata';

  @override
  String get diagnosisDiseaseDetected => 'Dhukkubni argameera';

  @override
  String get diagnosisConfidence => 'Sadarkaa amanamummaa';

  @override
  String get diagnosisLowConfidence =>
      'Amanamummaan gadi aanaa dha. Mirkaneessuuf suuraa baala miidhame tokkoo ifaa irra deebi\'ii kaasi.';

  @override
  String get diagnosisAbout => 'Waa\'ee dhukkuba kanaa';

  @override
  String get diagnosisAboutHealthy => 'Waa\'ee midhaan keetii';

  @override
  String get diagnosisTreatments => 'Yaalaalee gorfaman';

  @override
  String get diagnosisNoTreatmentHealthy =>
      'Yaalli hin barbaachisu. Midhaan kee hordofuu itti fufi.';

  @override
  String get diagnosisNoTreatment =>
      'Qorichi tokkollee hin gorfamne. Gargaaraa AI ykn ogeessa misooma qonnaa gaafadhu.';

  @override
  String get diagnosisAdvice => 'Ittisaa fi gorsa qonnaa';

  @override
  String get diagnosisSafetyNotice =>
      'Yeroo hunda asxaa oomishaa dubbisiitii meeshaa eegumsaa uffadhu. Yaalaalee ogeessa misooma qonnaa ykn daldalaa galtee qonnaa hayyama qabu waliin mirkaneeffadhu.';

  @override
  String get diagnosisAskAi => 'Waa\'ee kanaa AI gaafadhu';

  @override
  String diagnosisAskAiPrompt(String crop, String disease) {
    return '$crop koo $disease qaba. Akkamitti yaaluu fi akka hin babal\'anne dhorkuu danda\'a?';
  }

  @override
  String diagnosisAskAiHealthyPrompt(String crop) {
    return '$crop koo fayyaa qabeessa fakkaata. Waqtii kana akka fayyaa qabeessa ta\'ee turuuf maal gochuu qaba?';
  }

  @override
  String get diagnosisDiagnoseAnother => 'Midhaan biraa qoradhu';

  @override
  String get diagnosisNotFound => 'Qorannoon kun hin argamne.';

  @override
  String get diagnosisCropMaize => 'Boqqolloo';

  @override
  String get diagnosisHealthy => 'Fayyaa qabeessa';

  @override
  String get diagnosisCommonRust => 'Daamee boqqolloo';

  @override
  String get diagnosisGrayLeafSpot => 'Tuqaa baalaa daalachaa';

  @override
  String get diagnosisNorthernLeafBlight => 'Gogiinsa baalaa kaabaa';

  @override
  String get diagnosisCameraError =>
      'Kaameraa ykn kuusaa suuraa banuun hin danda\'amne. Maaloo hayyama appichaa mirkaneeffadhu.';

  @override
  String get diagnosisPhotoSemantic => 'Suuraa midhaan qorameeti';

  @override
  String get treatmentsTitle => 'Yaalaalee';

  @override
  String get treatmentsEmptyTitle => 'Hanga ammaatti karoorri yaalaa hin jiru';

  @override
  String get treatmentsEmptyMessage =>
      'Qorichaa fi gorsa gorfame argachuuf midhaan qoradhu.';

  @override
  String get treatmentsSafetyTitle =>
      'Qoricha farra ilbiisaa of eeggannoon fayyadami';

  @override
  String get treatmentsSafetySummary =>
      'Uffata eegumsaa uffadhu, hamma asxaa irratti ibsame hordofi, keemikaalota daa\'imman, horii fi bishaan irraa fageessi.';

  @override
  String treatmentsMedicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Qoricha $count',
      one: 'Qoricha 1',
    );
    return '$_temp0';
  }

  @override
  String get treatmentsHowToUse => 'Akkaataa itti fayyadamaa';

  @override
  String get treatmentsNoInstructions =>
      'Hammi qorichaa hin kennamne. Qajeelfama asxaa oomishaa irra jiru hordofi.';

  @override
  String get treatmentsRelatedDisease => 'Dhukkuba walqabatu';

  @override
  String get treatmentsAdvice => 'Gorsa qonnaa';

  @override
  String get treatmentsWarnings => 'Akeekkachiisa nageenyaa';

  @override
  String get treatmentsWarningPpe =>
      'Yeroo qoricha maktuu fi biiftu gaawantii, maaskii fi uffata harka dheeraa uffadhu.';

  @override
  String get treatmentsWarningLabel =>
      'Hammaa fi yeroo asxaa oomishaa irratti ibsame hordofi. Kan gorfame caalaa gonkumaa hin fayyadamin.';

  @override
  String get treatmentsWarningHarvest =>
      'Osoo hin galfatin ykn horii hin bobbaasin dura yeroo eegumsaa kabaji.';

  @override
  String get treatmentsWarningChildren =>
      'Keemikaalota daa\'imman, horii fi nyaata irraa fageessiitii iddoo cufamaa keessa kaa\'i.';

  @override
  String get treatmentsWarningWater =>
      'Boolla bishaanii, laga ykn haroo bira hin biifin, meeshaa biifuus achitti hin dhiqin.';

  @override
  String get treatmentsWarningWind =>
      'Qilleensa cimaa keessatti ykn osoo roobni hin roobin dura hin biifin.';

  @override
  String get treatmentsWarningExpert =>
      'Oomisha kana ogeessa misooma qonnaa ykn daldalaa galtee hayyama qabu waliin mirkaneeffadhu.';

  @override
  String get treatmentsAiNotice =>
      'Odeeffannoon hammaa gargaaraa AI irraa waan dhufeef guutuu dhiisuu danda\'a. Yeroo hunda asxaa oomishaa ilaali.';

  @override
  String get treatmentsAskAi => 'Waa\'ee qoricha kanaa AI gaafadhu';

  @override
  String treatmentsAskAiPrompt(String medicine, String disease) {
    return '$medicine $disease irratti akkamitti nageenyaan fayyadamuu danda\'a? Hammi fi yeroon biifuu gorfamu maali?';
  }

  @override
  String get treatmentsNotFound => 'Yaalli kun hin argamne.';

  @override
  String treatmentsFor(String disease) {
    return '$disease\'f';
  }

  @override
  String get chatTitle => 'AbbAbiyo AI';

  @override
  String get chatSubtitle => 'Gargaaraa qonnaa kee';

  @override
  String get chatGreetingTitle =>
      'Har\'a qonna kee akkamitti si gargaaruu danda\'a?';

  @override
  String get chatGreetingMessage =>
      'Waa\'ee midhaanii, ilbiisotaa, dhukkubaa, biyyoo, haala qilleensaa ykn horii afaan keetiin gaafadhu.';

  @override
  String get chatSuggestionArmyworm =>
      'Raammoo boqqolloo (fall armyworm) akkamitti to\'achuu danda\'a?';

  @override
  String get chatSuggestionTeff => 'Xaafii facaasuuf yeroon gaariin yoomi?';

  @override
  String get chatSuggestionFertilizer =>
      'Qamadiin hektaara tokkotti xaa\'oo hammam barbaada?';

  @override
  String get chatSuggestionCoffee =>
      'Dhukkuba firii bunaa akkamitti ittisuu danda\'a?';

  @override
  String get chatSuggestionSoil =>
      'Gabbina biyyoo koo karaa uumamaa akkamitti fooyyessuu danda\'a?';

  @override
  String get chatSuggestionStorage =>
      'Erga galfadhee booda midhaan akkamitti nageenyaan kuusa?';

  @override
  String get chatInputHint => 'Gaaffii qonnaa gaafadhu…';

  @override
  String get chatSend => 'Ergi';

  @override
  String get chatTyping => 'AbbAbiyo barreessaa jira…';

  @override
  String get chatNotSent => 'Hin ergamne';

  @override
  String get chatCopy => 'Waraabi';

  @override
  String get chatDisclaimer =>
      'Deebiin AI dogoggora ta\'uu danda\'a. Murtee barbaachisaa ogeessa misooma qonnaa naannoo kee waliin mirkaneeffadhu.';

  @override
  String get chatNewChat => 'Haasaa haaraa';

  @override
  String get chatHistoryTitle => 'Seenaa haasaa';

  @override
  String get chatHistoryEmptyTitle => 'Hanga ammaatti haasaan hin jiru';

  @override
  String get chatHistoryEmptyMessage =>
      'Gaaffiiwwan ati AbbAbiyo AI gaafatte asitti kuufamu.';

  @override
  String get chatStartChat => 'Haasaa jalqabi';

  @override
  String get chatDeleteConversation => 'Haasaa kana haquu?';

  @override
  String get chatConversationDeleted => 'Haasaan haqameera';

  @override
  String get chatClearAll => 'Hunda haqi';

  @override
  String get chatClearAllConfirm => 'Haasaawwan hunda haquu?';

  @override
  String chatMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ergaa $count',
      one: 'Ergaa 1',
    );
    return '$_temp0';
  }

  @override
  String get chatYou => 'Ati';

  @override
  String get communityTitle => 'Hawaasa';

  @override
  String get communityMyPosts => 'Maxxansaalee koo';

  @override
  String get communityNewPost => 'Maxxansa haaraa';

  @override
  String get communityComposerPrompt => 'Qonnaan bultoota biroof waa qoodi…';

  @override
  String get communityEmptyTitle => 'Hanga ammaatti maxxansi hin jiru';

  @override
  String get communityEmptyMessage =>
      'Gaaffii ykn gorsa qooduudhaan kan jalqabaa ta\'i.';

  @override
  String get communityLike => 'Jaalladhu';

  @override
  String get communityUnlike => 'Jaalala kaasi';

  @override
  String communityLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jaalala $count',
      one: 'Jaalala 1',
      zero: 'Jaalalli hin jiru',
    );
    return '$_temp0';
  }

  @override
  String communityComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yaada $count',
      one: 'Yaada 1',
      zero: 'Yaadni hin jiru',
    );
    return '$_temp0';
  }

  @override
  String get communityComment => 'Yaada';

  @override
  String get communityCommentsTitle => 'Yaadota';

  @override
  String get communityNoComments =>
      'Hanga ammaatti yaadni hin jiru. Kan jalqabaa ta\'ii yaada kenni!';

  @override
  String get communityWriteComment => 'Yaada barreessi…';

  @override
  String get communitySendComment => 'Yaada ergi';

  @override
  String get communityEditComment => 'Yaada gulaali';

  @override
  String get communityDeleteComment => 'Yaada kana haquu?';

  @override
  String get communityCommentDeleted => 'Yaadni haqameera';

  @override
  String get communityCommentPosted => 'Yaadni maxxanfameera';

  @override
  String get communityEditPost => 'Maxxansa gulaali';

  @override
  String get communityDeletePost => 'Maxxansa haqi';

  @override
  String get communityDeletePostConfirm =>
      'Maxxansa kana haquu? Yaadonni isaas ni haqamu.';

  @override
  String get communityPostDeleted => 'Maxxansi haqameera';

  @override
  String get communityPostPublished => 'Maxxansi maxxanfameera';

  @override
  String get communityPostUpdated => 'Maxxansi haaromfameera';

  @override
  String get communityPublish => 'Maxxansi';

  @override
  String get communityTextHint => 'Maal qooduu ykn gaafachuu barbaadda?';

  @override
  String get communityAddPhoto => 'Suuraa dabali';

  @override
  String get communityReplacePhoto => 'Suuraa jijjiiri';

  @override
  String get communityPhotoReplaceNote =>
      'Suuraan ammaa jijjiiramuu danda\'a malee haqamuu hin danda\'u.';

  @override
  String get communityDiscardTitle => 'Jijjiirama kee dhiisuu?';

  @override
  String get communityDiscard => 'Dhiisi';

  @override
  String communityUploading(String percent) {
    return 'Ol fe\'amaa jira… $percent';
  }

  @override
  String get communityPostNotFound => 'Maxxansi kun hin argamu.';

  @override
  String get communityMyPostsEmptyTitle => 'Hanga ammaatti hin maxxansine';

  @override
  String get communityMyPostsEmptyMessage =>
      'Muuxannoo kee qoodi, gaaffii gaafadhu ykn qonnaan bulaa biraa gargaari.';

  @override
  String get communityWriteFirstPost => 'Maxxansa kee jalqabaa barreessi';

  @override
  String get communityPostOptions => 'Filannoowwan maxxansaa';

  @override
  String get communityCommentOptions => 'Filannoowwan yaadaa';

  @override
  String get communityLoadMoreError =>
      'Maxxansaalee dabalataa fe\'uun hin danda\'amne.';

  @override
  String get communityEdited => 'Gulaalameera';

  @override
  String communityPhotoSemantic(String name) {
    return 'Suuraa $name\'n qoodame';
  }

  @override
  String get authWelcomeTitle => 'Qonni ogummaa asii jalqaba';

  @override
  String get authWelcomeSubtitle =>
      'Gorsa AI qonnaan bultoota Itoophiyaaf, afaan keetiin.';

  @override
  String get authBenefitDiagnose =>
      'Dhukkuba midhaanii suuraa irraa adda baasi';

  @override
  String get authBenefitAssistant =>
      'Gargaaraa qonnaa AI waan kamiyyuu gaafadhu';

  @override
  String get authBenefitWeather => 'Haala qilleensaa naannoo fi gorsa qonnaa';

  @override
  String get authChooseLanguage => 'Afaan kee filadhu';

  @override
  String get authCreateAccount => 'Akkaawuntii uumi';

  @override
  String get authHaveAccount => 'Akkaawuntii qaba';

  @override
  String get authLoginTitle => 'Baga nagaan deebitan';

  @override
  String get authLoginSubtitle => 'Lakkoofsa bilbila keetiin seeni';

  @override
  String get authPhoneLabel => 'Lakkoofsa bilbilaa';

  @override
  String get authPasswordLabel => 'Jecha darbii';

  @override
  String get authShowPassword => 'Jecha darbii agarsiisi';

  @override
  String get authHidePassword => 'Jecha darbii dhoksi';

  @override
  String get authForgotPassword => 'Jecha darbii irraanfattee?';

  @override
  String get authLoginButton => 'Seeni';

  @override
  String get authNoAccount => 'Akkaawuntii hin qabduu?';

  @override
  String get authRegisterLink => 'Uumi';

  @override
  String get authAccountDeleted => 'Akkaawuntiin kee haqameera.';

  @override
  String get authLanguageMenu => 'Afaan jijjiiri';

  @override
  String get authRegisterTitle => 'Akkaawuntii kee uumi';

  @override
  String get authRegisterSubtitle => 'Daqiiqaa tokko gadi fudhata.';

  @override
  String get authFullNameLabel => 'Maqaa guutuu';

  @override
  String get authFullNameHint => 'Fkn. Caaltuu Gammachuu';

  @override
  String get authConfirmPasswordLabel => 'Jecha darbii mirkaneessi';

  @override
  String get authAccountSection => 'Bal\'ina akkaawuntii';

  @override
  String get authLocationSection => 'Eessatti qotatta?';

  @override
  String get authRegion => 'Naannoo';

  @override
  String get authZone => 'Godina';

  @override
  String get authWoreda => 'Aanaa';

  @override
  String get authSelectRegion => 'Naannoo kee filadhu';

  @override
  String get authSelectZone => 'Godina kee filadhu';

  @override
  String get authSelectWoreda => 'Aanaa kee filadhu';

  @override
  String get authSelectRegionFirst => 'Dura naannoo filadhu';

  @override
  String get authSelectZoneFirst => 'Dura godina filadhu';

  @override
  String get authTerms =>
      'AbbAbiyo gorsa kenna malee wabii hin kennu. Murtee barbaachisaa yeroo hunda ogeessa naannoo waliin mirkaneeffadhu.';

  @override
  String get authHaveAccountQuestion => 'Akkaawuntii qabdaa?';

  @override
  String get authLoginLink => 'Seeni';

  @override
  String get authForgotTitle => 'Jecha darbii kee haaromsi';

  @override
  String get authForgotSubtitle =>
      'Lakkoofsa bilbila kee galchi; koodii lakkoofsa 6 siif ergina.';

  @override
  String get authSendCode => 'Koodii ergi';

  @override
  String get authCodeSent => 'Koodiin ergameera';

  @override
  String get authResetTitle => 'Koodii galchi';

  @override
  String authResetSubtitle(String phone) {
    return 'Gara $phone\'tti koodii lakkoofsa 6 qabu ergineerra.';
  }

  @override
  String get authCodeLabel => 'Koodii lakkoofsa 6';

  @override
  String get authCodeInvalid => 'Koodii lakkoofsa 6 galchi';

  @override
  String get authNewPasswordLabel => 'Jecha darbii haaraa';

  @override
  String get authResetButton => 'Jecha darbii haaromsi';

  @override
  String get authResetSuccess =>
      'Jechi darbii kee haaromfameera. Maaloo seeni.';

  @override
  String get authGoToLogin => 'Gara seensaatti deebi\'i';

  @override
  String get settingsTitle => 'Qindaa\'ina';

  @override
  String get settingsLanguage => 'Afaan';

  @override
  String get settingsAppearance => 'Bifa';

  @override
  String get settingsThemeSystem => 'Akka sirnaa';

  @override
  String get settingsThemeLight => 'Ifaa';

  @override
  String get settingsThemeDark => 'Dukkana';

  @override
  String get settingsCalendar => 'Dhaha guyyaa';

  @override
  String get settingsCalendarAuto => 'Ofumaan';

  @override
  String get settingsCalendarAutoHint =>
      'Afaan Oromoo fi Amaariffaaf dhaha Itoophiyaa, Ingiliffaaf kan Awurooppaa';

  @override
  String get settingsCalendarEthiopian => 'Kan Itoophiyaa';

  @override
  String get settingsCalendarGregorian => 'Kan Awurooppaa';

  @override
  String settingsCalendarExample(String date) {
    return 'Har\'a: $date';
  }

  @override
  String get settingsNotifications => 'Beeksisa';

  @override
  String get settingsWeatherAlerts => 'Akeekkachiisa haala qilleensaa';

  @override
  String get settingsWeatherAlertsHint =>
      'Akeekkachiisa rooba cimaa, ho\'aa, dhaamochaa fi qilleensaa qonna keetiif';

  @override
  String get settingsAbout => 'Waa\'ee appichaa';

  @override
  String get settingsAboutText =>
      'AbbAbiyo qonnaan bultoota Itoophiyaa dhukkuba midhaanii akka adda baasan, gorsa qonnaa AI akka argatanii fi haala qilleensaa irratti hundaa\'anii akka karoorfatan gargaara.';

  @override
  String settingsVersion(String version) {
    return 'Fooyya\'iinsa $version';
  }

  @override
  String get settingsDataSource => 'Madda odeeffannoo';

  @override
  String get settingsPrivacyPolicy => 'Imaammata iccitii';

  @override
  String settingsLinkFailed(String url) {
    return 'Fuulicha banuun hin danda\'amne. Brawuzarii kee irratti $url bani.';
  }

  @override
  String get settingsLogout => 'Ba\'i';

  @override
  String get settingsLogoutConfirm => 'AbbAbiyo keessaa ba\'uu?';

  @override
  String get profileEdit => 'Profaayilii gulaali';

  @override
  String get profileChangePhoto => 'Suuraa jijjiiri';

  @override
  String get profilePhoneReadOnly =>
      'Lakkoofsi bilbila keetii jijjiiramuu hin danda\'u.';

  @override
  String get profileSaved => 'Profaayiliin haaromfameera';

  @override
  String get profileStatFarms => 'Qonnaawwan';

  @override
  String get profileStatDiagnoses => 'Qorannoowwan';

  @override
  String get profileStatPosts => 'Maxxansaalee';

  @override
  String get profileAccountSection => 'Akkaawuntii';

  @override
  String get profileFarmingSection => 'Qonna koo';

  @override
  String get profilePreferencesSection => 'Filannoowwan';

  @override
  String get profileChangePassword => 'Jecha darbii jijjiiri';

  @override
  String get profileDeleteAccount => 'Akkaawuntii haqi';

  @override
  String get profileDeleteAccountTitle => 'Akkaawuntii kee haquu?';

  @override
  String get profileDeleteAccountMessage =>
      'Kun akkaawuntii kee, maxxansaalee, yaadotaa fi qonnaawwan kee bara baraan haqa. Kana booda deebisuun hin danda\'amu.';

  @override
  String get profileCurrentPassword => 'Jecha darbii ammaa';

  @override
  String get profilePasswordChanged => 'Jechi darbii jijjiirameera';

  @override
  String get profileChangePasswordHint =>
      'Qubee yoo xiqqaate 6 kan tilmaamuun ulfaatu fayyadami.';

  @override
  String profileMemberSince(String date) {
    return 'Miseensa $date irraa kaasee';
  }

  @override
  String get profileSaveChanges => 'Jijjiirama olkaa\'i';

  @override
  String get notificationsTitle => 'Beeksisa';

  @override
  String get notificationsMarkAllRead =>
      'Hunda akka dubbifameetti mallatteessi';

  @override
  String get notificationsClearAll => 'Hunda haqi';

  @override
  String get notificationsClearConfirm => 'Beeksisa hunda haquu?';

  @override
  String get notificationsEmptyTitle => 'Hunda ilaalteetta';

  @override
  String get notificationsEmptyMessage =>
      'Akeekkachiisni haala qilleensaa, bu\'aan qorannoo fi sochiin maxxansaalee kee irratti asitti mul\'atu.';

  @override
  String get notificationsEarlier => 'Kanaan dura';

  @override
  String get notificationsUnread => 'Kan hin dubbifamne';

  @override
  String get notificationsDeleted => 'Beeksisni haqameera';

  @override
  String get notificationsMoreOptions => 'Filannoowwan dabalataa';

  @override
  String get notificationsWelcomeTitle => 'Baga gara AbbAbiyo dhuftan!';

  @override
  String get notificationsWelcomeBody =>
      'Akeekkachiisa haala qilleensaa argachuuf qonna kee dabali, ykn gorsa yaalaa argachuuf suuraa biqiltuu dhukkubsatee kaasi.';

  @override
  String get notificationsDiagnosisTitle => 'Bu\'aan qorannoo qophaa\'eera';

  @override
  String notificationsDiagnosisBody(
    String disease,
    String crop,
    String percent,
  ) {
    return '$disease $crop irratti · amanamummaa $percent';
  }

  @override
  String notificationsDiagnosisHealthyBody(String crop, String percent) {
    return '${crop}n kee fayyaa qabeessa fakkaata · amanamummaa $percent';
  }

  @override
  String get notificationsCommunityTitle =>
      'Maxxansa kee irratti sochii haaraa';

  @override
  String notificationsNewComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yaada haaraa $count',
      one: 'Yaada haaraa 1',
    );
    return '$_temp0';
  }

  @override
  String notificationsNewLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jaalala haaraa $count',
      one: 'Jaalala haaraa 1',
    );
    return '$_temp0';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'Akkam bulte, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Akkam oolte, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Akkam galgalte, $name';
  }

  @override
  String get homeSubtitle => 'Kunoo waan qonna kee irratti ta\'aa jiru';

  @override
  String get homeQuickActions => 'Gochaalee saffisaa';

  @override
  String get homeActionDiagnose => 'Midhaan qoradhu';

  @override
  String get homeActionAskAi => 'AI gaafadhu';

  @override
  String get homeRecommendations => 'Gorsa qonnaa';

  @override
  String homeRecommendationsFor(String farm) {
    return '$farm\'f';
  }

  @override
  String get homeRecommendationsLoading =>
      'Qonna keetiif gorsa qopheessaa jira. Sekondii muraasa fudhachuu danda\'a…';

  @override
  String get homeRecommendationsNoFarm =>
      'Gorsa waqtii fi haala qilleensaa naannoo keetii irratti hundaa\'e argachuuf qonna kee dabali.';

  @override
  String get homeRecommendationsEmpty =>
      'Ammaaf gorsi hin jiru. Booda haaromsuuf gadi harkisi.';

  @override
  String get homeAiGenerated => 'AI\'n qophaa\'e';

  @override
  String get homeRecentActivity => 'Sochii dhiyoo';

  @override
  String get homeRecentEmptyTitle => 'Hanga ammaatti sochiin hin jiru';

  @override
  String get homeRecentEmptyMessage =>
      'Qorannoon, gaaffiin fi maxxansaaleen kee asitti mul\'atu.';

  @override
  String get homeActivityDiagnosis => 'Qorannoo midhaanii';

  @override
  String get homeActivityChat => 'Haasaa AI';

  @override
  String get homeActivityPost => 'Maxxansa kee';

  @override
  String get errorResetCodeInvalid =>
      'Koodiin kun dogoggora ykn yeroon isaa darbeera. Ergaa SMS ilaali ykn koodii haaraa gaafadhu.';

  @override
  String get errorTooManyRequests =>
      'Yaaliin baay\'ee taasifameera. Maaloo daqiiqaa tokko eegiitii irra deebi\'ii yaali.';

  @override
  String get errorSmsFailed =>
      'Ergaa SMS amma erguu hin dandeenye. Maaloo booda irra deebi\'ii yaali.';

  @override
  String get authResendCode => 'Koodii irra deebi\'ii ergi';

  @override
  String authResendCodeIn(int seconds) {
    return 'Irra deebi\'ii erguuf sekondii $seconds eegi';
  }

  @override
  String get settingsTermsOfUse => 'Haalota itti fayyadamaa';

  @override
  String legalAgreement(String terms, String privacy) {
    return 'Herrega uumuudhaan $terms fi $privacy ni fudhatta.';
  }

  @override
  String get updateRequiredTitle => 'Haaromsuun barbaachisaadha';

  @override
  String get updateRequiredMessage =>
      'Fooyya\'iinsi AbbAbiyo kun deeggarsa hin qabu. Itti fayyadamuu itti fufuuf appicha haaromsi.';

  @override
  String get updateAvailable => 'Fooyya\'iinsi haaraan AbbAbiyo jira.';

  @override
  String get updateNow => 'Haaromsi';

  @override
  String get errorCommunityBanned =>
      'Seera cabsuu keetiin hawaasa keessatti barreeffama maxxansuu ykn yaada kennuu hin dandeessu. Dogoggora jettee yoo yaadde deeggarsa qunnami.';

  @override
  String get moderationReportPost => 'Barreeffama gabaasi';

  @override
  String get moderationReportComment => 'Yaada gabaasi';

  @override
  String get moderationReportUser => 'Fayyadamaa gabaasi';

  @override
  String get moderationReportQuestion => 'Maaliif gabaasta?';

  @override
  String get moderationReasonSpam => 'Ergaa hin barbaachisne ykn gowwoomsa';

  @override
  String get moderationReasonAbuse => 'Dararaa ykn jibbaa';

  @override
  String get moderationReasonMisinformation => 'Gorsa sobaa ykn balaa qabu';

  @override
  String get moderationReasonInappropriate =>
      'Qabiyyee saalqunnamtii ykn hookkaraa';

  @override
  String get moderationReasonOther => 'Kan biraa';

  @override
  String get moderationReportDetailsHint => 'Ibsa dabali (filannoo)';

  @override
  String get moderationReportSubmit => 'Gabaasa ergi';

  @override
  String get moderationReportSent => 'Galatoomi. Gabaasa kana ni ilaalla.';

  @override
  String get moderationBlock => 'Dhorki';

  @override
  String moderationBlockUser(String name) {
    return '$name dhorki';
  }

  @override
  String moderationBlockConfirmTitle(String name) {
    return '$name dhorkitaa?';
  }

  @override
  String get moderationBlockConfirmMessage =>
      'Barreeffamootaa fi yaadota isaanii hin argitu. Isaaniif hin himamu.';

  @override
  String moderationBlocked(String name) {
    return '$name dhorkameera.';
  }

  @override
  String get moderationUnblock => 'Dhorkaa kaasi';

  @override
  String moderationUnblocked(String name) {
    return 'Dhorkaan $name kaafameera.';
  }

  @override
  String get moderationBlockedUsersTitle => 'Fayyadamtoota dhorkaman';

  @override
  String get moderationBlockedUsersEmpty => 'Nama tokkollee hin dhorkine';

  @override
  String get moderationBlockedUsersHint =>
      'Tarree filannoo barreeffama ykn yaada isaanii irraa dhorkuu dandeessa. Waan isaan barreessan hin argitu.';

  @override
  String get moderationUnderReview => 'Ilaalamaa jira';

  @override
  String get moderationUnderReviewHint =>
      'Erga gabaafamee booda hanga to\'ataan ilaalutti warra biraa jalaa dhokateera.';

  @override
  String get guidelinesTitle => 'Seera hawaasaa';

  @override
  String get guidelinesIntro =>
      'Hawaasni kun qonnaan bultoonni akka wal gargaaraniif. Osoo hin maxxansin dura seerota kana fudhadhu:';

  @override
  String get guidelinesRuleRespect =>
      'Kabaja qabaadhu: arrabsoo, doorsisa, dararaa ykn jibbaa hin qabaatin.';

  @override
  String get guidelinesRuleSafe =>
      'Qabiyyee saalqunnamtii, hookkaraa ykn naasisaa hin maxxansin.';

  @override
  String get guidelinesRuleSpam =>
      'Ergaa hin barbaachisne, gowwoomsa ykn beeksisa hin maxxansin.';

  @override
  String get guidelinesRuleAdvice =>
      'Gorsa amanamaa qoodi. Itti fayyadama qoricha farra ilbiisotaa balaa qabu gonkumaa hin gorsin.';

  @override
  String get guidelinesRulePrivacy =>
      'Odeeffannoo dhuunfaa ykn suuraa namoota biroo hayyama malee hin qoodin.';

  @override
  String get guidelinesEnforcement =>
      'Waan seerota kana cabsu gabaasi. Qabiyyeen cabsu ni haqama; warri maxxansanis ni dhorkamu.';

  @override
  String get guidelinesReadTerms => 'Haalota itti fayyadamaa guutuu dubbisi';

  @override
  String get guidelinesAgree => 'Nan fudhadha';

  @override
  String get shareAction => 'Qoodi';

  @override
  String get shareSheetTitle => 'Qoodi';

  @override
  String get shareFormatText => 'Barreeffama';

  @override
  String get shareFormatImage => 'Suuraa';

  @override
  String get shareTelegram => 'Telegram';

  @override
  String get shareWhatsApp => 'WhatsApp';

  @override
  String get shareSms => 'SMS';

  @override
  String get shareMoreApps => 'Appiiwwan biroo';

  @override
  String get shareImageButton => 'Suuraa qoodi';

  @override
  String get shareImageHint =>
      'Tarkaanfii itti aanu irratti Telegram, WhatsApp ykn app biraa filadhu.';

  @override
  String get shareFailed => 'Qooduun hin danda\'amne. Irra deebi\'ii yaali.';

  @override
  String shareFooter(String url) {
    return 'AbbAbiyo irraa kan ergame, gargaaraa qonnaa AI bilisaa: $url';
  }

  @override
  String get shareGetApp => 'AbbAbiyo Google Play irraa bilisaan buufadhu';

  @override
  String get shareAiDisclaimer =>
      'Gorsa AI ti. Keemikaala kamiyyuu osoo itti hin fayyadamin dura ogeessa misooma qonnaa naannoo kee waliin mirkaneeffadhu.';

  @override
  String get shareKindDiagnosis => 'Qorannoo midhaanii';

  @override
  String get shareKindTreatment => 'Yaala';

  @override
  String get shareKindAnswer => 'Deebii AbbAbiyo AI';

  @override
  String shareQuestion(String question) {
    return 'Gaaffii: $question';
  }

  @override
  String shareConfidence(String percent) {
    return 'Sadarkaa amanamummaa: $percent';
  }

  @override
  String get widgetSignedOut =>
      'Haala qilleensaa qonna keetii asitti arguuf AbbAbiyo seeni.';

  @override
  String get widgetOutOfDate =>
      'Odeeffannoon haala qilleensaa kun dulloomeera. Haaromsuuf ↻ tuqi.';

  @override
  String get calculatorTitle => 'Herrega xaa\'oo fi sanyii';

  @override
  String get calculatorShortcutSubtitle =>
      'Yuuriyaa, NPS fi sanyii lafa keetiif barbaachisu, akka gorsa Ministeera Qonnaatti';

  @override
  String get calculatorCrop => 'Midhaan';

  @override
  String get calculatorFieldSize => 'Bal\'ina lafaa';

  @override
  String get calculatorAreaLabel => 'Bal\'ina';

  @override
  String get calculatorHectares => 'Hektaara';

  @override
  String get calculatorTimad => 'Qindii (timaad)';

  @override
  String get calculatorTimadNote =>
      'Qindiin 1 akka ¼ hektaaraatti lakkaa\'ame. Bal\'inni qindii naannoon garaagara. Kan kee adda yoo ta\'e, bal\'ina isaa hektaaraan galchi.';

  @override
  String get calculatorAreaInvalid => 'Bal\'ina 0 caalu galchi.';

  @override
  String calculatorAreaTooLarge(String max) {
    return 'Bal\'ina hanga $max hin caalle galchi.';
  }

  @override
  String get calculatorFieldCondition => 'Haala lafa keetii';

  @override
  String get calculatorSeedType => 'Akkaataa facaasuu ykn guddina sanyii';

  @override
  String get calculatorEnterArea =>
      'Hammam akka si barbaachisu arguuf bal\'ina lafa keetii galchi.';

  @override
  String get calculatorResultsTitle => 'Kan si barbaachisu';

  @override
  String get calculatorSeed => 'Sanyii';

  @override
  String get calculatorNps => 'Xaa\'oo NPS';

  @override
  String get calculatorUrea => 'Xaa\'oo Yuuriyaa';

  @override
  String calculatorKg(String amount) {
    return '$amount kg';
  }

  @override
  String calculatorGrams(String amount) {
    return '$amount g';
  }

  @override
  String calculatorKgPerHectare(String amount) {
    return 'Hektaara tokkotti $amount kg';
  }

  @override
  String calculatorBags(String count) {
    return 'Gara kiisha $count (kg 50)';
  }

  @override
  String get calculatorUreaNotNeeded => 'Midhaan kanaaf hin barbaachisu';

  @override
  String get calculatorWhenToApply => 'Yeroo itti naqamu';

  @override
  String calculatorSourceLabel(String source) {
    return 'Madda: $source';
  }

  @override
  String get calculatorDisclaimer =>
      'Kunniin gorsa waliigalaa Ministeera Qonnaa kan naannoo gorsa naannoo hin qabneef ta\'anii dha. Aanaan kee gorsa qorannoo biyyoo irratti hundaa\'e yoo qabaate, ykn ogeessi misooma qonnaa kee hamma biraa yoo siif kenne, isa fayyadami.';

  @override
  String get cropTeff => 'Xaafii';

  @override
  String get cropWheat => 'Qamadii';

  @override
  String get cropMaize => 'Boqqolloo';

  @override
  String get cropSorghum => 'Mishingaa';

  @override
  String get cropFabaBean => 'Baaqelaa';

  @override
  String get cropFieldPea => 'Atara';

  @override
  String get cropChickpea => 'Shumburaa';

  @override
  String get cropLentil => 'Misira';

  @override
  String get cropHaricotBean => 'Boloqqee';

  @override
  String get calcTeffBlackSoil =>
      'Biyyoo gurraacha (kootichaa) ykn biyyoo laggeen fidan';

  @override
  String get calcTeffRedSoil => 'Biyyoo diimaa ykn gomboree';

  @override
  String get calcTeffAfterPulse =>
      'Midhaan akka baaqelaa ykn atara booda, haftee isaa lafa irratti dhiisuun';

  @override
  String get calcWheatBlackSoil =>
      'Biyyoo gurraacha (kootichaa), siree bal\'aa irratti kan facaafamu';

  @override
  String get calcWheatRedSoil =>
      'Biyyoo diimaa (salphaa), sararaan kan facaafamu';

  @override
  String get calcMaizeOromiaSouth =>
      'Rooba gahaa, badda-daree ykn gammoojjii, Oromiyaa ykn naannolee kibbaa keessatti';

  @override
  String get calcMaizeAmhara =>
      'Rooba gahaa, badda-daree ykn gammoojjii, Amaaraa keessatti';

  @override
  String get calcMaizeDryAreas => 'Naannoowwan rooba xiqqaa qaban';

  @override
  String get calcFabaMostSoils => 'Biyyoo hedduu';

  @override
  String get calcFabaAcidSoil =>
      'Biyyoo asiidii, akka naannoo Walmaraa ykn Dabra Maarqosii';

  @override
  String get calcTeffHandSowing => 'Facaasuu, ykn harkaan sararaan facaasuu';

  @override
  String get calcTeffRowPlanter => 'Maashinii sararaan facaasuun';

  @override
  String get calcSmallSeeds => 'Gosa sanyii xixiqqaa';

  @override
  String get calcMediumSeeds => 'Gosa sanyii giddu-galeessaa';

  @override
  String get calcLargeSeeds => 'Gosa sanyii gurguddaa';

  @override
  String get calcMediumOrLargeSeeds =>
      'Gosa sanyii giddu-galeessaa ykn gurguddaa';

  @override
  String get calcSourceTeff =>
      'Ministeera Qonnaa, Paakeejii Oomisha Xaafii (Guraandhala 2016 A.L.I.)';

  @override
  String get calcSourceMaize =>
      'Ministeera Qonnaa, Paakeejii Oomisha Boqqolloo Roobaa fi Jallisii (Fulbaana 2016 A.L.I.)';

  @override
  String get calcSourceSorghum =>
      'Ministeera Qonnaa, Maanuwaalii Oomisha Mishingaa (Guraandhala 2016 A.L.I.)';

  @override
  String get calcSourcePulses =>
      'Ministeera Qonnaa, Paakeejii Oomisha Midhaan Ashaboo (Guraandhala 2016 A.L.I.)';

  @override
  String get calcSourceCropPackage =>
      'Ministeera Qonnaa fi Qabeenya Beeyiladaa, Paakeejii Oomisha Midhaanii (Waxabajjii 2010 A.L.I.)';

  @override
  String get calcTimingTeff =>
      'NPS hunda yeroo facaasaa boolla sararaa keessa kaa\'i. Walakkaa Yuuriyaa xaafiin erga biqilee guyyaa 15–18 booda, aramaa jalqabaa booda, walakkaa hafe immoo erga biqilee guyyaa 35–40 booda naqi.';

  @override
  String get calcTimingWheat =>
      'NPS hunda yeroo facaasaa naqi. Yuuriyaa keessaa harka sadii keessaa tokko yeroo facaasaa, harka sadii keessaa lama immoo erga facaafamee guyyaa 30–35 booda, aramaa booda naqi.';

  @override
  String get calcTimingMaize =>
      'NPS hunda yeroo facaasaa cinaa sanyii osoo isa hin tuqin kaa\'i. Gosoota giddu-galeessaa fi turanii bilchaatan: Yuuriyaa harka sadii keessaa tokko erga facaafamee guyyaa 20–25, harka sadii keessaa lama immoo guyyaa 40–45 booda. Gosoota dafanii bilchaatan naannoo rooba xiqqaa: walakkaa guyyaa 20–25, walakkaa guyyaa 40–45 booda. Yuuriyaa osoo hin naqin dura arami; yeroo biyyoon jiidhina qabu qofa naqi.';

  @override
  String get calcTimingSorghum =>
      'NPS hunda yeroo facaasaa naqi. Yeroo biyyoon jiidhina qabutti walakkaa Yuuriyaa yeroo facaasaa, walakkaa immoo aramaa lammaffaa booda (guyyaa 35–40) naqi.';

  @override
  String get calcTimingPulse =>
      'NPS hunda yeroo facaasaa naqi. Midhaan ashaboo naayitiroojiinii ofii isaaniitii waan oomishaniif, yeroo baay\'ee Yuuriyaa hin barbaadan.';

  @override
  String calcExtraUreaFabaBean(String amount) {
    return 'Biyyoo gabbina baay\'ee xiqqaa qabu irratti, midhaan sun dadhabaa yoo ta\'e, yeroo qotiinsa jalqabaa (erga biqilee torban 4 gara) Yuuriyaa $amount dabaluu dandeessa.';
  }

  @override
  String calcExtraUreaHaricotBean(String amount) {
    return 'Biyyoo gabbina baay\'ee xiqqaa qabu, xaa\'oo lubbu-qabeessaa (rhizobium) malee facaafame irratti, baalli yoo keelloofte, erga facaafamee guyyaa 15–21 booda Yuuriyaa $amount naqi.';
  }

  @override
  String get calcTimingPulseLowFertility =>
      'Ministeerri hamma NPS kana kan kenne biyyoo gabbina xiqqaa qabuuf. Hunda isaa yeroo facaasaa naqi. Midhaan ashaboo naayitiroojiinii ofii isaaniitii waan oomishaniif, yeroo baay\'ee Yuuriyaa hin barbaadan.';
}
