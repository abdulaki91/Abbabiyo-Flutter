// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Your AI farming assistant';

  @override
  String get navHome => 'Home';

  @override
  String get navDiagnose => 'Diagnose';

  @override
  String get navChat => 'AI Chat';

  @override
  String get navCommunity => 'Community';

  @override
  String get navProfile => 'Profile';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonClose => 'Close';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonNoResults => 'No results found';

  @override
  String get commonGallery => 'Gallery';

  @override
  String get commonChoosePhoto => 'Choose a photo';

  @override
  String get commonTakePhoto => 'Take a photo';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonNo => 'No';

  @override
  String get commonCopied => 'Copied to clipboard';

  @override
  String get commonShowMore => 'Show more';

  @override
  String get commonShowLess => 'Show less';

  @override
  String commonUpdatedAt(String time) {
    return 'Updated: $time';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout => 'The request took too long. Please try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please log in again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do that.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorValidation => 'Please check the information you entered.';

  @override
  String get errorInvalidCredentials => 'Incorrect phone number or password.';

  @override
  String get errorPhoneAlreadyRegistered =>
      'This phone number is already registered. Try logging in.';

  @override
  String get errorCurrentPasswordIncorrect =>
      'Your current password is incorrect.';

  @override
  String get errorPasswordChangeUnavailable =>
      'Changing your password is temporarily unavailable. Please try again later.';

  @override
  String get errorAiQuotaExceeded =>
      'Daily AI usage limit reached. Please try again tomorrow.';

  @override
  String get errorAiRateLimited =>
      'Too many requests. Please wait a moment and try again.';

  @override
  String get errorAiUnavailable =>
      'The AI service is temporarily unavailable. Please try again later.';

  @override
  String get errorAiFailed =>
      'The AI couldn\'t complete your request. Please try again.';

  @override
  String get errorInvalidImage =>
      'This image type isn\'t supported. Please use a JPG or PNG photo.';

  @override
  String get errorImageTooLarge =>
      'The image is too large. Please choose one under 10 MB.';

  @override
  String get errorFarmCoordinatesMissing =>
      'This farm has no location yet. Edit the farm and add its coordinates.';

  @override
  String get errorLocationPermissionDenied =>
      'Location permission is required. Please allow it in your device settings.';

  @override
  String get errorLocationServiceDisabled =>
      'Location services are turned off. Please turn them on and try again.';

  @override
  String get errorServer =>
      'Our server is having trouble right now. Please try again later.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get validationRequired => 'This field is required';

  @override
  String get validationPhoneInvalid =>
      'Enter a valid Ethiopian phone number (e.g. 0912345678)';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 6 characters';

  @override
  String get validationPasswordsDontMatch => 'Passwords do not match';

  @override
  String get validationNameTooShort => 'Please enter your full name';

  @override
  String validationTooLong(int max) {
    return 'Must be $max characters or fewer';
  }

  @override
  String get validationInvalidNumber => 'Enter a valid number';

  @override
  String validationOutOfRange(String min, String max) {
    return 'Must be between $min and $max';
  }

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String get timeYesterday => 'Yesterday';

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get timeToday => 'Today';

  @override
  String get timeTomorrow => 'Tomorrow';

  @override
  String get seasonBega => 'Bega (dry season)';

  @override
  String get seasonBelg => 'Belg (short rains)';

  @override
  String get seasonKiremt => 'Kiremt (main rains)';

  @override
  String get seasonMeher => 'Meher (harvest)';

  @override
  String get seasonCurrent => 'Current season';

  @override
  String get farmsTitle => 'My farms';

  @override
  String get farmsAdd => 'Add farm';

  @override
  String get farmsAddTitle => 'Add farm location';

  @override
  String get farmsEditTitle => 'Edit farm location';

  @override
  String get farmsEmptyTitle => 'No farms yet';

  @override
  String get farmsEmptyMessage =>
      'Add your farm\'s location to get local weather and farming advice for it.';

  @override
  String get farmsActiveHint =>
      'Your active farm is used for weather and AI recommendations.';

  @override
  String get farmsActiveBadge => 'Active farm';

  @override
  String get farmsSetActive => 'Set as active';

  @override
  String farmsActiveChanged(String name) {
    return '$name is now your active farm';
  }

  @override
  String get farmsDeleteTitle => 'Delete this farm?';

  @override
  String farmsDeleteMessage(String name) {
    return '$name will be removed from your farms.';
  }

  @override
  String get farmsDeleted => 'Farm deleted';

  @override
  String get farmsSaved => 'Farm saved';

  @override
  String get farmsNameLabel => 'Farm name';

  @override
  String get farmsNameHint => 'e.g. Maize field near the river';

  @override
  String get farmsLocationSection => 'Farm location';

  @override
  String get farmsLocationSectionHint =>
      'Stand on your farm and use your current location for the best accuracy.';

  @override
  String get farmsUseCurrentLocation => 'Use my current location';

  @override
  String get farmsLocationFound => 'Location found';

  @override
  String get farmsManualEntry => 'Or enter the coordinates manually';

  @override
  String get farmsLatitude => 'Latitude';

  @override
  String get farmsLongitude => 'Longitude';

  @override
  String get farmsCoordinatesHelper =>
      'In Ethiopia, latitude is about 3 to 15 and longitude about 33 to 48.';

  @override
  String get farmsSave => 'Save farm';

  @override
  String get farmsNotFound => 'This farm no longer exists.';

  @override
  String farmsAddedOn(String date) {
    return 'Added $date';
  }

  @override
  String get farmsOpenOnMapTooltip => 'Farm options';

  @override
  String get weatherTitle => 'Weather';

  @override
  String get weatherClear => 'Clear sky';

  @override
  String get weatherMainlyClear => 'Mainly clear';

  @override
  String get weatherPartlyCloudy => 'Partly cloudy';

  @override
  String get weatherOvercast => 'Overcast';

  @override
  String get weatherFog => 'Fog';

  @override
  String get weatherDrizzle => 'Drizzle';

  @override
  String get weatherFreezingDrizzle => 'Freezing drizzle';

  @override
  String get weatherRain => 'Rain';

  @override
  String get weatherFreezingRain => 'Freezing rain';

  @override
  String get weatherSnow => 'Snow';

  @override
  String get weatherRainShowers => 'Rain showers';

  @override
  String get weatherSnowShowers => 'Snow showers';

  @override
  String get weatherThunderstorm => 'Thunderstorm';

  @override
  String get weatherThunderstormHail => 'Thunderstorm with hail';

  @override
  String get weatherUnknown => 'Unknown';

  @override
  String weatherFeelsLike(String temperature) {
    return 'Feels like $temperature';
  }

  @override
  String weatherHighLow(String high, String low) {
    return 'H $high · L $low';
  }

  @override
  String get weatherHumidity => 'Humidity';

  @override
  String get weatherWind => 'Wind';

  @override
  String get weatherRainfall => 'Rainfall';

  @override
  String get weatherRainChance => 'Chance of rain';

  @override
  String get weatherNow => 'Now';

  @override
  String get weatherNext24Hours => 'Next 24 hours';

  @override
  String weatherDailyForecast(int days) {
    return '$days-day forecast';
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
  String get weatherNoFarmTitle => 'Add your farm to see the weather';

  @override
  String get weatherNoFarmMessage =>
      'We show forecasts for the exact location of your farm.';

  @override
  String get weatherAddFarm => 'Add farm';

  @override
  String get weatherManageFarms => 'Manage farms';

  @override
  String get weatherSeasonTipBega =>
      'Dry season: plan irrigation, prepare land and protect stored grain from pests.';

  @override
  String get weatherSeasonTipBelg =>
      'Short rains: a good time to plant early crops and apply fertilizer.';

  @override
  String get weatherSeasonTipKiremt =>
      'Main rains: watch for waterlogging, weeds and fungal diseases.';

  @override
  String get weatherSeasonTipMeher =>
      'Harvest season: harvest on dry days and dry grain well before storage.';

  @override
  String get weatherAlertHeavyRainTitle => 'Heavy rain expected';

  @override
  String weatherAlertHeavyRainBody(String amount, String day, String farm) {
    return '$amount mm of rain is forecast $day at $farm. Check drainage and delay spraying.';
  }

  @override
  String get weatherAlertHeatTitle => 'Very hot days ahead';

  @override
  String weatherAlertHeatBody(String temperature, String day, String farm) {
    return 'Up to $temperature $day at $farm. Water early in the morning and protect young plants.';
  }

  @override
  String get weatherAlertFrostTitle => 'Frost risk';

  @override
  String weatherAlertFrostBody(String temperature, String day, String farm) {
    return 'Temperatures may drop to $temperature $day at $farm. Protect sensitive crops overnight.';
  }

  @override
  String get weatherAlertWindTitle => 'Strong winds';

  @override
  String weatherAlertWindBody(String speed, String day, String farm) {
    return 'Winds up to $speed km/h $day at $farm. Avoid spraying and secure shelters.';
  }

  @override
  String get weatherOpenDetails => 'Open weather details';

  @override
  String get diagnosisTitle => 'Crop doctor';

  @override
  String get diagnosisSubtitle => 'Detect crop diseases from a photo';

  @override
  String get diagnosisSupportedCrops =>
      'Currently supports maize (corn) leaves. Results are only reliable for clear photos of a single leaf.';

  @override
  String get diagnosisPickTitle => 'Photograph the affected leaf';

  @override
  String get diagnosisPickMessage =>
      'Take a clear close-up photo in daylight, or choose one from your gallery.';

  @override
  String get diagnosisRetake => 'Retake';

  @override
  String get diagnosisAnalyze => 'Analyze photo';

  @override
  String get diagnosisAnalyzingTitle => 'Analyzing your crop…';

  @override
  String get diagnosisStepUploading => 'Uploading photo';

  @override
  String get diagnosisStepDetecting => 'Detecting disease';

  @override
  String get diagnosisStepAdvice => 'Preparing treatment advice';

  @override
  String get diagnosisFailed => 'Analysis failed';

  @override
  String get diagnosisTipsTitle => 'Tips for a good photo';

  @override
  String get diagnosisTipLight => 'Use good daylight and avoid strong shadows';

  @override
  String get diagnosisTipCloseUp => 'Fill the frame with one affected leaf';

  @override
  String get diagnosisTipFocus => 'Hold the phone steady so the photo is sharp';

  @override
  String get diagnosisTipSymptoms =>
      'Show the spots, lesions or discoloration clearly';

  @override
  String get diagnosisHistoryTitle => 'Diagnosis history';

  @override
  String get diagnosisRecent => 'Recent diagnoses';

  @override
  String get diagnosisHistoryEmptyTitle => 'No diagnoses yet';

  @override
  String get diagnosisHistoryEmptyMessage =>
      'Your crop checks will appear here.';

  @override
  String get diagnosisStart => 'Diagnose a crop';

  @override
  String get diagnosisClearHistory => 'Clear history';

  @override
  String get diagnosisClearHistoryConfirm => 'Delete all saved diagnoses?';

  @override
  String get diagnosisDeleteConfirm => 'Delete this diagnosis?';

  @override
  String get diagnosisDeleted => 'Diagnosis deleted';

  @override
  String get diagnosisHealthyTitle => 'Your crop looks healthy';

  @override
  String get diagnosisDiseaseDetected => 'Disease detected';

  @override
  String get diagnosisConfidence => 'Confidence';

  @override
  String get diagnosisLowConfidence =>
      'Low confidence. Retake a clear photo of a single affected leaf to confirm.';

  @override
  String get diagnosisAbout => 'About this disease';

  @override
  String get diagnosisAboutHealthy => 'About your crop';

  @override
  String get diagnosisTreatments => 'Recommended treatments';

  @override
  String get diagnosisNoTreatmentHealthy =>
      'No treatment is needed. Keep monitoring your crop.';

  @override
  String get diagnosisNoTreatment =>
      'No medicines were suggested. Ask the AI assistant or an extension officer.';

  @override
  String get diagnosisAdvice => 'Prevention & farming advice';

  @override
  String get diagnosisSafetyNotice =>
      'Always read the product label and wear protective equipment. Confirm treatments with an extension officer or a licensed agro-dealer.';

  @override
  String get diagnosisAskAi => 'Ask AI about this';

  @override
  String diagnosisAskAiPrompt(String crop, String disease) {
    return 'My $crop has $disease. How can I treat it and stop it from spreading?';
  }

  @override
  String diagnosisAskAiHealthyPrompt(String crop) {
    return 'My $crop looks healthy. What should I do to keep it healthy this season?';
  }

  @override
  String get diagnosisDiagnoseAnother => 'Diagnose another crop';

  @override
  String get diagnosisNotFound => 'This diagnosis was not found.';

  @override
  String get diagnosisCropMaize => 'Maize';

  @override
  String get diagnosisHealthy => 'Healthy';

  @override
  String get diagnosisCommonRust => 'Common rust';

  @override
  String get diagnosisGrayLeafSpot => 'Gray leaf spot';

  @override
  String get diagnosisNorthernLeafBlight => 'Northern leaf blight';

  @override
  String get diagnosisCameraError =>
      'Couldn\'t open the camera or gallery. Please check the app\'s permissions.';

  @override
  String get diagnosisPhotoSemantic => 'Photo of the analyzed crop';

  @override
  String get treatmentsTitle => 'Treatments';

  @override
  String get treatmentsEmptyTitle => 'No treatment plans yet';

  @override
  String get treatmentsEmptyMessage =>
      'Diagnose a crop to get recommended medicines and advice.';

  @override
  String get treatmentsSafetyTitle => 'Use pesticides safely';

  @override
  String get treatmentsSafetySummary =>
      'Wear protective clothing, follow the label dose, and keep chemicals away from children, animals and water.';

  @override
  String treatmentsMedicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicines',
      one: '1 medicine',
    );
    return '$_temp0';
  }

  @override
  String get treatmentsHowToUse => 'How to use';

  @override
  String get treatmentsNoInstructions =>
      'No dosage details were provided. Follow the product label.';

  @override
  String get treatmentsRelatedDisease => 'Related disease';

  @override
  String get treatmentsAdvice => 'Farming advice';

  @override
  String get treatmentsWarnings => 'Safety warnings';

  @override
  String get treatmentsWarningPpe =>
      'Wear gloves, a mask and long sleeves when mixing and spraying.';

  @override
  String get treatmentsWarningLabel =>
      'Follow the dose and interval on the product label. Never use more than recommended.';

  @override
  String get treatmentsWarningHarvest =>
      'Respect the waiting period before harvesting or grazing animals.';

  @override
  String get treatmentsWarningChildren =>
      'Store chemicals locked away from children, animals and food.';

  @override
  String get treatmentsWarningWater =>
      'Do not spray near wells, rivers or ponds, and never wash sprayers in them.';

  @override
  String get treatmentsWarningWind =>
      'Do not spray in strong wind or just before rain.';

  @override
  String get treatmentsWarningExpert =>
      'Confirm the product with an extension officer or a licensed agro-dealer.';

  @override
  String get treatmentsAiNotice =>
      'Dosage text comes from the AI assistant and may be incomplete. Always check the product label.';

  @override
  String get treatmentsAskAi => 'Ask AI about this medicine';

  @override
  String treatmentsAskAiPrompt(String medicine, String disease) {
    return 'How do I use $medicine safely against $disease? What dose and spraying interval are recommended?';
  }

  @override
  String get treatmentsNotFound => 'This treatment was not found.';

  @override
  String treatmentsFor(String disease) {
    return 'For $disease';
  }

  @override
  String get chatTitle => 'AbbAbiyo AI';

  @override
  String get chatSubtitle => 'Your farming assistant';

  @override
  String get chatGreetingTitle => 'How can I help your farm today?';

  @override
  String get chatGreetingMessage =>
      'Ask about crops, pests, diseases, soil, weather or livestock, in your own language.';

  @override
  String get chatSuggestionArmyworm =>
      'How do I control fall armyworm in maize?';

  @override
  String get chatSuggestionTeff => 'When is the best time to plant teff?';

  @override
  String get chatSuggestionFertilizer =>
      'How much fertilizer does wheat need per hectare?';

  @override
  String get chatSuggestionCoffee => 'How can I prevent coffee berry disease?';

  @override
  String get chatSuggestionSoil =>
      'How can I improve my soil fertility naturally?';

  @override
  String get chatSuggestionStorage =>
      'How do I store grain safely after harvest?';

  @override
  String get chatInputHint => 'Ask a farming question…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatTyping => 'AbbAbiyo is typing…';

  @override
  String get chatNotSent => 'Not sent';

  @override
  String get chatCopy => 'Copy';

  @override
  String get chatDisclaimer =>
      'AI answers can be wrong. Confirm important decisions with your local extension officer.';

  @override
  String get chatNewChat => 'New chat';

  @override
  String get chatHistoryTitle => 'Chat history';

  @override
  String get chatHistoryEmptyTitle => 'No conversations yet';

  @override
  String get chatHistoryEmptyMessage =>
      'Your questions to AbbAbiyo AI will be saved here.';

  @override
  String get chatStartChat => 'Start a chat';

  @override
  String get chatDeleteConversation => 'Delete this conversation?';

  @override
  String get chatConversationDeleted => 'Conversation deleted';

  @override
  String get chatClearAll => 'Clear all';

  @override
  String get chatClearAllConfirm => 'Delete all conversations?';

  @override
  String chatMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get chatYou => 'You';

  @override
  String get communityTitle => 'Community';

  @override
  String get communityMyPosts => 'My posts';

  @override
  String get communityNewPost => 'New post';

  @override
  String get communityComposerPrompt => 'Share something with other farmers…';

  @override
  String get communityEmptyTitle => 'No posts yet';

  @override
  String get communityEmptyMessage =>
      'Be the first to share a question or a tip.';

  @override
  String get communityLike => 'Like';

  @override
  String get communityUnlike => 'Unlike';

  @override
  String communityLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
      zero: 'No likes',
    );
    return '$_temp0';
  }

  @override
  String communityComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
      zero: 'No comments',
    );
    return '$_temp0';
  }

  @override
  String get communityComment => 'Comment';

  @override
  String get communityCommentsTitle => 'Comments';

  @override
  String get communityNoComments => 'No comments yet. Be the first to comment!';

  @override
  String get communityWriteComment => 'Write a comment…';

  @override
  String get communitySendComment => 'Send comment';

  @override
  String get communityEditComment => 'Edit comment';

  @override
  String get communityDeleteComment => 'Delete this comment?';

  @override
  String get communityCommentDeleted => 'Comment deleted';

  @override
  String get communityCommentPosted => 'Comment posted';

  @override
  String get communityEditPost => 'Edit post';

  @override
  String get communityDeletePost => 'Delete post';

  @override
  String get communityDeletePostConfirm =>
      'Delete this post? Its comments will be removed too.';

  @override
  String get communityPostDeleted => 'Post deleted';

  @override
  String get communityPostPublished => 'Post published';

  @override
  String get communityPostUpdated => 'Post updated';

  @override
  String get communityPublish => 'Post';

  @override
  String get communityTextHint => 'What would you like to share or ask?';

  @override
  String get communityAddPhoto => 'Add photo';

  @override
  String get communityReplacePhoto => 'Replace photo';

  @override
  String get communityPhotoReplaceNote =>
      'The current photo can be replaced but not removed.';

  @override
  String get communityDiscardTitle => 'Discard your changes?';

  @override
  String get communityDiscard => 'Discard';

  @override
  String communityUploading(String percent) {
    return 'Uploading… $percent';
  }

  @override
  String get communityPostNotFound => 'This post is no longer available.';

  @override
  String get communityMyPostsEmptyTitle => 'You haven\'t posted yet';

  @override
  String get communityMyPostsEmptyMessage =>
      'Share your experience, ask a question or help another farmer.';

  @override
  String get communityWriteFirstPost => 'Write your first post';

  @override
  String get communityPostOptions => 'Post options';

  @override
  String get communityCommentOptions => 'Comment options';

  @override
  String get communityLoadMoreError => 'Couldn\'t load more posts.';

  @override
  String get communityEdited => 'Edited';

  @override
  String communityPhotoSemantic(String name) {
    return 'Photo shared by $name';
  }

  @override
  String get authWelcomeTitle => 'Smarter farming starts here';

  @override
  String get authWelcomeSubtitle =>
      'AI advice for Ethiopian farmers, in your language.';

  @override
  String get authBenefitDiagnose => 'Detect crop diseases from a photo';

  @override
  String get authBenefitAssistant => 'Ask the AI farming assistant anything';

  @override
  String get authBenefitWeather => 'Local weather and farming advice';

  @override
  String get authChooseLanguage => 'Choose your language';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authHaveAccount => 'I already have an account';

  @override
  String get authLoginTitle => 'Welcome back';

  @override
  String get authLoginSubtitle => 'Log in with your phone number';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authLoginButton => 'Log in';

  @override
  String get authNoAccount => 'Don\'t have an account?';

  @override
  String get authRegisterLink => 'Create one';

  @override
  String get authAccountDeleted => 'Your account has been deleted.';

  @override
  String get authLanguageMenu => 'Change language';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authRegisterSubtitle => 'It takes less than a minute.';

  @override
  String get authFullNameLabel => 'Full name';

  @override
  String get authFullNameHint => 'e.g. Abebe Kebede';

  @override
  String get authConfirmPasswordLabel => 'Confirm password';

  @override
  String get authAccountSection => 'Account details';

  @override
  String get authLocationSection => 'Where do you farm?';

  @override
  String get authRegion => 'Region';

  @override
  String get authZone => 'Zone';

  @override
  String get authWoreda => 'Woreda';

  @override
  String get authSelectRegion => 'Select your region';

  @override
  String get authSelectZone => 'Select your zone';

  @override
  String get authSelectWoreda => 'Select your woreda';

  @override
  String get authSelectRegionFirst => 'Select a region first';

  @override
  String get authSelectZoneFirst => 'Select a zone first';

  @override
  String get authTerms =>
      'AbbAbiyo gives advice, not guarantees. Always confirm important decisions with a local expert.';

  @override
  String get authHaveAccountQuestion => 'Already have an account?';

  @override
  String get authLoginLink => 'Log in';

  @override
  String get authForgotTitle => 'Reset your password';

  @override
  String get authForgotSubtitle =>
      'Enter your phone number and we will send you a 6-digit code.';

  @override
  String get authSendCode => 'Send code';

  @override
  String get authCodeSent => 'Code sent';

  @override
  String get authResetTitle => 'Enter the code';

  @override
  String authResetSubtitle(String phone) {
    return 'We sent a 6-digit code to $phone.';
  }

  @override
  String get authCodeLabel => '6-digit code';

  @override
  String get authCodeInvalid => 'Enter the 6-digit code';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authResetButton => 'Reset password';

  @override
  String get authResetSuccess => 'Your password has been reset. Please log in.';

  @override
  String get authGoToLogin => 'Back to log in';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsCalendar => 'Calendar';

  @override
  String get settingsCalendarAuto => 'Automatic';

  @override
  String get settingsCalendarAutoHint =>
      'Ethiopian calendar for Afaan Oromoo and Amharic, Gregorian for English';

  @override
  String get settingsCalendarEthiopian => 'Ethiopian';

  @override
  String get settingsCalendarGregorian => 'Gregorian';

  @override
  String settingsCalendarExample(String date) {
    return 'Today: $date';
  }

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsWeatherAlerts => 'Weather alerts';

  @override
  String get settingsWeatherAlertsHint =>
      'Heavy rain, heat, frost and wind alerts for your farm';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutText =>
      'AbbAbiyo helps Ethiopian farmers detect crop diseases, get AI farming advice and plan around the weather.';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsDataSource => 'Data source';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String settingsLinkFailed(String url) {
    return 'Couldn\'t open the page. Visit $url in your browser.';
  }

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsLogoutConfirm => 'Log out of AbbAbiyo?';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profilePhoneReadOnly => 'Your phone number can\'t be changed.';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get profileStatFarms => 'Farms';

  @override
  String get profileStatDiagnoses => 'Diagnoses';

  @override
  String get profileStatPosts => 'Posts';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileFarmingSection => 'My farming';

  @override
  String get profilePreferencesSection => 'Preferences';

  @override
  String get profileChangePassword => 'Change password';

  @override
  String get profileDeleteAccount => 'Delete account';

  @override
  String get profileDeleteAccountTitle => 'Delete your account?';

  @override
  String get profileDeleteAccountMessage =>
      'This permanently deletes your account, posts, comments and farms. This cannot be undone.';

  @override
  String get profileCurrentPassword => 'Current password';

  @override
  String get profilePasswordChanged => 'Password changed';

  @override
  String get profileChangePasswordHint =>
      'Use at least 6 characters that are hard to guess.';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsClearAll => 'Clear all';

  @override
  String get notificationsClearConfirm => 'Delete all notifications?';

  @override
  String get notificationsEmptyTitle => 'You\'re all caught up';

  @override
  String get notificationsEmptyMessage =>
      'Weather alerts, diagnosis results and activity on your posts will appear here.';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsUnread => 'Unread';

  @override
  String get notificationsDeleted => 'Notification deleted';

  @override
  String get notificationsMoreOptions => 'More options';

  @override
  String get notificationsWelcomeTitle => 'Welcome to AbbAbiyo!';

  @override
  String get notificationsWelcomeBody =>
      'Add your farm to get weather alerts, or photograph a sick plant to get treatment advice.';

  @override
  String get notificationsDiagnosisTitle => 'Diagnosis ready';

  @override
  String notificationsDiagnosisBody(
    String disease,
    String crop,
    String percent,
  ) {
    return '$disease on $crop · $percent confidence';
  }

  @override
  String notificationsDiagnosisHealthyBody(String crop, String percent) {
    return 'Your $crop looks healthy · $percent confidence';
  }

  @override
  String get notificationsCommunityTitle => 'New activity on your post';

  @override
  String notificationsNewComments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new comments',
      one: '1 new comment',
    );
    return '$_temp0';
  }

  @override
  String notificationsNewLikes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new likes',
      one: '1 new like',
    );
    return '$_temp0';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get homeSubtitle => 'Here\'s what\'s happening on your farm';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeActionDiagnose => 'Diagnose crop';

  @override
  String get homeActionAskAi => 'Ask AI';

  @override
  String get homeRecommendations => 'Farming recommendations';

  @override
  String homeRecommendationsFor(String farm) {
    return 'For $farm';
  }

  @override
  String get homeRecommendationsLoading =>
      'Preparing advice for your farm. This can take a few seconds…';

  @override
  String get homeRecommendationsNoFarm =>
      'Add your farm to get advice based on your season and weather.';

  @override
  String get homeRecommendationsEmpty =>
      'No recommendations right now. Pull down to refresh later.';

  @override
  String get homeAiGenerated => 'AI-generated';

  @override
  String get homeRecentActivity => 'Recent activity';

  @override
  String get homeRecentEmptyTitle => 'No activity yet';

  @override
  String get homeRecentEmptyMessage =>
      'Your diagnoses, questions and posts will show up here.';

  @override
  String get homeActivityDiagnosis => 'Crop diagnosis';

  @override
  String get homeActivityChat => 'AI chat';

  @override
  String get homeActivityPost => 'Your post';

  @override
  String get errorResetCodeInvalid =>
      'That code is wrong or has expired. Check the SMS or request a new code.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please wait a minute and try again.';

  @override
  String get errorSmsFailed =>
      'We couldn\'t send the SMS right now. Please try again later.';

  @override
  String get authResendCode => 'Resend code';

  @override
  String authResendCodeIn(int seconds) {
    return 'Resend code in $seconds s';
  }

  @override
  String get settingsTermsOfUse => 'Terms of use';

  @override
  String legalAgreement(String terms, String privacy) {
    return 'By creating an account, you agree to the $terms and the $privacy.';
  }

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version of Abbabiyo is no longer supported. Update the app to keep using it.';

  @override
  String get updateAvailable => 'A new version of Abbabiyo is available.';

  @override
  String get updateNow => 'Update';

  @override
  String get errorCommunityBanned =>
      'You can no longer post or comment in the community because of rule violations. Contact support if you think this is a mistake.';

  @override
  String get moderationReportPost => 'Report post';

  @override
  String get moderationReportComment => 'Report comment';

  @override
  String get moderationReportUser => 'Report user';

  @override
  String get moderationReportQuestion => 'Why are you reporting this?';

  @override
  String get moderationReasonSpam => 'Spam or scam';

  @override
  String get moderationReasonAbuse => 'Harassment or hate';

  @override
  String get moderationReasonMisinformation => 'False or dangerous advice';

  @override
  String get moderationReasonInappropriate => 'Sexual or violent content';

  @override
  String get moderationReasonOther => 'Something else';

  @override
  String get moderationReportDetailsHint => 'Add details (optional)';

  @override
  String get moderationReportSubmit => 'Send report';

  @override
  String get moderationReportSent => 'Thank you. We will review this report.';

  @override
  String get moderationBlock => 'Block';

  @override
  String moderationBlockUser(String name) {
    return 'Block $name';
  }

  @override
  String moderationBlockConfirmTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get moderationBlockConfirmMessage =>
      'You won\'t see their posts and comments. They won\'t be told.';

  @override
  String moderationBlocked(String name) {
    return '$name is blocked.';
  }

  @override
  String get moderationUnblock => 'Unblock';

  @override
  String moderationUnblocked(String name) {
    return '$name is unblocked.';
  }

  @override
  String get moderationBlockedUsersTitle => 'Blocked users';

  @override
  String get moderationBlockedUsersEmpty => 'You haven\'t blocked anyone';

  @override
  String get moderationBlockedUsersHint =>
      'Block someone from the menu on their post or comment. You won\'t see what they write.';

  @override
  String get moderationUnderReview => 'Under review';

  @override
  String get moderationUnderReviewHint =>
      'Hidden from others after reports, until a moderator reviews it.';

  @override
  String get guidelinesTitle => 'Community rules';

  @override
  String get guidelinesIntro =>
      'The community is for farmers to help each other. Please agree to these rules before you post:';

  @override
  String get guidelinesRuleRespect =>
      'Be respectful: no insults, threats, harassment or hate.';

  @override
  String get guidelinesRuleSafe => 'No sexual, violent or shocking content.';

  @override
  String get guidelinesRuleSpam => 'No spam, scams or advertising.';

  @override
  String get guidelinesRuleAdvice =>
      'Share honest advice. Never recommend unsafe pesticide use.';

  @override
  String get guidelinesRulePrivacy =>
      'Don\'t share other people\'s personal information or photos without permission.';

  @override
  String get guidelinesEnforcement =>
      'Report anything that breaks these rules. Content that breaks them is removed, and users who post it are banned.';

  @override
  String get guidelinesReadTerms => 'Read the full terms of use';

  @override
  String get guidelinesAgree => 'I agree';

  @override
  String get shareAction => 'Share';

  @override
  String get shareSheetTitle => 'Share';

  @override
  String get shareFormatText => 'Text';

  @override
  String get shareFormatImage => 'Image';

  @override
  String get shareTelegram => 'Telegram';

  @override
  String get shareWhatsApp => 'WhatsApp';

  @override
  String get shareSms => 'SMS';

  @override
  String get shareMoreApps => 'More apps';

  @override
  String get shareImageButton => 'Share image';

  @override
  String get shareImageHint =>
      'Pick Telegram, WhatsApp or another app in the next step.';

  @override
  String get shareFailed => 'Couldn\'t share. Please try again.';

  @override
  String shareFooter(String url) {
    return 'Sent from AbbAbiyo, the free AI farming assistant: $url';
  }

  @override
  String get shareGetApp => 'Get AbbAbiyo free on Google Play';

  @override
  String get shareAiDisclaimer =>
      'AI advice. Check with your local extension officer before using any chemical.';

  @override
  String get shareKindDiagnosis => 'Crop diagnosis';

  @override
  String get shareKindTreatment => 'Treatment';

  @override
  String get shareKindAnswer => 'Answer from AbbAbiyo AI';

  @override
  String shareQuestion(String question) {
    return 'Question: $question';
  }

  @override
  String shareConfidence(String percent) {
    return 'Confidence: $percent';
  }

  @override
  String get widgetSignedOut =>
      'Sign in to AbbAbiyo to see your farm\'s weather here.';

  @override
  String get widgetOutOfDate =>
      'This weather is out of date. Tap ↻ to update it.';

  @override
  String get calculatorTitle => 'Fertilizer & seed calculator';

  @override
  String get calculatorShortcutSubtitle =>
      'Urea, NPS and seed for your field, from Ministry of Agriculture rates';

  @override
  String get calculatorCrop => 'Crop';

  @override
  String get calculatorFieldSize => 'Field size';

  @override
  String get calculatorAreaLabel => 'Size';

  @override
  String get calculatorHectares => 'Hectares';

  @override
  String get calculatorTimad => 'Timad';

  @override
  String get calculatorTimadNote =>
      '1 timad is counted as ¼ hectare. Timad size differs between areas. If yours is different, enter the size in hectares.';

  @override
  String get calculatorAreaInvalid => 'Enter a size greater than 0.';

  @override
  String calculatorAreaTooLarge(String max) {
    return 'Enter a size up to $max.';
  }

  @override
  String get calculatorFieldCondition => 'Your field';

  @override
  String get calculatorSeedType => 'Sowing method or seed size';

  @override
  String get calculatorEnterArea =>
      'Enter your field size to see how much you need.';

  @override
  String get calculatorResultsTitle => 'What you need';

  @override
  String get calculatorSeed => 'Seed';

  @override
  String get calculatorNps => 'NPS fertilizer';

  @override
  String get calculatorUrea => 'Urea fertilizer';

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
    return '$amount kg per hectare';
  }

  @override
  String calculatorBags(String count) {
    return 'About $count bags of 50 kg';
  }

  @override
  String get calculatorUreaNotNeeded => 'Not needed for this crop';

  @override
  String get calculatorWhenToApply => 'When to apply';

  @override
  String calculatorSourceLabel(String source) {
    return 'Source: $source';
  }

  @override
  String get calculatorDisclaimer =>
      'These are the Ministry of Agriculture\'s general rates for areas without a local recommendation. If your woreda has a soil-test recommendation, or your extension officer gives you different rates, use those.';

  @override
  String get cropTeff => 'Teff';

  @override
  String get cropWheat => 'Wheat';

  @override
  String get cropMaize => 'Maize';

  @override
  String get cropSorghum => 'Sorghum';

  @override
  String get cropFabaBean => 'Faba bean';

  @override
  String get cropFieldPea => 'Field pea';

  @override
  String get cropChickpea => 'Chickpea';

  @override
  String get cropLentil => 'Lentil';

  @override
  String get cropHaricotBean => 'Haricot bean';

  @override
  String get calcTeffBlackSoil => 'Black (koticha) or alluvial soil';

  @override
  String get calcTeffRedSoil => 'Red or gombore soil';

  @override
  String get calcTeffAfterPulse =>
      'After a pulse crop such as faba bean or field pea, with its stubble left in the field';

  @override
  String get calcWheatBlackSoil => 'Black (koticha) soil, sown on broad beds';

  @override
  String get calcWheatRedSoil => 'Red (light) soil, sown in rows';

  @override
  String get calcMaizeOromiaSouth =>
      'Enough rain, mid-altitude or lowland, in Oromia or the southern regions';

  @override
  String get calcMaizeAmhara =>
      'Enough rain, mid-altitude or lowland, in Amhara';

  @override
  String get calcMaizeDryAreas => 'Low-rainfall areas';

  @override
  String get calcFabaMostSoils => 'Most soils';

  @override
  String get calcFabaAcidSoil =>
      'Acidic soil, as around Welmera or Debre Markos';

  @override
  String get calcTeffHandSowing => 'Broadcast, or sown in rows by hand';

  @override
  String get calcTeffRowPlanter => 'Sown with a row planter machine';

  @override
  String get calcSmallSeeds => 'Small-seeded variety';

  @override
  String get calcMediumSeeds => 'Medium-seeded variety';

  @override
  String get calcLargeSeeds => 'Large-seeded variety';

  @override
  String get calcMediumOrLargeSeeds => 'Medium- or large-seeded variety';

  @override
  String get calcSourceTeff =>
      'Ministry of Agriculture, Teff Production Package (February 2024)';

  @override
  String get calcSourceMaize =>
      'Ministry of Agriculture, Rain-fed and Irrigated Maize Production Package (September 2023)';

  @override
  String get calcSourceSorghum =>
      'Ministry of Agriculture, Sorghum Production Manual (February 2024)';

  @override
  String get calcSourcePulses =>
      'Ministry of Agriculture, Pulse Crops Production Package (February 2024)';

  @override
  String get calcSourceCropPackage =>
      'Ministry of Agriculture and Livestock Resources, Crop Production Package (June 2018)';

  @override
  String get calcTimingTeff =>
      'Put all the NPS in the furrow at sowing. Give half the urea 15–18 days after the teff comes up, after the first weeding, and the other half 35–40 days after it comes up.';

  @override
  String get calcTimingWheat =>
      'Put all the NPS in at sowing. Give one third of the urea at sowing, and two thirds 30–35 days after sowing, after weeding.';

  @override
  String get calcTimingMaize =>
      'Put all the NPS in at sowing, beside the seed without touching it. Medium and late varieties: one third of the urea 20–25 days after sowing and two thirds at 40–45 days. Early varieties in low-rainfall areas: half at 20–25 days and half at 40–45 days. Weed before adding urea, and add it only when the soil is moist.';

  @override
  String get calcTimingSorghum =>
      'Put all the NPS in at sowing. When the soil is moist, give half the urea at sowing and half after the second weeding, 35–40 days later.';

  @override
  String get calcTimingPulse =>
      'Put all the NPS in at sowing. Pulses make their own nitrogen, so they usually don\'t need urea.';

  @override
  String calcExtraUreaFabaBean(String amount) {
    return 'On very poor soil, if the crop looks weak, you can add $amount of urea at the first cultivation, about 4 weeks after it comes up.';
  }

  @override
  String calcExtraUreaHaricotBean(String amount) {
    return 'On very poor soil sown without inoculant (rhizobium), if the leaves turn yellow, add $amount of urea 15–21 days after sowing.';
  }

  @override
  String get calcTimingPulseLowFertility =>
      'The Ministry gives this NPS rate for low-fertility soils. Put all of it in at sowing. Pulses make their own nitrogen, so they usually don\'t need urea.';
}
