/// Machine-readable reasons a backend or network call failed.
///
/// The AbbAbiyo backend reports most business errors as HTTP 500 with an
/// English message, so [ApiErrorMapper] derives these codes from the status
/// and the message text. The UI turns a code into localized text with
/// `context.errorMessage(error)`.
enum ApiErrorCode {
  network,
  timeout,
  cancelled,
  unauthorized,
  forbidden,
  notFound,
  validation,
  invalidCredentials,
  phoneAlreadyRegistered,
  currentPasswordIncorrect,
  passwordChangeUnavailable,
  aiQuotaExceeded,
  aiRateLimited,
  aiUnavailable,
  aiFailed,
  invalidImage,
  imageTooLarge,
  farmCoordinatesMissing,
  featureUnavailable,
  locationPermissionDenied,
  locationServiceDisabled,
  server,
  unknown,
}

/// The single exception type thrown by repositories.
final class ApiException implements Exception {
  const ApiException(
    this.code, {
    this.message,
    this.statusCode,
    this.cause,
  });

  /// Thrown by API implementations of features the backend does not support.
  const ApiException.featureUnavailable([String? message])
    : this(ApiErrorCode.featureUnavailable, message: message);

  final ApiErrorCode code;

  /// Original (English) server message, for logs and debugging only.
  /// Never show it to users directly.
  final String? message;
  final int? statusCode;
  final Object? cause;

  bool get isUnauthorized => code == ApiErrorCode.unauthorized;

  bool get isAiError => switch (code) {
    ApiErrorCode.aiQuotaExceeded ||
    ApiErrorCode.aiRateLimited ||
    ApiErrorCode.aiUnavailable ||
    ApiErrorCode.aiFailed => true,
    _ => false,
  };

  @override
  String toString() =>
      'ApiException($code, status: $statusCode, message: $message)';
}

/// Maps the backend's status + message pairs to [ApiErrorCode]s.
/// See CONTRACT.md §0 / docs/BACKEND_INTEGRATION.md.
abstract final class ApiErrorMapper {
  static ApiErrorCode fromResponse(int? status, String? message) {
    final text = (message ?? '').toLowerCase();

    if (status == 401) return ApiErrorCode.unauthorized;
    if (text == 'invalid phone number' || text == 'wrong password') {
      return ApiErrorCode.invalidCredentials;
    }
    if (text.contains('phone number already exists') ||
        text.contains('duplicate entry')) {
      return ApiErrorCode.phoneAlreadyRegistered;
    }
    if (text.contains('current password is incorrect')) {
      return ApiErrorCode.currentPasswordIncorrect;
    }
    if (text.contains('hashpassword is not a function')) {
      return ApiErrorCode.passwordChangeUnavailable;
    }
    if (status == 429) {
      return text.contains('quota')
          ? ApiErrorCode.aiQuotaExceeded
          : ApiErrorCode.aiRateLimited;
    }
    if (text.startsWith('ai service encountered an error')) {
      return ApiErrorCode.aiFailed;
    }
    if (status == 503 || text.startsWith('ai service')) {
      return ApiErrorCode.aiUnavailable;
    }
    if (text.contains('only image files') ||
        text.contains('unexpected field in file upload')) {
      return ApiErrorCode.invalidImage;
    }
    if (text.contains('file size too large') || status == 413) {
      return ApiErrorCode.imageTooLarge;
    }
    if (text.contains('coordinates are missing')) {
      return ApiErrorCode.farmCoordinatesMissing;
    }
    if (text.startsWith('unauthorized to')) return ApiErrorCode.forbidden;
    if (text.contains('not found')) return ApiErrorCode.notFound;
    if (status == 403) return ApiErrorCode.forbidden;
    if (status == 404) return ApiErrorCode.notFound;
    if (status == 400 || status == 422) return ApiErrorCode.validation;
    if (status != null && status >= 500) return ApiErrorCode.server;
    return ApiErrorCode.unknown;
  }
}
