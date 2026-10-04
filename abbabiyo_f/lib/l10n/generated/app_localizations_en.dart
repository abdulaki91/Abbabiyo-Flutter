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
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOk => 'OK';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonNoResults => 'No results found';

  @override
  String get commonCamera => 'Camera';

  @override
  String get commonGallery => 'Gallery';

  @override
  String get commonChoosePhoto => 'Choose a photo';

  @override
  String get commonTakePhoto => 'Take a photo';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonCopied => 'Copied to clipboard';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get commonShowMore => 'Show more';

  @override
  String get commonShowLess => 'Show less';

  @override
  String commonUpdatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String get commonDemoMode => 'Demo mode: showing sample data';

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
  String get errorFeatureUnavailable => 'This feature isn\'t available yet.';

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
}
