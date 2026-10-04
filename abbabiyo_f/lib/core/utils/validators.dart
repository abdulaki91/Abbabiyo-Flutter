import '../l10n/l10n.dart';

/// Form validators returning localized messages (or null when valid).
/// Rules follow the backend and the previous app (see CONTRACT.md).
final class Validators {
  const Validators(this._l10n);

  final AppLocalizations _l10n;

  static final _localPhone = RegExp(r'^0[79]\d{8}$');

  String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? _l10n.validationRequired : null;

  String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return _l10n.validationRequired;
    return isValidPhone(value) ? null : _l10n.validationPhoneInvalid;
  }

  String? password(String? value) {
    if (value == null || value.isEmpty) return _l10n.validationRequired;
    return value.length < 6 ? _l10n.validationPasswordTooShort : null;
  }

  String? Function(String?) confirmPassword(String Function() original) =>
      (value) {
        if (value == null || value.isEmpty) return _l10n.validationRequired;
        return value == original() ? null : _l10n.validationPasswordsDontMatch;
      };

  String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return _l10n.validationRequired;
    return trimmed.length < 2 ? _l10n.validationNameTooShort : null;
  }

  String? Function(String?) maxLength(int max, {bool required = true}) =>
      (value) {
        final trimmed = value?.trim() ?? '';
        if (required && trimmed.isEmpty) return _l10n.validationRequired;
        return trimmed.length > max ? _l10n.validationTooLong(max) : null;
      };

  String? Function(String?) numberInRange(num min, num max) => (value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return _l10n.validationRequired;
    final number = num.tryParse(trimmed);
    if (number == null) return _l10n.validationInvalidNumber;
    if (number < min || number > max) {
      return _l10n.validationOutOfRange('$min', '$max');
    }
    return null;
  };

  /// True for Ethiopian mobile numbers in local (`09…`/`07…`) or
  /// international (`+2519…`, `2519…`) form, ignoring spaces and dashes.
  static bool isValidPhone(String value) =>
      _localPhone.hasMatch(normalizePhone(value));

  /// Normalizes to the local `09XXXXXXXX` form the backend stores (the
  /// backend compares phone numbers as exact strings).
  static String normalizePhone(String value) {
    var digits = value.replaceAll(RegExp(r'[\s\-()]'), '');
    if (digits.startsWith('+')) digits = digits.substring(1);
    if (digits.startsWith('251') && digits.length == 12) {
      digits = '0${digits.substring(3)}';
    } else if (digits.length == 9 && (digits[0] == '9' || digits[0] == '7')) {
      digits = '0$digits';
    }
    return digits;
  }
}
