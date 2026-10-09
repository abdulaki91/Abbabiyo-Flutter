import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_info.dart';
import '../network/api_client.dart';
import '../network/json.dart';
import '../storage/key_value_store.dart';

/// The backend's update policy (`GET /api/app/config`).
@immutable
final class AppUpdatePolicy {
  const AppUpdatePolicy({
    this.minBuild = 0,
    this.latestBuild = 0,
    this.latestVersion = '',
    this.updateUrl = '',
  });

  factory AppUpdatePolicy.fromJson(JsonMap json) => AppUpdatePolicy(
    minBuild: json.readInt('minBuild'),
    latestBuild: json.readInt('latestBuild'),
    latestVersion: json.readString('latestVersion'),
    updateUrl: json.readString('updateUrl'),
  );

  /// Builds below this one can no longer be used.
  final int minBuild;

  /// The newest build in the store.
  final int latestBuild;
  final String latestVersion;

  /// Store page of the app.
  final String updateUrl;
}

enum AppUpdateStatus {
  upToDate,

  /// A newer build is in the store (dismissible banner).
  available,

  /// This build is below the minimum: the app is blocked until updated.
  required,
}

@immutable
final class AppUpdateState {
  const AppUpdateState(this.status, [this.policy = const AppUpdatePolicy()]);

  static const upToDate = AppUpdateState(AppUpdateStatus.upToDate);

  final AppUpdateStatus status;
  final AppUpdatePolicy policy;
}

abstract interface class AppUpdateRepository {
  Future<AppUpdatePolicy> fetchPolicy();
}

final class ApiAppUpdateRepository implements AppUpdateRepository {
  ApiAppUpdateRepository(this._client);

  final ApiClient _client;

  @override
  Future<AppUpdatePolicy> fetchPolicy() async => AppUpdatePolicy.fromJson(
    asJsonMap(
      await _client.get(
        '/app/config',
        authenticated: false,
        receiveTimeout: const Duration(seconds: 10),
      ),
    ),
  );
}

final appUpdateRepositoryProvider = Provider<AppUpdateRepository>(
  (ref) => ApiAppUpdateRepository(ref.watch(apiClientProvider)),
);

/// Checked once per app start. Any failure (offline, older backend without
/// the endpoint) counts as up to date: the check must never block the app.
final appUpdateProvider = FutureProvider<AppUpdateState>((ref) async {
  final build = ref.watch(appInfoProvider).buildNumber;
  if (build <= 0) return AppUpdateState.upToDate;
  try {
    final policy = await ref.watch(appUpdateRepositoryProvider).fetchPolicy();
    if (build < policy.minBuild && policy.updateUrl.isNotEmpty) {
      return AppUpdateState(AppUpdateStatus.required, policy);
    }
    if (build < policy.latestBuild && policy.updateUrl.isNotEmpty) {
      return AppUpdateState(AppUpdateStatus.available, policy);
    }
  } on Object {
    // Treated as up to date.
  }
  return AppUpdateState.upToDate;
});

/// The newest build whose "update available" banner the user closed; the
/// banner returns when an even newer build is released.
final class DismissedUpdateNotifier extends Notifier<int> {
  static const _key = 'update.dismissedBuild';

  @override
  int build() => ref.watch(keyValueStoreProvider).getInt(_key) ?? 0;

  Future<void> dismiss(int build) async {
    state = build;
    await ref.read(keyValueStoreProvider).setInt(_key, build);
  }
}

final dismissedUpdateProvider = NotifierProvider<DismissedUpdateNotifier, int>(
  DismissedUpdateNotifier.new,
);
