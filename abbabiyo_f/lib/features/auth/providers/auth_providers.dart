import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/json.dart';
import '../../../core/storage/session_store.dart';
import '../data/auth_api_repository.dart';
import '../data/auth_mock_repository.dart';
import '../data/auth_repository.dart';
import '../models/user.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return config.useMockData
      ? MockAuthRepository()
      : ApiAuthRepository(ref.watch(apiClientProvider));
});

final passwordResetRepositoryProvider = Provider<PasswordResetRepository>((
  ref,
) {
  final config = ref.watch(appConfigProvider);
  // BACKEND GAP: no reset endpoints yet (docs/BACKEND_INTEGRATION.md).
  return config.useMockData
      ? const MockPasswordResetRepository()
      : const ApiPasswordResetRepository();
});

/// Why the user is signed out (shown on the login screen).
enum AuthExitReason { loggedOut, sessionExpired, accountDeleted }

sealed class AuthState {
  const AuthState();
}

/// The stored session is still being restored (splash screen).
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);

  final User user;
}

final class Unauthenticated extends AuthState {
  const Unauthenticated({this.reason});

  final AuthExitReason? reason;
}

/// Owns the session: restores it on startup, signs in/out, and reacts to
/// 401 responses from any authenticated request ("session expired").
final class AuthController extends Notifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);
  SessionStore get _store => ref.read(sessionStoreProvider);
  TokenHolder get _tokens => ref.read(tokenHolderProvider);

  @override
  AuthState build() {
    final subscription = ref
        .watch(apiClientProvider)
        .unauthorizedEvents
        .listen((_) => _endSession(AuthExitReason.sessionExpired));
    ref.onDispose(subscription.cancel);
    Future.microtask(_restore);
    return const AuthUnknown();
  }

  User? get currentUser => switch (state) {
    Authenticated(:final user) => user,
    _ => null,
  };

  Future<void> _restore() async {
    try {
      final token = await _store.readToken();
      if (!ref.mounted) return;
      if (token == null || token.isEmpty) {
        state = const Unauthenticated();
        return;
      }
      _tokens.token = token;
      final cached = _decodeUser(await _store.readUserJson());
      if (!ref.mounted) return;
      if (cached != null) state = Authenticated(cached);
      await _refreshUser(fallbackToSignedOut: cached == null);
    } on Object catch (error, stack) {
      debugPrint('Session restore failed: $error\n$stack');
      if (ref.mounted && state is AuthUnknown) {
        state = const Unauthenticated();
      }
    }
  }

  Future<void> _refreshUser({bool fallbackToSignedOut = false}) async {
    try {
      final user = await _repository.fetchCurrentUser();
      if (!ref.mounted || _tokens.token == null) return;
      await _cacheUser(user);
      state = Authenticated(user);
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      if (error.isUnauthorized) {
        await _endSession(AuthExitReason.sessionExpired);
      } else if (fallbackToSignedOut) {
        // Offline with no cached profile: ask the user to sign in again.
        state = const Unauthenticated();
      }
    }
  }

  /// Re-fetches the profile (e.g. pull-to-refresh on the profile screen).
  Future<void> refreshUser() => _refreshUser();

  Future<void> login({
    required String phoneNumber,
    required String password,
  }) async {
    final session = await _repository.login(
      phoneNumber: phoneNumber,
      password: password,
    );
    await _startSession(session);
  }

  Future<void> register(RegistrationRequest request) async {
    final session = await _repository.register(request);
    await _startSession(session);
  }

  /// Applies a profile returned by the backend after an edit.
  Future<void> updateUser(User user) async {
    await _cacheUser(user);
    if (ref.mounted) state = Authenticated(user);
  }

  Future<void> logout() => _endSession(AuthExitReason.loggedOut);

  /// Called after `DELETE /api/users/account` succeeded.
  Future<void> accountDeleted() => _endSession(AuthExitReason.accountDeleted);

  Future<void> _startSession(AuthSession session) async {
    _tokens.token = session.token;
    await _store.writeToken(session.token);
    await _cacheUser(session.user);
    if (ref.mounted) state = Authenticated(session.user);
  }

  Future<void> _endSession(AuthExitReason reason) async {
    if (state is Unauthenticated) return;
    _tokens.token = null;
    await _store.clear();
    if (ref.mounted) state = Unauthenticated(reason: reason);
  }

  Future<void> _cacheUser(User user) =>
      _store.writeUserJson(jsonEncode(user.toJson()));

  static User? _decodeUser(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      return User.fromJson(asJsonMap(jsonDecode(json)));
    } on FormatException {
      return null;
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// The signed-in user, or null.
final currentUserProvider = Provider<User?>((ref) {
  return switch (ref.watch(authControllerProvider)) {
    Authenticated(:final user) => user,
    _ => null,
  };
});

/// Id of the signed-in user. User-scoped providers watch this so they reset
/// when a different user signs in; on-device data is namespaced with it
/// (see `StorageKeys.forUser`).
final currentUserIdProvider = Provider<int?>(
  (ref) => ref.watch(currentUserProvider.select((user) => user?.id)),
);
