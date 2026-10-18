import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';
import 'app_localizations_om.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
    Locale('om'),
  ];

  /// Short tagline shown under the AbbAbiyo brand name.
  ///
  /// In en, this message translates to:
  /// **'Your AI farming assistant'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Bottom navigation label for AI crop disease detection.
  ///
  /// In en, this message translates to:
  /// **'Diagnose'**
  String get navDiagnose;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'AI Chat'**
  String get navChat;

  /// No description provided for @navCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get navCommunity;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get commonNoResults;

  /// No description provided for @commonGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get commonGallery;

  /// No description provided for @commonChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get commonChoosePhoto;

  /// No description provided for @commonTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get commonTakePhoto;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get commonCopied;

  /// No description provided for @commonShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get commonShowMore;

  /// No description provided for @commonShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get commonShowLess;

  /// Last-updated label; time is an already formatted relative time.
  ///
  /// In en, this message translates to:
  /// **'Updated: {time}'**
  String commonUpdatedAt(String time);

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request took too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the information you entered.'**
  String get errorValidation;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect phone number or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorPhoneAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered. Try logging in.'**
  String get errorPhoneAlreadyRegistered;

  /// No description provided for @errorCurrentPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Your current password is incorrect.'**
  String get errorCurrentPasswordIncorrect;

  /// No description provided for @errorPasswordChangeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Changing your password is temporarily unavailable. Please try again later.'**
  String get errorPasswordChangeUnavailable;

  /// No description provided for @errorAiQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Daily AI usage limit reached. Please try again tomorrow.'**
  String get errorAiQuotaExceeded;

  /// No description provided for @errorAiRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait a moment and try again.'**
  String get errorAiRateLimited;

  /// No description provided for @errorAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The AI service is temporarily unavailable. Please try again later.'**
  String get errorAiUnavailable;

  /// No description provided for @errorAiFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI couldn\'t complete your request. Please try again.'**
  String get errorAiFailed;

  /// No description provided for @errorInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'This image type isn\'t supported. Please use a JPG or PNG photo.'**
  String get errorInvalidImage;

  /// No description provided for @errorImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The image is too large. Please choose one under 10 MB.'**
  String get errorImageTooLarge;

  /// No description provided for @errorFarmCoordinatesMissing.
  ///
  /// In en, this message translates to:
  /// **'This farm has no location yet. Edit the farm and add its coordinates.'**
  String get errorFarmCoordinatesMissing;

  /// No description provided for @errorLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is required. Please allow it in your device settings.'**
  String get errorLocationPermissionDenied;

  /// No description provided for @errorLocationServiceDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off. Please turn them on and try again.'**
  String get errorLocationServiceDisabled;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Our server is having trouble right now. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Ethiopian phone number (e.g. 0912345678)'**
  String get validationPhoneInvalid;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsDontMatch;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get validationNameTooShort;

  /// No description provided for @validationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Must be {max} characters or fewer'**
  String validationTooLong(int max);

  /// No description provided for @validationInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid number'**
  String get validationInvalidNumber;

  /// No description provided for @validationOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between {min} and {max}'**
  String validationOutOfRange(String min, String max);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeHoursAgo(int count);

  /// No description provided for @timeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get timeYesterday;

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeDaysAgo(int count);

  /// No description provided for @timeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get timeToday;

  /// No description provided for @timeTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get timeTomorrow;

  /// No description provided for @seasonBega.
  ///
  /// In en, this message translates to:
  /// **'Bega (dry season)'**
  String get seasonBega;

  /// No description provided for @seasonBelg.
  ///
  /// In en, this message translates to:
  /// **'Belg (short rains)'**
  String get seasonBelg;

  /// No description provided for @seasonKiremt.
  ///
  /// In en, this message translates to:
  /// **'Kiremt (main rains)'**
  String get seasonKiremt;

  /// No description provided for @seasonMeher.
  ///
  /// In en, this message translates to:
  /// **'Meher (harvest)'**
  String get seasonMeher;

  /// No description provided for @seasonCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current season'**
  String get seasonCurrent;

  /// No description provided for @farmsTitle.
  ///
  /// In en, this message translates to:
  /// **'My farms'**
  String get farmsTitle;

  /// No description provided for @farmsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add farm'**
  String get farmsAdd;

  /// No description provided for @farmsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add farm location'**
  String get farmsAddTitle;

  /// No description provided for @farmsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit farm location'**
  String get farmsEditTitle;

  /// No description provided for @farmsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No farms yet'**
  String get farmsEmptyTitle;

  /// No description provided for @farmsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your farm\'s location to get local weather and farming advice for it.'**
  String get farmsEmptyMessage;

  /// No description provided for @farmsActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Your active farm is used for weather and AI recommendations.'**
  String get farmsActiveHint;

  /// No description provided for @farmsActiveBadge.
  ///
  /// In en, this message translates to:
  /// **'Active farm'**
  String get farmsActiveBadge;

  /// No description provided for @farmsSetActive.
  ///
  /// In en, this message translates to:
  /// **'Set as active'**
  String get farmsSetActive;

  /// No description provided for @farmsActiveChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} is now your active farm'**
  String farmsActiveChanged(String name);

  /// No description provided for @farmsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this farm?'**
  String get farmsDeleteTitle;

  /// No description provided for @farmsDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will be removed from your farms.'**
  String farmsDeleteMessage(String name);

  /// No description provided for @farmsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Farm deleted'**
  String get farmsDeleted;

  /// No description provided for @farmsSaved.
  ///
  /// In en, this message translates to:
  /// **'Farm saved'**
  String get farmsSaved;

  /// No description provided for @farmsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Farm name'**
  String get farmsNameLabel;

  /// No description provided for @farmsNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Maize field near the river'**
  String get farmsNameHint;

  /// No description provided for @farmsLocationSection.
  ///
  /// In en, this message translates to:
  /// **'Farm location'**
  String get farmsLocationSection;

  /// No description provided for @farmsLocationSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Stand on your farm and use your current location for the best accuracy.'**
  String get farmsLocationSectionHint;

  /// No description provided for @farmsUseCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get farmsUseCurrentLocation;

  /// No description provided for @farmsLocationFound.
  ///
  /// In en, this message translates to:
  /// **'Location found'**
  String get farmsLocationFound;

  /// No description provided for @farmsManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Or enter the coordinates manually'**
  String get farmsManualEntry;

  /// No description provided for @farmsLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get farmsLatitude;

  /// No description provided for @farmsLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get farmsLongitude;

  /// No description provided for @farmsCoordinatesHelper.
  ///
  /// In en, this message translates to:
  /// **'In Ethiopia, latitude is about 3 to 15 and longitude about 33 to 48.'**
  String get farmsCoordinatesHelper;

  /// No description provided for @farmsSave.
  ///
  /// In en, this message translates to:
  /// **'Save farm'**
  String get farmsSave;

  /// No description provided for @farmsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This farm no longer exists.'**
  String get farmsNotFound;

  /// No description provided for @farmsAddedOn.
  ///
  /// In en, this message translates to:
  /// **'Added {date}'**
  String farmsAddedOn(String date);

  /// No description provided for @farmsOpenOnMapTooltip.
  ///
  /// In en, this message translates to:
  /// **'Farm options'**
  String get farmsOpenOnMapTooltip;

  /// No description provided for @weatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weatherTitle;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get weatherClear;

  /// No description provided for @weatherMainlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mainly clear'**
  String get weatherMainlyClear;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherOvercast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get weatherOvercast;

  /// No description provided for @weatherFog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get weatherFog;

  /// No description provided for @weatherDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get weatherDrizzle;

  /// No description provided for @weatherFreezingDrizzle.
  ///
  /// In en, this message translates to:
  /// **'Freezing drizzle'**
  String get weatherFreezingDrizzle;

  /// No description provided for @weatherRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get weatherRain;

  /// No description provided for @weatherFreezingRain.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get weatherFreezingRain;

  /// No description provided for @weatherSnow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get weatherSnow;

  /// No description provided for @weatherRainShowers.
  ///
  /// In en, this message translates to:
  /// **'Rain showers'**
  String get weatherRainShowers;

  /// No description provided for @weatherSnowShowers.
  ///
  /// In en, this message translates to:
  /// **'Snow showers'**
  String get weatherSnowShowers;

  /// No description provided for @weatherThunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get weatherThunderstorm;

  /// No description provided for @weatherThunderstormHail.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm with hail'**
  String get weatherThunderstormHail;

  /// No description provided for @weatherUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get weatherUnknown;

  /// No description provided for @weatherFeelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like {temperature}'**
  String weatherFeelsLike(String temperature);

  /// No description provided for @weatherHighLow.
  ///
  /// In en, this message translates to:
  /// **'H {high} · L {low}'**
  String weatherHighLow(String high, String low);

  /// No description provided for @weatherHumidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get weatherHumidity;

  /// No description provided for @weatherWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get weatherWind;

  /// No description provided for @weatherRainfall.
  ///
  /// In en, this message translates to:
  /// **'Rainfall'**
  String get weatherRainfall;

  /// No description provided for @weatherRainChance.
  ///
  /// In en, this message translates to:
  /// **'Chance of rain'**
  String get weatherRainChance;

  /// No description provided for @weatherNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get weatherNow;

  /// No description provided for @weatherNext24Hours.
  ///
  /// In en, this message translates to:
  /// **'Next 24 hours'**
  String get weatherNext24Hours;

  /// No description provided for @weatherDailyForecast.
  ///
  /// In en, this message translates to:
  /// **'{days}-day forecast'**
  String weatherDailyForecast(int days);

  /// No description provided for @weatherWindSpeed.
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String weatherWindSpeed(String speed);

  /// No description provided for @weatherMillimeters.
  ///
  /// In en, this message translates to:
  /// **'{amount} mm'**
  String weatherMillimeters(String amount);

  /// No description provided for @weatherNoFarmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your farm to see the weather'**
  String get weatherNoFarmTitle;

  /// No description provided for @weatherNoFarmMessage.
  ///
  /// In en, this message translates to:
  /// **'We show forecasts for the exact location of your farm.'**
  String get weatherNoFarmMessage;

  /// No description provided for @weatherAddFarm.
  ///
  /// In en, this message translates to:
  /// **'Add farm'**
  String get weatherAddFarm;

  /// No description provided for @weatherManageFarms.
  ///
  /// In en, this message translates to:
  /// **'Manage farms'**
  String get weatherManageFarms;

  /// No description provided for @weatherSeasonTipBega.
  ///
  /// In en, this message translates to:
  /// **'Dry season: plan irrigation, prepare land and protect stored grain from pests.'**
  String get weatherSeasonTipBega;

  /// No description provided for @weatherSeasonTipBelg.
  ///
  /// In en, this message translates to:
  /// **'Short rains: a good time to plant early crops and apply fertilizer.'**
  String get weatherSeasonTipBelg;

  /// No description provided for @weatherSeasonTipKiremt.
  ///
  /// In en, this message translates to:
  /// **'Main rains: watch for waterlogging, weeds and fungal diseases.'**
  String get weatherSeasonTipKiremt;

  /// No description provided for @weatherSeasonTipMeher.
  ///
  /// In en, this message translates to:
  /// **'Harvest season: harvest on dry days and dry grain well before storage.'**
  String get weatherSeasonTipMeher;

  /// No description provided for @weatherAlertHeavyRainTitle.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain expected'**
  String get weatherAlertHeavyRainTitle;

  /// No description provided for @weatherAlertHeavyRainBody.
  ///
  /// In en, this message translates to:
  /// **'{amount} mm of rain is forecast {day} at {farm}. Check drainage and delay spraying.'**
  String weatherAlertHeavyRainBody(String amount, String day, String farm);

  /// No description provided for @weatherAlertHeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Very hot days ahead'**
  String get weatherAlertHeatTitle;

  /// No description provided for @weatherAlertHeatBody.
  ///
  /// In en, this message translates to:
  /// **'Up to {temperature} {day} at {farm}. Water early in the morning and protect young plants.'**
  String weatherAlertHeatBody(String temperature, String day, String farm);

  /// No description provided for @weatherAlertFrostTitle.
  ///
  /// In en, this message translates to:
  /// **'Frost risk'**
  String get weatherAlertFrostTitle;

  /// No description provided for @weatherAlertFrostBody.
  ///
  /// In en, this message translates to:
  /// **'Temperatures may drop to {temperature} {day} at {farm}. Protect sensitive crops overnight.'**
  String weatherAlertFrostBody(String temperature, String day, String farm);

  /// No description provided for @weatherAlertWindTitle.
  ///
  /// In en, this message translates to:
  /// **'Strong winds'**
  String get weatherAlertWindTitle;

  /// No description provided for @weatherAlertWindBody.
  ///
  /// In en, this message translates to:
  /// **'Winds up to {speed} km/h {day} at {farm}. Avoid spraying and secure shelters.'**
  String weatherAlertWindBody(String speed, String day, String farm);

  /// No description provided for @weatherOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Open weather details'**
  String get weatherOpenDetails;

  /// No description provided for @diagnosisTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop doctor'**
  String get diagnosisTitle;

  /// No description provided for @diagnosisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Detect crop diseases from a photo'**
  String get diagnosisSubtitle;

  /// No description provided for @diagnosisSupportedCrops.
  ///
  /// In en, this message translates to:
  /// **'Currently supports maize (corn) leaves. Results are only reliable for clear photos of a single leaf.'**
  String get diagnosisSupportedCrops;

  /// No description provided for @diagnosisPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Photograph the affected leaf'**
  String get diagnosisPickTitle;

  /// No description provided for @diagnosisPickMessage.
  ///
  /// In en, this message translates to:
  /// **'Take a clear close-up photo in daylight, or choose one from your gallery.'**
  String get diagnosisPickMessage;

  /// No description provided for @diagnosisRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get diagnosisRetake;

  /// No description provided for @diagnosisAnalyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze photo'**
  String get diagnosisAnalyze;

  /// No description provided for @diagnosisAnalyzingTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your crop…'**
  String get diagnosisAnalyzingTitle;

  /// No description provided for @diagnosisStepUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo'**
  String get diagnosisStepUploading;

  /// No description provided for @diagnosisStepDetecting.
  ///
  /// In en, this message translates to:
  /// **'Detecting disease'**
  String get diagnosisStepDetecting;

  /// No description provided for @diagnosisStepAdvice.
  ///
  /// In en, this message translates to:
  /// **'Preparing treatment advice'**
  String get diagnosisStepAdvice;

  /// No description provided for @diagnosisFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed'**
  String get diagnosisFailed;

  /// No description provided for @diagnosisTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips for a good photo'**
  String get diagnosisTipsTitle;

  /// No description provided for @diagnosisTipLight.
  ///
  /// In en, this message translates to:
  /// **'Use good daylight and avoid strong shadows'**
  String get diagnosisTipLight;

  /// No description provided for @diagnosisTipCloseUp.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with one affected leaf'**
  String get diagnosisTipCloseUp;

  /// No description provided for @diagnosisTipFocus.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone steady so the photo is sharp'**
  String get diagnosisTipFocus;

  /// No description provided for @diagnosisTipSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Show the spots, lesions or discoloration clearly'**
  String get diagnosisTipSymptoms;

  /// No description provided for @diagnosisHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis history'**
  String get diagnosisHistoryTitle;

  /// No description provided for @diagnosisRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent diagnoses'**
  String get diagnosisRecent;

  /// No description provided for @diagnosisHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No diagnoses yet'**
  String get diagnosisHistoryEmptyTitle;

  /// No description provided for @diagnosisHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your crop checks will appear here.'**
  String get diagnosisHistoryEmptyMessage;

  /// No description provided for @diagnosisStart.
  ///
  /// In en, this message translates to:
  /// **'Diagnose a crop'**
  String get diagnosisStart;

  /// No description provided for @diagnosisClearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get diagnosisClearHistory;

  /// No description provided for @diagnosisClearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all saved diagnoses?'**
  String get diagnosisClearHistoryConfirm;

  /// No description provided for @diagnosisDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this diagnosis?'**
  String get diagnosisDeleteConfirm;

  /// No description provided for @diagnosisDeleted.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis deleted'**
  String get diagnosisDeleted;

  /// No description provided for @diagnosisHealthyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your crop looks healthy'**
  String get diagnosisHealthyTitle;

  /// No description provided for @diagnosisDiseaseDetected.
  ///
  /// In en, this message translates to:
  /// **'Disease detected'**
  String get diagnosisDiseaseDetected;

  /// No description provided for @diagnosisConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get diagnosisConfidence;

  /// No description provided for @diagnosisLowConfidence.
  ///
  /// In en, this message translates to:
  /// **'Low confidence. Retake a clear photo of a single affected leaf to confirm.'**
  String get diagnosisLowConfidence;

  /// No description provided for @diagnosisAbout.
  ///
  /// In en, this message translates to:
  /// **'About this disease'**
  String get diagnosisAbout;

  /// No description provided for @diagnosisAboutHealthy.
  ///
  /// In en, this message translates to:
  /// **'About your crop'**
  String get diagnosisAboutHealthy;

  /// No description provided for @diagnosisTreatments.
  ///
  /// In en, this message translates to:
  /// **'Recommended treatments'**
  String get diagnosisTreatments;

  /// No description provided for @diagnosisNoTreatmentHealthy.
  ///
  /// In en, this message translates to:
  /// **'No treatment is needed. Keep monitoring your crop.'**
  String get diagnosisNoTreatmentHealthy;

  /// No description provided for @diagnosisNoTreatment.
  ///
  /// In en, this message translates to:
  /// **'No medicines were suggested. Ask the AI assistant or an extension officer.'**
  String get diagnosisNoTreatment;

  /// No description provided for @diagnosisAdvice.
  ///
  /// In en, this message translates to:
  /// **'Prevention & farming advice'**
  String get diagnosisAdvice;

  /// No description provided for @diagnosisSafetyNotice.
  ///
  /// In en, this message translates to:
  /// **'Always read the product label and wear protective equipment. Confirm treatments with an extension officer or a licensed agro-dealer.'**
  String get diagnosisSafetyNotice;

  /// No description provided for @diagnosisAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI about this'**
  String get diagnosisAskAi;

  /// No description provided for @diagnosisAskAiPrompt.
  ///
  /// In en, this message translates to:
  /// **'My {crop} has {disease}. How can I treat it and stop it from spreading?'**
  String diagnosisAskAiPrompt(String crop, String disease);

  /// No description provided for @diagnosisAskAiHealthyPrompt.
  ///
  /// In en, this message translates to:
  /// **'My {crop} looks healthy. What should I do to keep it healthy this season?'**
  String diagnosisAskAiHealthyPrompt(String crop);

  /// No description provided for @diagnosisDiagnoseAnother.
  ///
  /// In en, this message translates to:
  /// **'Diagnose another crop'**
  String get diagnosisDiagnoseAnother;

  /// No description provided for @diagnosisNotFound.
  ///
  /// In en, this message translates to:
  /// **'This diagnosis was not found.'**
  String get diagnosisNotFound;

  /// No description provided for @diagnosisCropMaize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get diagnosisCropMaize;

  /// No description provided for @diagnosisHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get diagnosisHealthy;

  /// No description provided for @diagnosisCommonRust.
  ///
  /// In en, this message translates to:
  /// **'Common rust'**
  String get diagnosisCommonRust;

  /// No description provided for @diagnosisGrayLeafSpot.
  ///
  /// In en, this message translates to:
  /// **'Gray leaf spot'**
  String get diagnosisGrayLeafSpot;

  /// No description provided for @diagnosisNorthernLeafBlight.
  ///
  /// In en, this message translates to:
  /// **'Northern leaf blight'**
  String get diagnosisNorthernLeafBlight;

  /// No description provided for @diagnosisCameraError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera or gallery. Please check the app\'s permissions.'**
  String get diagnosisCameraError;

  /// No description provided for @diagnosisPhotoSemantic.
  ///
  /// In en, this message translates to:
  /// **'Photo of the analyzed crop'**
  String get diagnosisPhotoSemantic;

  /// No description provided for @treatmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get treatmentsTitle;

  /// No description provided for @treatmentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No treatment plans yet'**
  String get treatmentsEmptyTitle;

  /// No description provided for @treatmentsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Diagnose a crop to get recommended medicines and advice.'**
  String get treatmentsEmptyMessage;

  /// No description provided for @treatmentsSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Use pesticides safely'**
  String get treatmentsSafetyTitle;

  /// No description provided for @treatmentsSafetySummary.
  ///
  /// In en, this message translates to:
  /// **'Wear protective clothing, follow the label dose, and keep chemicals away from children, animals and water.'**
  String get treatmentsSafetySummary;

  /// No description provided for @treatmentsMedicineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 medicine} other{{count} medicines}}'**
  String treatmentsMedicineCount(int count);

  /// No description provided for @treatmentsHowToUse.
  ///
  /// In en, this message translates to:
  /// **'How to use'**
  String get treatmentsHowToUse;

  /// No description provided for @treatmentsNoInstructions.
  ///
  /// In en, this message translates to:
  /// **'No dosage details were provided. Follow the product label.'**
  String get treatmentsNoInstructions;

  /// No description provided for @treatmentsRelatedDisease.
  ///
  /// In en, this message translates to:
  /// **'Related disease'**
  String get treatmentsRelatedDisease;

  /// No description provided for @treatmentsAdvice.
  ///
  /// In en, this message translates to:
  /// **'Farming advice'**
  String get treatmentsAdvice;

  /// No description provided for @treatmentsWarnings.
  ///
  /// In en, this message translates to:
  /// **'Safety warnings'**
  String get treatmentsWarnings;

  /// No description provided for @treatmentsWarningPpe.
  ///
  /// In en, this message translates to:
  /// **'Wear gloves, a mask and long sleeves when mixing and spraying.'**
  String get treatmentsWarningPpe;

  /// No description provided for @treatmentsWarningLabel.
  ///
  /// In en, this message translates to:
  /// **'Follow the dose and interval on the product label. Never use more than recommended.'**
  String get treatmentsWarningLabel;

  /// No description provided for @treatmentsWarningHarvest.
  ///
  /// In en, this message translates to:
  /// **'Respect the waiting period before harvesting or grazing animals.'**
  String get treatmentsWarningHarvest;

  /// No description provided for @treatmentsWarningChildren.
  ///
  /// In en, this message translates to:
  /// **'Store chemicals locked away from children, animals and food.'**
  String get treatmentsWarningChildren;

  /// No description provided for @treatmentsWarningWater.
  ///
  /// In en, this message translates to:
  /// **'Do not spray near wells, rivers or ponds, and never wash sprayers in them.'**
  String get treatmentsWarningWater;

  /// No description provided for @treatmentsWarningWind.
  ///
  /// In en, this message translates to:
  /// **'Do not spray in strong wind or just before rain.'**
  String get treatmentsWarningWind;

  /// No description provided for @treatmentsWarningExpert.
  ///
  /// In en, this message translates to:
  /// **'Confirm the product with an extension officer or a licensed agro-dealer.'**
  String get treatmentsWarningExpert;

  /// No description provided for @treatmentsAiNotice.
  ///
  /// In en, this message translates to:
  /// **'Dosage text comes from the AI assistant and may be incomplete. Always check the product label.'**
  String get treatmentsAiNotice;

  /// No description provided for @treatmentsAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI about this medicine'**
  String get treatmentsAskAi;

  /// No description provided for @treatmentsAskAiPrompt.
  ///
  /// In en, this message translates to:
  /// **'How do I use {medicine} safely against {disease}? What dose and spraying interval are recommended?'**
  String treatmentsAskAiPrompt(String medicine, String disease);

  /// No description provided for @treatmentsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This treatment was not found.'**
  String get treatmentsNotFound;

  /// No description provided for @treatmentsFor.
  ///
  /// In en, this message translates to:
  /// **'For {disease}'**
  String treatmentsFor(String disease);

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'AbbAbiyo AI'**
  String get chatTitle;

  /// No description provided for @chatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your farming assistant'**
  String get chatSubtitle;

  /// No description provided for @chatGreetingTitle.
  ///
  /// In en, this message translates to:
  /// **'How can I help your farm today?'**
  String get chatGreetingTitle;

  /// No description provided for @chatGreetingMessage.
  ///
  /// In en, this message translates to:
  /// **'Ask about crops, pests, diseases, soil, weather or livestock, in your own language.'**
  String get chatGreetingMessage;

  /// No description provided for @chatSuggestionArmyworm.
  ///
  /// In en, this message translates to:
  /// **'How do I control fall armyworm in maize?'**
  String get chatSuggestionArmyworm;

  /// No description provided for @chatSuggestionTeff.
  ///
  /// In en, this message translates to:
  /// **'When is the best time to plant teff?'**
  String get chatSuggestionTeff;

  /// No description provided for @chatSuggestionFertilizer.
  ///
  /// In en, this message translates to:
  /// **'How much fertilizer does wheat need per hectare?'**
  String get chatSuggestionFertilizer;

  /// No description provided for @chatSuggestionCoffee.
  ///
  /// In en, this message translates to:
  /// **'How can I prevent coffee berry disease?'**
  String get chatSuggestionCoffee;

  /// No description provided for @chatSuggestionSoil.
  ///
  /// In en, this message translates to:
  /// **'How can I improve my soil fertility naturally?'**
  String get chatSuggestionSoil;

  /// No description provided for @chatSuggestionStorage.
  ///
  /// In en, this message translates to:
  /// **'How do I store grain safely after harvest?'**
  String get chatSuggestionStorage;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask a farming question…'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatTyping.
  ///
  /// In en, this message translates to:
  /// **'AbbAbiyo is typing…'**
  String get chatTyping;

  /// No description provided for @chatNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get chatNotSent;

  /// No description provided for @chatCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get chatCopy;

  /// No description provided for @chatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI answers can be wrong. Confirm important decisions with your local extension officer.'**
  String get chatDisclaimer;

  /// No description provided for @chatNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get chatNewChat;

  /// No description provided for @chatHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get chatHistoryTitle;

  /// No description provided for @chatHistoryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatHistoryEmptyTitle;

  /// No description provided for @chatHistoryEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your questions to AbbAbiyo AI will be saved here.'**
  String get chatHistoryEmptyMessage;

  /// No description provided for @chatStartChat.
  ///
  /// In en, this message translates to:
  /// **'Start a chat'**
  String get chatStartChat;

  /// No description provided for @chatDeleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete this conversation?'**
  String get chatDeleteConversation;

  /// No description provided for @chatConversationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Conversation deleted'**
  String get chatConversationDeleted;

  /// No description provided for @chatClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get chatClearAll;

  /// No description provided for @chatClearAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all conversations?'**
  String get chatClearAllConfirm;

  /// No description provided for @chatMessageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String chatMessageCount(int count);

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @communityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communityTitle;

  /// No description provided for @communityMyPosts.
  ///
  /// In en, this message translates to:
  /// **'My posts'**
  String get communityMyPosts;

  /// No description provided for @communityNewPost.
  ///
  /// In en, this message translates to:
  /// **'New post'**
  String get communityNewPost;

  /// No description provided for @communityComposerPrompt.
  ///
  /// In en, this message translates to:
  /// **'Share something with other farmers…'**
  String get communityComposerPrompt;

  /// No description provided for @communityEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get communityEmptyTitle;

  /// No description provided for @communityEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Be the first to share a question or a tip.'**
  String get communityEmptyMessage;

  /// No description provided for @communityLike.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get communityLike;

  /// No description provided for @communityUnlike.
  ///
  /// In en, this message translates to:
  /// **'Unlike'**
  String get communityUnlike;

  /// No description provided for @communityLikes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No likes} =1{1 like} other{{count} likes}}'**
  String communityLikes(int count);

  /// No description provided for @communityComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No comments} =1{1 comment} other{{count} comments}}'**
  String communityComments(int count);

  /// No description provided for @communityComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get communityComment;

  /// No description provided for @communityCommentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get communityCommentsTitle;

  /// No description provided for @communityNoComments.
  ///
  /// In en, this message translates to:
  /// **'No comments yet. Be the first to comment!'**
  String get communityNoComments;

  /// No description provided for @communityWriteComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get communityWriteComment;

  /// No description provided for @communitySendComment.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get communitySendComment;

  /// No description provided for @communityEditComment.
  ///
  /// In en, this message translates to:
  /// **'Edit comment'**
  String get communityEditComment;

  /// No description provided for @communityDeleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get communityDeleteComment;

  /// No description provided for @communityCommentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Comment deleted'**
  String get communityCommentDeleted;

  /// No description provided for @communityCommentPosted.
  ///
  /// In en, this message translates to:
  /// **'Comment posted'**
  String get communityCommentPosted;

  /// No description provided for @communityEditPost.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get communityEditPost;

  /// No description provided for @communityDeletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get communityDeletePost;

  /// No description provided for @communityDeletePostConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this post? Its comments will be removed too.'**
  String get communityDeletePostConfirm;

  /// No description provided for @communityPostDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted'**
  String get communityPostDeleted;

  /// No description provided for @communityPostPublished.
  ///
  /// In en, this message translates to:
  /// **'Post published'**
  String get communityPostPublished;

  /// No description provided for @communityPostUpdated.
  ///
  /// In en, this message translates to:
  /// **'Post updated'**
  String get communityPostUpdated;

  /// No description provided for @communityPublish.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get communityPublish;

  /// No description provided for @communityTextHint.
  ///
  /// In en, this message translates to:
  /// **'What would you like to share or ask?'**
  String get communityTextHint;

  /// No description provided for @communityAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get communityAddPhoto;

  /// No description provided for @communityReplacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get communityReplacePhoto;

  /// No description provided for @communityPhotoReplaceNote.
  ///
  /// In en, this message translates to:
  /// **'The current photo can be replaced but not removed.'**
  String get communityPhotoReplaceNote;

  /// No description provided for @communityDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get communityDiscardTitle;

  /// No description provided for @communityDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get communityDiscard;

  /// No description provided for @communityUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}'**
  String communityUploading(String percent);

  /// No description provided for @communityPostNotFound.
  ///
  /// In en, this message translates to:
  /// **'This post is no longer available.'**
  String get communityPostNotFound;

  /// No description provided for @communityMyPostsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t posted yet'**
  String get communityMyPostsEmptyTitle;

  /// No description provided for @communityMyPostsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Share your experience, ask a question or help another farmer.'**
  String get communityMyPostsEmptyMessage;

  /// No description provided for @communityWriteFirstPost.
  ///
  /// In en, this message translates to:
  /// **'Write your first post'**
  String get communityWriteFirstPost;

  /// No description provided for @communityPostOptions.
  ///
  /// In en, this message translates to:
  /// **'Post options'**
  String get communityPostOptions;

  /// No description provided for @communityCommentOptions.
  ///
  /// In en, this message translates to:
  /// **'Comment options'**
  String get communityCommentOptions;

  /// No description provided for @communityLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more posts.'**
  String get communityLoadMoreError;

  /// No description provided for @communityEdited.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get communityEdited;

  /// No description provided for @communityPhotoSemantic.
  ///
  /// In en, this message translates to:
  /// **'Photo shared by {name}'**
  String communityPhotoSemantic(String name);

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Smarter farming starts here'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI advice for Ethiopian farmers, in your language.'**
  String get authWelcomeSubtitle;

  /// No description provided for @authBenefitDiagnose.
  ///
  /// In en, this message translates to:
  /// **'Detect crop diseases from a photo'**
  String get authBenefitDiagnose;

  /// No description provided for @authBenefitAssistant.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI farming assistant anything'**
  String get authBenefitAssistant;

  /// No description provided for @authBenefitWeather.
  ///
  /// In en, this message translates to:
  /// **'Local weather and farming advice'**
  String get authBenefitWeather;

  /// No description provided for @authChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get authChooseLanguage;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get authHaveAccount;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your phone number'**
  String get authLoginSubtitle;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLoginButton;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authRegisterLink.
  ///
  /// In en, this message translates to:
  /// **'Create one'**
  String get authRegisterLink;

  /// No description provided for @authAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted.'**
  String get authAccountDeleted;

  /// No description provided for @authLanguageMenu.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get authLanguageMenu;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It takes less than a minute.'**
  String get authRegisterSubtitle;

  /// No description provided for @authFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullNameLabel;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Abebe Kebede'**
  String get authFullNameHint;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get authAccountSection;

  /// No description provided for @authLocationSection.
  ///
  /// In en, this message translates to:
  /// **'Where do you farm?'**
  String get authLocationSection;

  /// No description provided for @authRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get authRegion;

  /// No description provided for @authZone.
  ///
  /// In en, this message translates to:
  /// **'Zone'**
  String get authZone;

  /// No description provided for @authWoreda.
  ///
  /// In en, this message translates to:
  /// **'Woreda'**
  String get authWoreda;

  /// No description provided for @authSelectRegion.
  ///
  /// In en, this message translates to:
  /// **'Select your region'**
  String get authSelectRegion;

  /// No description provided for @authSelectZone.
  ///
  /// In en, this message translates to:
  /// **'Select your zone'**
  String get authSelectZone;

  /// No description provided for @authSelectWoreda.
  ///
  /// In en, this message translates to:
  /// **'Select your woreda'**
  String get authSelectWoreda;

  /// No description provided for @authSelectRegionFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a region first'**
  String get authSelectRegionFirst;

  /// No description provided for @authSelectZoneFirst.
  ///
  /// In en, this message translates to:
  /// **'Select a zone first'**
  String get authSelectZoneFirst;

  /// No description provided for @authTerms.
  ///
  /// In en, this message translates to:
  /// **'AbbAbiyo gives advice, not guarantees. Always confirm important decisions with a local expert.'**
  String get authTerms;

  /// No description provided for @authHaveAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccountQuestion;

  /// No description provided for @authLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLoginLink;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotTitle;

  /// No description provided for @authForgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number and we will send you a 6-digit code.'**
  String get authForgotSubtitle;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authSendCode;

  /// No description provided for @authCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Code sent'**
  String get authCodeSent;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get authResetTitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {phone}.'**
  String authResetSubtitle(String phone);

  /// No description provided for @authCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeLabel;

  /// No description provided for @authCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get authCodeInvalid;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordLabel;

  /// No description provided for @authResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetButton;

  /// No description provided for @authResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your password has been reset. Please log in.'**
  String get authResetSuccess;

  /// No description provided for @authGoToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get authGoToLogin;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get settingsCalendar;

  /// No description provided for @settingsCalendarAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsCalendarAuto;

  /// No description provided for @settingsCalendarAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian calendar for Afaan Oromoo and Amharic, Gregorian for English'**
  String get settingsCalendarAutoHint;

  /// No description provided for @settingsCalendarEthiopian.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian'**
  String get settingsCalendarEthiopian;

  /// No description provided for @settingsCalendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get settingsCalendarGregorian;

  /// No description provided for @settingsCalendarExample.
  ///
  /// In en, this message translates to:
  /// **'Today: {date}'**
  String settingsCalendarExample(String date);

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsWeatherAlerts.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts'**
  String get settingsWeatherAlerts;

  /// No description provided for @settingsWeatherAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain, heat, frost and wind alerts for your farm'**
  String get settingsWeatherAlertsHint;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutText.
  ///
  /// In en, this message translates to:
  /// **'AbbAbiyo helps Ethiopian farmers detect crop diseases, get AI farming advice and plan around the weather.'**
  String get settingsAboutText;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsDataSource.
  ///
  /// In en, this message translates to:
  /// **'Data source'**
  String get settingsDataSource;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the page. Visit {url} in your browser.'**
  String settingsLinkFailed(String url);

  /// No description provided for @settingsLogout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogout;

  /// No description provided for @settingsLogoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Log out of AbbAbiyo?'**
  String get settingsLogoutConfirm;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profileChangePhoto;

  /// No description provided for @profilePhoneReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your phone number can\'t be changed.'**
  String get profilePhoneReadOnly;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileSaved;

  /// No description provided for @profileStatFarms.
  ///
  /// In en, this message translates to:
  /// **'Farms'**
  String get profileStatFarms;

  /// No description provided for @profileStatDiagnoses.
  ///
  /// In en, this message translates to:
  /// **'Diagnoses'**
  String get profileStatDiagnoses;

  /// No description provided for @profileStatPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get profileStatPosts;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileFarmingSection.
  ///
  /// In en, this message translates to:
  /// **'My farming'**
  String get profileFarmingSection;

  /// No description provided for @profilePreferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get profilePreferencesSection;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get profileChangePassword;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get profileDeleteAccountTitle;

  /// No description provided for @profileDeleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, posts, comments and farms. This cannot be undone.'**
  String get profileDeleteAccountMessage;

  /// No description provided for @profileCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get profileCurrentPassword;

  /// No description provided for @profilePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get profilePasswordChanged;

  /// No description provided for @profileChangePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters that are hard to guess.'**
  String get profileChangePasswordHint;

  /// No description provided for @profileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String profileMemberSince(String date);

  /// No description provided for @profileSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get profileSaveChanges;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get notificationsClearAll;

  /// No description provided for @notificationsClearConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all notifications?'**
  String get notificationsClearConfirm;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Weather alerts, diagnosis results and activity on your posts will appear here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsUnread;

  /// No description provided for @notificationsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Notification deleted'**
  String get notificationsDeleted;

  /// No description provided for @notificationsMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get notificationsMoreOptions;

  /// No description provided for @notificationsWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AbbAbiyo!'**
  String get notificationsWelcomeTitle;

  /// No description provided for @notificationsWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Add your farm to get weather alerts, or photograph a sick plant to get treatment advice.'**
  String get notificationsWelcomeBody;

  /// No description provided for @notificationsDiagnosisTitle.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis ready'**
  String get notificationsDiagnosisTitle;

  /// No description provided for @notificationsDiagnosisBody.
  ///
  /// In en, this message translates to:
  /// **'{disease} on {crop} · {percent} confidence'**
  String notificationsDiagnosisBody(
    String disease,
    String crop,
    String percent,
  );

  /// No description provided for @notificationsDiagnosisHealthyBody.
  ///
  /// In en, this message translates to:
  /// **'Your {crop} looks healthy · {percent} confidence'**
  String notificationsDiagnosisHealthyBody(String crop, String percent);

  /// No description provided for @notificationsCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'New activity on your post'**
  String get notificationsCommunityTitle;

  /// No description provided for @notificationsNewComments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new comment} other{{count} new comments}}'**
  String notificationsNewComments(int count);

  /// No description provided for @notificationsNewLikes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new like} other{{count} new likes}}'**
  String notificationsNewLikes(int count);

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String homeGreetingMorning(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String homeGreetingAfternoon(String name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String homeGreetingEvening(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what\'s happening on your farm'**
  String get homeSubtitle;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @homeActionDiagnose.
  ///
  /// In en, this message translates to:
  /// **'Diagnose crop'**
  String get homeActionDiagnose;

  /// No description provided for @homeActionAskAi.
  ///
  /// In en, this message translates to:
  /// **'Ask AI'**
  String get homeActionAskAi;

  /// No description provided for @homeRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Farming recommendations'**
  String get homeRecommendations;

  /// No description provided for @homeRecommendationsFor.
  ///
  /// In en, this message translates to:
  /// **'For {farm}'**
  String homeRecommendationsFor(String farm);

  /// No description provided for @homeRecommendationsLoading.
  ///
  /// In en, this message translates to:
  /// **'Preparing advice for your farm. This can take a few seconds…'**
  String get homeRecommendationsLoading;

  /// No description provided for @homeRecommendationsNoFarm.
  ///
  /// In en, this message translates to:
  /// **'Add your farm to get advice based on your season and weather.'**
  String get homeRecommendationsNoFarm;

  /// No description provided for @homeRecommendationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recommendations right now. Pull down to refresh later.'**
  String get homeRecommendationsEmpty;

  /// No description provided for @homeAiGenerated.
  ///
  /// In en, this message translates to:
  /// **'AI-generated'**
  String get homeAiGenerated;

  /// No description provided for @homeRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get homeRecentActivity;

  /// No description provided for @homeRecentEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get homeRecentEmptyTitle;

  /// No description provided for @homeRecentEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your diagnoses, questions and posts will show up here.'**
  String get homeRecentEmptyMessage;

  /// No description provided for @homeActivityDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Crop diagnosis'**
  String get homeActivityDiagnosis;

  /// No description provided for @homeActivityChat.
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get homeActivityChat;

  /// No description provided for @homeActivityPost.
  ///
  /// In en, this message translates to:
  /// **'Your post'**
  String get homeActivityPost;

  /// No description provided for @errorResetCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired. Check the SMS or request a new code.'**
  String get errorResetCodeInvalid;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a minute and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorSmsFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the SMS right now. Please try again later.'**
  String get errorSmsFailed;

  /// No description provided for @authResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendCode;

  /// Disabled resend button while the cooldown runs.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds} s'**
  String authResendCodeIn(int seconds);

  /// No description provided for @settingsTermsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get settingsTermsOfUse;

  /// No description provided for @legalAgreement.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to the {terms} and the {privacy}.'**
  String legalAgreement(String terms, String privacy);

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This version of Abbabiyo is no longer supported. Update the app to keep using it.'**
  String get updateRequiredMessage;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version of Abbabiyo is available.'**
  String get updateAvailable;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @errorCommunityBanned.
  ///
  /// In en, this message translates to:
  /// **'You can no longer post or comment in the community because of rule violations. Contact support if you think this is a mistake.'**
  String get errorCommunityBanned;

  /// No description provided for @moderationReportPost.
  ///
  /// In en, this message translates to:
  /// **'Report post'**
  String get moderationReportPost;

  /// No description provided for @moderationReportComment.
  ///
  /// In en, this message translates to:
  /// **'Report comment'**
  String get moderationReportComment;

  /// No description provided for @moderationReportUser.
  ///
  /// In en, this message translates to:
  /// **'Report user'**
  String get moderationReportUser;

  /// No description provided for @moderationReportQuestion.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get moderationReportQuestion;

  /// No description provided for @moderationReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or scam'**
  String get moderationReasonSpam;

  /// No description provided for @moderationReasonAbuse.
  ///
  /// In en, this message translates to:
  /// **'Harassment or hate'**
  String get moderationReasonAbuse;

  /// No description provided for @moderationReasonMisinformation.
  ///
  /// In en, this message translates to:
  /// **'False or dangerous advice'**
  String get moderationReasonMisinformation;

  /// No description provided for @moderationReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Sexual or violent content'**
  String get moderationReasonInappropriate;

  /// No description provided for @moderationReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get moderationReasonOther;

  /// No description provided for @moderationReportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get moderationReportDetailsHint;

  /// No description provided for @moderationReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get moderationReportSubmit;

  /// No description provided for @moderationReportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We will review this report.'**
  String get moderationReportSent;

  /// No description provided for @moderationBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get moderationBlock;

  /// No description provided for @moderationBlockUser.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String moderationBlockUser(String name);

  /// No description provided for @moderationBlockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String moderationBlockConfirmTitle(String name);

  /// No description provided for @moderationBlockConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see their posts and comments. They won\'t be told.'**
  String get moderationBlockConfirmMessage;

  /// No description provided for @moderationBlocked.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked.'**
  String moderationBlocked(String name);

  /// No description provided for @moderationUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get moderationUnblock;

  /// No description provided for @moderationUnblocked.
  ///
  /// In en, this message translates to:
  /// **'{name} is unblocked.'**
  String moderationUnblocked(String name);

  /// No description provided for @moderationBlockedUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get moderationBlockedUsersTitle;

  /// No description provided for @moderationBlockedUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get moderationBlockedUsersEmpty;

  /// No description provided for @moderationBlockedUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Block someone from the menu on their post or comment. You won\'t see what they write.'**
  String get moderationBlockedUsersHint;

  /// No description provided for @moderationUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get moderationUnderReview;

  /// No description provided for @moderationUnderReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Hidden from others after reports, until a moderator reviews it.'**
  String get moderationUnderReviewHint;

  /// No description provided for @guidelinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Community rules'**
  String get guidelinesTitle;

  /// No description provided for @guidelinesIntro.
  ///
  /// In en, this message translates to:
  /// **'The community is for farmers to help each other. Please agree to these rules before you post:'**
  String get guidelinesIntro;

  /// No description provided for @guidelinesRuleRespect.
  ///
  /// In en, this message translates to:
  /// **'Be respectful: no insults, threats, harassment or hate.'**
  String get guidelinesRuleRespect;

  /// No description provided for @guidelinesRuleSafe.
  ///
  /// In en, this message translates to:
  /// **'No sexual, violent or shocking content.'**
  String get guidelinesRuleSafe;

  /// No description provided for @guidelinesRuleSpam.
  ///
  /// In en, this message translates to:
  /// **'No spam, scams or advertising.'**
  String get guidelinesRuleSpam;

  /// No description provided for @guidelinesRuleAdvice.
  ///
  /// In en, this message translates to:
  /// **'Share honest advice. Never recommend unsafe pesticide use.'**
  String get guidelinesRuleAdvice;

  /// No description provided for @guidelinesRulePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Don\'t share other people\'s personal information or photos without permission.'**
  String get guidelinesRulePrivacy;

  /// No description provided for @guidelinesEnforcement.
  ///
  /// In en, this message translates to:
  /// **'Report anything that breaks these rules. Content that breaks them is removed, and users who post it are banned.'**
  String get guidelinesEnforcement;

  /// No description provided for @guidelinesReadTerms.
  ///
  /// In en, this message translates to:
  /// **'Read the full terms of use'**
  String get guidelinesReadTerms;

  /// No description provided for @guidelinesAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get guidelinesAgree;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// No description provided for @shareSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareSheetTitle;

  /// No description provided for @shareFormatText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get shareFormatText;

  /// No description provided for @shareFormatImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get shareFormatImage;

  /// No description provided for @shareTelegram.
  ///
  /// In en, this message translates to:
  /// **'Telegram'**
  String get shareTelegram;

  /// No description provided for @shareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @shareSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get shareSms;

  /// No description provided for @shareMoreApps.
  ///
  /// In en, this message translates to:
  /// **'More apps'**
  String get shareMoreApps;

  /// No description provided for @shareImageButton.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImageButton;

  /// No description provided for @shareImageHint.
  ///
  /// In en, this message translates to:
  /// **'Pick Telegram, WhatsApp or another app in the next step.'**
  String get shareImageHint;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share. Please try again.'**
  String get shareFailed;

  /// Last line of every shared text; url is the Google Play link of the app.
  ///
  /// In en, this message translates to:
  /// **'Sent from AbbAbiyo, the free AI farming assistant: {url}'**
  String shareFooter(String url);

  /// Footer of a shared image.
  ///
  /// In en, this message translates to:
  /// **'Get AbbAbiyo free on Google Play'**
  String get shareGetApp;

  /// No description provided for @shareAiDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI advice. Check with your local extension officer before using any chemical.'**
  String get shareAiDisclaimer;

  /// No description provided for @shareKindDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Crop diagnosis'**
  String get shareKindDiagnosis;

  /// No description provided for @shareKindTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get shareKindTreatment;

  /// No description provided for @shareKindAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer from AbbAbiyo AI'**
  String get shareKindAnswer;

  /// No description provided for @shareQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question: {question}'**
  String shareQuestion(String question);

  /// No description provided for @shareConfidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence: {percent}'**
  String shareConfidence(String percent);

  /// Shown on the home screen widget while nobody is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in to AbbAbiyo to see your farm\'s weather here.'**
  String get widgetSignedOut;

  /// Shown on the home screen widget when its data is too old; ↻ is the refresh button.
  ///
  /// In en, this message translates to:
  /// **'This weather is out of date. Tap ↻ to update it.'**
  String get widgetOutOfDate;

  /// No description provided for @calculatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer & seed calculator'**
  String get calculatorTitle;

  /// No description provided for @calculatorShortcutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Urea, NPS and seed for your field, from Ministry of Agriculture rates'**
  String get calculatorShortcutSubtitle;

  /// No description provided for @calculatorCrop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get calculatorCrop;

  /// No description provided for @calculatorFieldSize.
  ///
  /// In en, this message translates to:
  /// **'Field size'**
  String get calculatorFieldSize;

  /// No description provided for @calculatorAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get calculatorAreaLabel;

  /// No description provided for @calculatorHectares.
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get calculatorHectares;

  /// Traditional Ethiopian land measure (ጥማድ), the area a pair of oxen ploughs in a day.
  ///
  /// In en, this message translates to:
  /// **'Timad'**
  String get calculatorTimad;

  /// No description provided for @calculatorTimadNote.
  ///
  /// In en, this message translates to:
  /// **'1 timad is counted as ¼ hectare. Timad size differs between areas. If yours is different, enter the size in hectares.'**
  String get calculatorTimadNote;

  /// No description provided for @calculatorAreaInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a size greater than 0.'**
  String get calculatorAreaInvalid;

  /// No description provided for @calculatorAreaTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Enter a size up to {max}.'**
  String calculatorAreaTooLarge(String max);

  /// No description provided for @calculatorFieldCondition.
  ///
  /// In en, this message translates to:
  /// **'Your field'**
  String get calculatorFieldCondition;

  /// No description provided for @calculatorSeedType.
  ///
  /// In en, this message translates to:
  /// **'Sowing method or seed size'**
  String get calculatorSeedType;

  /// No description provided for @calculatorEnterArea.
  ///
  /// In en, this message translates to:
  /// **'Enter your field size to see how much you need.'**
  String get calculatorEnterArea;

  /// No description provided for @calculatorResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'What you need'**
  String get calculatorResultsTitle;

  /// No description provided for @calculatorSeed.
  ///
  /// In en, this message translates to:
  /// **'Seed'**
  String get calculatorSeed;

  /// No description provided for @calculatorNps.
  ///
  /// In en, this message translates to:
  /// **'NPS fertilizer'**
  String get calculatorNps;

  /// No description provided for @calculatorUrea.
  ///
  /// In en, this message translates to:
  /// **'Urea fertilizer'**
  String get calculatorUrea;

  /// No description provided for @calculatorKg.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg'**
  String calculatorKg(String amount);

  /// No description provided for @calculatorGrams.
  ///
  /// In en, this message translates to:
  /// **'{amount} g'**
  String calculatorGrams(String amount);

  /// No description provided for @calculatorKgPerHectare.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg per hectare'**
  String calculatorKgPerHectare(String amount);

  /// No description provided for @calculatorBags.
  ///
  /// In en, this message translates to:
  /// **'About {count} bags of 50 kg'**
  String calculatorBags(String count);

  /// No description provided for @calculatorUreaNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Not needed for this crop'**
  String get calculatorUreaNotNeeded;

  /// No description provided for @calculatorWhenToApply.
  ///
  /// In en, this message translates to:
  /// **'When to apply'**
  String get calculatorWhenToApply;

  /// No description provided for @calculatorSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String calculatorSourceLabel(String source);

  /// No description provided for @calculatorDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'These are the Ministry of Agriculture\'s general rates for areas without a local recommendation. If your woreda has a soil-test recommendation, or your extension officer gives you different rates, use those.'**
  String get calculatorDisclaimer;

  /// No description provided for @cropTeff.
  ///
  /// In en, this message translates to:
  /// **'Teff'**
  String get cropTeff;

  /// No description provided for @cropWheat.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get cropWheat;

  /// No description provided for @cropMaize.
  ///
  /// In en, this message translates to:
  /// **'Maize'**
  String get cropMaize;

  /// No description provided for @cropSorghum.
  ///
  /// In en, this message translates to:
  /// **'Sorghum'**
  String get cropSorghum;

  /// No description provided for @cropFabaBean.
  ///
  /// In en, this message translates to:
  /// **'Faba bean'**
  String get cropFabaBean;

  /// No description provided for @cropFieldPea.
  ///
  /// In en, this message translates to:
  /// **'Field pea'**
  String get cropFieldPea;

  /// No description provided for @cropChickpea.
  ///
  /// In en, this message translates to:
  /// **'Chickpea'**
  String get cropChickpea;

  /// No description provided for @cropLentil.
  ///
  /// In en, this message translates to:
  /// **'Lentil'**
  String get cropLentil;

  /// No description provided for @cropHaricotBean.
  ///
  /// In en, this message translates to:
  /// **'Haricot bean'**
  String get cropHaricotBean;

  /// No description provided for @calcTeffBlackSoil.
  ///
  /// In en, this message translates to:
  /// **'Black (koticha) or alluvial soil'**
  String get calcTeffBlackSoil;

  /// No description provided for @calcTeffRedSoil.
  ///
  /// In en, this message translates to:
  /// **'Red or gombore soil'**
  String get calcTeffRedSoil;

  /// No description provided for @calcTeffAfterPulse.
  ///
  /// In en, this message translates to:
  /// **'After a pulse crop such as faba bean or field pea, with its stubble left in the field'**
  String get calcTeffAfterPulse;

  /// No description provided for @calcWheatBlackSoil.
  ///
  /// In en, this message translates to:
  /// **'Black (koticha) soil, sown on broad beds'**
  String get calcWheatBlackSoil;

  /// No description provided for @calcWheatRedSoil.
  ///
  /// In en, this message translates to:
  /// **'Red (light) soil, sown in rows'**
  String get calcWheatRedSoil;

  /// No description provided for @calcMaizeOromiaSouth.
  ///
  /// In en, this message translates to:
  /// **'Enough rain, mid-altitude or lowland, in Oromia or the southern regions'**
  String get calcMaizeOromiaSouth;

  /// No description provided for @calcMaizeAmhara.
  ///
  /// In en, this message translates to:
  /// **'Enough rain, mid-altitude or lowland, in Amhara'**
  String get calcMaizeAmhara;

  /// No description provided for @calcMaizeDryAreas.
  ///
  /// In en, this message translates to:
  /// **'Low-rainfall areas'**
  String get calcMaizeDryAreas;

  /// No description provided for @calcFabaMostSoils.
  ///
  /// In en, this message translates to:
  /// **'Most soils'**
  String get calcFabaMostSoils;

  /// No description provided for @calcFabaAcidSoil.
  ///
  /// In en, this message translates to:
  /// **'Acidic soil, as around Welmera or Debre Markos'**
  String get calcFabaAcidSoil;

  /// No description provided for @calcTeffHandSowing.
  ///
  /// In en, this message translates to:
  /// **'Broadcast, or sown in rows by hand'**
  String get calcTeffHandSowing;

  /// No description provided for @calcTeffRowPlanter.
  ///
  /// In en, this message translates to:
  /// **'Sown with a row planter machine'**
  String get calcTeffRowPlanter;

  /// No description provided for @calcSmallSeeds.
  ///
  /// In en, this message translates to:
  /// **'Small-seeded variety'**
  String get calcSmallSeeds;

  /// No description provided for @calcMediumSeeds.
  ///
  /// In en, this message translates to:
  /// **'Medium-seeded variety'**
  String get calcMediumSeeds;

  /// No description provided for @calcLargeSeeds.
  ///
  /// In en, this message translates to:
  /// **'Large-seeded variety'**
  String get calcLargeSeeds;

  /// No description provided for @calcMediumOrLargeSeeds.
  ///
  /// In en, this message translates to:
  /// **'Medium- or large-seeded variety'**
  String get calcMediumOrLargeSeeds;

  /// No description provided for @calcSourceTeff.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture, Teff Production Package (February 2024)'**
  String get calcSourceTeff;

  /// No description provided for @calcSourceMaize.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture, Rain-fed and Irrigated Maize Production Package (September 2023)'**
  String get calcSourceMaize;

  /// No description provided for @calcSourceSorghum.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture, Sorghum Production Manual (February 2024)'**
  String get calcSourceSorghum;

  /// No description provided for @calcSourcePulses.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture, Pulse Crops Production Package (February 2024)'**
  String get calcSourcePulses;

  /// No description provided for @calcSourceCropPackage.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Agriculture and Livestock Resources, Crop Production Package (June 2018)'**
  String get calcSourceCropPackage;

  /// No description provided for @calcTimingTeff.
  ///
  /// In en, this message translates to:
  /// **'Put all the NPS in the furrow at sowing. Give half the urea 15–18 days after the teff comes up, after the first weeding, and the other half 35–40 days after it comes up.'**
  String get calcTimingTeff;

  /// No description provided for @calcTimingWheat.
  ///
  /// In en, this message translates to:
  /// **'Put all the NPS in at sowing. Give one third of the urea at sowing, and two thirds 30–35 days after sowing, after weeding.'**
  String get calcTimingWheat;

  /// No description provided for @calcTimingMaize.
  ///
  /// In en, this message translates to:
  /// **'Put all the NPS in at sowing, beside the seed without touching it. Medium and late varieties: one third of the urea 20–25 days after sowing and two thirds at 40–45 days. Early varieties in low-rainfall areas: half at 20–25 days and half at 40–45 days. Weed before adding urea, and add it only when the soil is moist.'**
  String get calcTimingMaize;

  /// No description provided for @calcTimingSorghum.
  ///
  /// In en, this message translates to:
  /// **'Put all the NPS in at sowing. When the soil is moist, give half the urea at sowing and half after the second weeding, 35–40 days later.'**
  String get calcTimingSorghum;

  /// No description provided for @calcTimingPulse.
  ///
  /// In en, this message translates to:
  /// **'Put all the NPS in at sowing. Pulses make their own nitrogen, so they usually don\'t need urea.'**
  String get calcTimingPulse;

  /// No description provided for @calcExtraUreaFabaBean.
  ///
  /// In en, this message translates to:
  /// **'On very poor soil, if the crop looks weak, you can add {amount} of urea at the first cultivation, about 4 weeks after it comes up.'**
  String calcExtraUreaFabaBean(String amount);

  /// No description provided for @calcExtraUreaHaricotBean.
  ///
  /// In en, this message translates to:
  /// **'On very poor soil sown without inoculant (rhizobium), if the leaves turn yellow, add {amount} of urea 15–21 days after sowing.'**
  String calcExtraUreaHaricotBean(String amount);

  /// No description provided for @calcTimingPulseLowFertility.
  ///
  /// In en, this message translates to:
  /// **'The Ministry gives this NPS rate for low-fertility soils. Put all of it in at sowing. Pulses make their own nitrogen, so they usually don\'t need urea.'**
  String get calcTimingPulseLowFertility;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en', 'om'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
    case 'om':
      return AppLocalizationsOm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
