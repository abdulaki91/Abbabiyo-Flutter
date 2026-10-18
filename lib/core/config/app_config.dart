import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runtime configuration, supplied at build time with `--dart-define`
/// (or `--dart-define-from-file=config/<env>.json`).
///
/// | Define                 | Default                                 |
/// |------------------------|-----------------------------------------|
/// | `API_BASE_URL`         | [productionApiBaseUrl] (hosted backend) |
/// | `DISEASE_DETECTOR_URL` | Hugging Face corn classifier            |
/// | `OPEN_METEO_BASE_URL`  | `https://api.open-meteo.com/v1`         |
///
/// To use a backend running on this computer instead:
/// `--dart-define=API_BASE_URL=http://10.0.2.2:6000` on the Android emulator
/// (its address for the host machine), the computer's LAN address on a
/// physical phone.
final class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.diseaseDetectorUrl,
    required this.openMeteoBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
    this.aiReceiveTimeout = const Duration(seconds: 60),
  });

  factory AppConfig.fromEnvironment() {
    return const AppConfig(
      apiBaseUrl: String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: productionApiBaseUrl,
      ),
      diseaseDetectorUrl: String.fromEnvironment(
        'DISEASE_DETECTOR_URL',
        defaultValue:
            'https://yordanostefera-corndiseasedetector.hf.space/predict',
      ),
      openMeteoBaseUrl: String.fromEnvironment(
        'OPEN_METEO_BASE_URL',
        defaultValue: 'https://api.open-meteo.com/v1',
      ),
    );
  }

  /// Backend origin without a trailing slash, e.g. `https://host`.
  /// REST endpoints live under [apiUrl].
  final String apiBaseUrl;

  /// Third-party maize disease classifier (multipart field `file`).
  final String diseaseDetectorUrl;

  /// Open-Meteo forecast API used for current weather and forecasts.
  final String openMeteoBaseUrl;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Gemini-backed endpoints are slow; they get a longer receive timeout.
  final Duration aiReceiveTimeout;

  String get apiUrl => '${_trimTrailingSlash(apiBaseUrl)}/api';

  /// Privacy policy page served by the backend (also the store listing's
  /// privacy policy URL).
  String get privacyPolicyUrl => '${_trimTrailingSlash(apiBaseUrl)}/privacy';

  /// Terms of use and community rules, accepted when registering.
  String get termsUrl => '${_trimTrailingSlash(apiBaseUrl)}/terms';

  /// The hosted backend (Backend/ deployed on cPanel).
  static const productionApiBaseUrl = 'https://abbabiyo-backe.abdulaki.com';

  /// The app's Play Store listing, added to everything a farmer shares.
  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.abdulaki.Abbabiyo';

  static String _trimTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}

/// Overridden in tests; defaults to the compile-time environment.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
