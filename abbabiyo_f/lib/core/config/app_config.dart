import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Runtime configuration, supplied at build time with `--dart-define`
/// (or `--dart-define-from-file=config/<env>.json`).
///
/// | Define                 | Default                                     |
/// |------------------------|---------------------------------------------|
/// | `API_BASE_URL`         | release: [productionApiBaseUrl]; debug and  |
/// |                        | profile: the local backend (see below)      |
/// | `DISEASE_DETECTOR_URL` | Hugging Face corn classifier                |
/// | `OPEN_METEO_BASE_URL`  | `https://api.open-meteo.com/v1`             |
///
/// The local backend default is `http://10.0.2.2:6000` on Android (the
/// emulator's address for the host machine) and `http://localhost:6000`
/// elsewhere. A physical phone needs the computer's LAN address, e.g.
/// `--dart-define=API_BASE_URL=http://192.168.1.10:6000`.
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
    const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
    return AppConfig(
      apiBaseUrl: apiBaseUrl.isNotEmpty ? apiBaseUrl : _defaultApiBaseUrl(),
      diseaseDetectorUrl: const String.fromEnvironment(
        'DISEASE_DETECTOR_URL',
        defaultValue:
            'https://yordanostefera-corndiseasedetector.hf.space/predict',
      ),
      openMeteoBaseUrl: const String.fromEnvironment(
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

  static const productionApiBaseUrl = 'https://abbabiyo-backend.abdulaki.com';

  /// Port of the local backend (`PORT` in Backend/.env).
  static const localApiPort = 6000;

  static String _defaultApiBaseUrl() {
    if (kReleaseMode) return productionApiBaseUrl;
    final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : 'localhost';
    return 'http://$host:$localApiPort';
  }

  static String _trimTrailingSlash(String value) =>
      value.endsWith('/') ? value.substring(0, value.length - 1) : value;
}

/// Overridden in tests; defaults to the compile-time environment.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);
