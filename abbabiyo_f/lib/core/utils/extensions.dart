import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../network/api_exception.dart';
import '../theme/app_semantic_colors.dart';
import 'ethiopian_calendar.dart';
import 'validators.dart';

extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  double get screenWidth => MediaQuery.sizeOf(this).width;
}

extension ValidatorsContext on BuildContext {
  Validators get validators => Validators(l10n);
}

extension ErrorMessageContext on BuildContext {
  /// Localized, user-friendly text for any error thrown by a repository.
  String errorMessage(Object? error) {
    final l10n = this.l10n;
    if (error is! ApiException) return l10n.errorUnknown;
    return switch (error.code) {
      ApiErrorCode.network => l10n.errorNetwork,
      ApiErrorCode.timeout => l10n.errorTimeout,
      ApiErrorCode.cancelled => l10n.errorUnknown,
      ApiErrorCode.unauthorized => l10n.errorUnauthorized,
      ApiErrorCode.forbidden => l10n.errorForbidden,
      ApiErrorCode.notFound => l10n.errorNotFound,
      ApiErrorCode.validation => l10n.errorValidation,
      ApiErrorCode.invalidCredentials => l10n.errorInvalidCredentials,
      ApiErrorCode.phoneAlreadyRegistered => l10n.errorPhoneAlreadyRegistered,
      ApiErrorCode.currentPasswordIncorrect =>
        l10n.errorCurrentPasswordIncorrect,
      ApiErrorCode.passwordChangeUnavailable =>
        l10n.errorPasswordChangeUnavailable,
      ApiErrorCode.resetCodeInvalid => l10n.errorResetCodeInvalid,
      ApiErrorCode.tooManyRequests => l10n.errorTooManyRequests,
      ApiErrorCode.smsFailed => l10n.errorSmsFailed,
      ApiErrorCode.aiQuotaExceeded => l10n.errorAiQuotaExceeded,
      ApiErrorCode.aiRateLimited => l10n.errorAiRateLimited,
      ApiErrorCode.aiUnavailable => l10n.errorAiUnavailable,
      ApiErrorCode.aiFailed => l10n.errorAiFailed,
      ApiErrorCode.invalidImage => l10n.errorInvalidImage,
      ApiErrorCode.imageTooLarge => l10n.errorImageTooLarge,
      ApiErrorCode.farmCoordinatesMissing => l10n.errorFarmCoordinatesMissing,
      ApiErrorCode.communityBanned => l10n.errorCommunityBanned,
      ApiErrorCode.locationPermissionDenied =>
        l10n.errorLocationPermissionDenied,
      ApiErrorCode.locationServiceDisabled => l10n.errorLocationServiceDisabled,
      ApiErrorCode.server => l10n.errorServer,
      ApiErrorCode.unknown => l10n.errorUnknown,
    };
  }

  /// Icon matching the kind of error (used by `ErrorView`).
  IconData errorIcon(Object? error) {
    if (error is! ApiException) return Icons.error_outline_rounded;
    return switch (error.code) {
      ApiErrorCode.network => Icons.wifi_off_rounded,
      ApiErrorCode.timeout => Icons.hourglass_empty_rounded,
      ApiErrorCode.unauthorized => Icons.lock_outline_rounded,
      ApiErrorCode.notFound => Icons.search_off_rounded,
      ApiErrorCode.aiQuotaExceeded ||
      ApiErrorCode.aiRateLimited ||
      ApiErrorCode.aiUnavailable ||
      ApiErrorCode.aiFailed => Icons.smart_toy_outlined,
      ApiErrorCode.locationPermissionDenied ||
      ApiErrorCode.locationServiceDisabled => Icons.location_off_outlined,
      _ => Icons.error_outline_rounded,
    };
  }
}

extension SeasonLabel on EthiopianSeason {
  String label(AppLocalizations l10n) => switch (this) {
    EthiopianSeason.bega => l10n.seasonBega,
    EthiopianSeason.belg => l10n.seasonBelg,
    EthiopianSeason.kiremt => l10n.seasonKiremt,
    EthiopianSeason.meher => l10n.seasonMeher,
  };

  IconData get icon => switch (this) {
    EthiopianSeason.bega => Icons.wb_sunny_outlined,
    EthiopianSeason.belg => Icons.grain_rounded,
    EthiopianSeason.kiremt => Icons.water_drop_outlined,
    EthiopianSeason.meher => Icons.agriculture_outlined,
  };
}

extension StringX on String {
  /// First word of a name, for greetings ("Abebe Kebede" → "Abebe").
  String get firstWord {
    final trimmed = trim();
    final space = trimmed.indexOf(' ');
    return space == -1 ? trimmed : trimmed.substring(0, space);
  }

  /// Up to two uppercase initials, for avatars.
  String get initials {
    final parts = trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }
}
