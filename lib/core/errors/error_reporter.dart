import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show NetworkImageLoadException;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../config/app_info.dart';
import '../network/api_exception.dart';
import '../settings/app_settings.dart';
import '../storage/key_value_store.dart';
import '../storage/session_store.dart';

/// Sends unexpected errors to the backend (`POST /api/app/errors`), where
/// they appear on the admin page grouped by error and app build.
///
/// * Expected failures are not reported: [ApiException]s (shown to the user
///   as messages), Dio transport errors and failed image downloads.
/// * Each distinct error is sent once per app session, at most
///   [maxPerSession] in total, so an error repeated on every frame cannot
///   flood the server.
/// * Reports that cannot be sent (offline) are kept, up to [maxQueued], and
///   sent on the next start.
/// * Off in debug builds (errors are printed instead) unless
///   `--dart-define=ERROR_REPORTING=true`.
///
/// Release builds are obfuscated: stack traces are readable with
/// `flutter symbolize` and the build's symbols (docs/RELEASE.md).
final class ErrorReporter {
  ErrorReporter({
    required this._dio,
    required this._store,
    required this.appInfo,
    required this._token,
    required this._languageCode,
    this.enabled = enabledByDefault,
  });

  static const enabledByDefault = bool.fromEnvironment(
    'ERROR_REPORTING',
    defaultValue: !kDebugMode,
  );
  static const maxPerSession = 15;
  static const maxQueued = 20;
  static const _queueKey = 'errors.queue';

  final Dio _dio;
  final KeyValueStore _store;
  final AppInfo appInfo;
  final String? Function() _token;
  final String Function() _languageCode;
  final bool enabled;

  final _seen = <String>{};
  var _reportedThisSession = 0;
  final _inFlight = <Future<void>>{};

  /// Completes when the reports being sent are done (tests).
  @visibleForTesting
  Future<void> idle() => Future.wait([..._inFlight]);

  /// Whether [error] is a bug worth reporting rather than an expected
  /// failure the app already handles.
  static bool isReportable(Object error) => switch (error) {
    ApiException() || DioException() || NetworkImageLoadException() => false,
    _ => true,
  };

  /// For `FlutterError.onError` (build, layout and paint errors).
  void reportFlutterError(FlutterErrorDetails details) => report(
    details.exception,
    details.stack,
    context: details.context?.toDescription(),
    library: details.library,
  );

  /// Reports [error] in the background. Never throws.
  void report(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? context,
    String? library,
  }) {
    try {
      if (!isReportable(error)) return;
      final payload = _payload(
        error,
        stack,
        fatal: fatal,
        context: [?library, ?context].join(': '),
      );
      final key =
          '${payload['errorType']}|${payload['message']}|'
          '${_firstFrame(payload['stack'] as String?)}';
      if (!_seen.add(key) || _reportedThisSession >= maxPerSession) return;
      _reportedThisSession++;

      if (!enabled) {
        debugPrint('ErrorReporter (not sent): ${payload['message']}');
        return;
      }
      final sending = _send(payload);
      _inFlight.add(sending);
      unawaited(sending.whenComplete(() => _inFlight.remove(sending)));
    } on Object catch (e) {
      debugPrint('ErrorReporter failed: $e');
    }
  }

  /// Sends reports kept from earlier sessions.
  Future<void> flushQueue() async {
    if (!enabled) return;
    final queued = _readQueue();
    if (queued.isEmpty) return;
    await _store.remove(_queueKey);
    for (final payload in queued) {
      await _send(payload);
    }
  }

  Map<String, Object?> _payload(
    Object error,
    StackTrace? stack, {
    required bool fatal,
    required String context,
  }) {
    String osVersion;
    try {
      osVersion = Platform.operatingSystemVersion;
    } on Object {
      osVersion = '';
    }
    return {
      'errorType': error.runtimeType.toString(),
      'message': _truncate(error.toString(), 1000),
      'stack': _truncate(stack?.toString() ?? '', 16000),
      'context': _truncate(context, 300),
      'fatal': fatal,
      'appVersion': appInfo.version,
      'buildNumber': '${appInfo.buildNumber}',
      'platform': defaultTargetPlatform.name,
      'osVersion': _truncate(osVersion, 160),
      'locale': _languageCode(),
    };
  }

  Future<void> _send(Map<String, Object?> payload) async {
    final token = _token();
    try {
      await _dio.post<Object?>(
        '/app/errors',
        data: payload,
        options: Options(
          headers: {'Authorization': ?(token == null ? null : 'Bearer $token')},
        ),
      );
    } on Object {
      await _enqueue(payload);
    }
  }

  Future<void> _enqueue(Map<String, Object?> payload) async {
    try {
      final queue = [..._readQueue(), payload];
      final kept = queue.length > maxQueued
          ? queue.sublist(queue.length - maxQueued)
          : queue;
      await _store.setString(_queueKey, jsonEncode(kept));
    } on Object {
      // Storage unavailable: drop the report.
    }
  }

  List<Map<String, Object?>> _readQueue() {
    final raw = _store.getString(_queueKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      return [
        for (final item in jsonDecode(raw) as List<Object?>)
          if (item is Map<String, Object?>) item,
      ];
    } on Object {
      return const [];
    }
  }

  static String _truncate(String value, int max) =>
      value.length <= max ? value : value.substring(0, max);

  static String _firstFrame(String? stack) {
    if (stack == null) return '';
    for (final line in const LineSplitter().convert(stack)) {
      final trimmed = line.trim();
      if (trimmed.startsWith('#')) {
        // Absolute addresses change on every run of an obfuscated build.
        return trimmed.replaceFirst(RegExp(r'abs [0-9a-f]+\s*'), '');
      }
    }
    return '';
  }
}

final errorReporterProvider = Provider<ErrorReporter>((ref) {
  final config = ref.watch(appConfigProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/json'},
    ),
  );
  ref.onDispose(dio.close);
  return ErrorReporter(
    dio: dio,
    store: ref.watch(keyValueStoreProvider),
    appInfo: ref.watch(appInfoProvider),
    token: () => ref.read(tokenHolderProvider).token,
    languageCode: () => ref.read(appSettingsProvider).language.code,
  );
});
