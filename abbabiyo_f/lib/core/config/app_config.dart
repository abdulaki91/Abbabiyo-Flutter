import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runtime configuration, supplied at build time with `--dart-define`
/// (or `--dart-define-from-file=config/<env>.json`).
///
/// | Define               | Default                                   |
/// |----------------------|-------------------------------------------|
/// | `API_BASE_URL`       | `https://abbabiyo-backend.abdulaki.com`   |
/// | `USE_MOCK_DATA`      | `false`                                   |
/// | `DISEASE_DETECTOR_URL` | Hugging Face corn classifier            |
/// | `OPEN_METEO_BASE_URL`| `https://api.open-meteo.com/v1`           |
final class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    required this.useMockData,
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
        defaultValue: 'https://abbabiyo-backend.abdulaki.com',
      ),
      useMockData: bool.fromEnvironment('USE_MOCK_DATA'),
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

  /// When true every repository uses its mock implementation, so the app
  /// runs without a backend (demos, UI work, widget tests).
  final bool useMockData;

  /// Third-party maize disease classifier (multipart field `file`).
  final String diseaseDetectorUrl;

  /// Open-Meteo forecast API used for current weather and forecasts.
  final String openMeteoBaseUrl;

  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Gemini-backed endpoints are slow; they get a longer receive timeout.
  final Duration aiReceiveTimeout;

  String get apiUrl => '${_trimTrailingSlash(apiBaseUrl)}/api';

  static String _trimTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}

/// Overridden in tests; defaults to the compile-time environment.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
