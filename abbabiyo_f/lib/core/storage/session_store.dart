import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the auth session (JWT + cached user JSON).
///
/// The token is sensitive, so the app stores it with [SecureSessionStore]
/// (Android Keystore / iOS Keychain). Tests and mock mode use
/// [InMemorySessionStore].
abstract interface class SessionStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<String?> readUserJson();
  Future<void> writeUserJson(String json);
  Future<void> clear();
}

final class SecureSessionStore implements SessionStore {
  SecureSessionStore([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _tokenKey = 'auth.token';
  static const _userKey = 'auth.user';

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<String?> readUserJson() => _storage.read(key: _userKey);

  @override
  Future<void> writeUserJson(String json) =>
      _storage.write(key: _userKey, value: json);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}

final class InMemorySessionStore implements SessionStore {
  InMemorySessionStore({this._token, this._userJson});

  String? _token;
  String? _userJson;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> writeToken(String token) async => _token = token;

  @override
  Future<String?> readUserJson() async => _userJson;

  @override
  Future<void> writeUserJson(String json) async => _userJson = json;

  @override
  Future<void> clear() async {
    _token = null;
    _userJson = null;
  }
}

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => SecureSessionStore(),
);

/// In-memory copy of the current JWT so the HTTP layer can attach it
/// synchronously. Owned by the auth controller.
final class TokenHolder {
  String? token;
}

final tokenHolderProvider = Provider<TokenHolder>((ref) => TokenHolder());
