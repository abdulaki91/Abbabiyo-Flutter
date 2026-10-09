import 'dart:convert';

import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/session_store.dart';

import '../../fakes/auth/auth_test_data.dart';

import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

void main() {
  Future<AuthState> settle(ProviderContainer container) async {
    container.read(authControllerProvider);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
      if (container.read(authControllerProvider) is! AuthUnknown) break;
    }
    return container.read(authControllerProvider);
  }

  test('without a stored token the user is signed out', () async {
    final container = ProviderContainer(overrides: baseOverrides());
    addTearDown(container.dispose);
    expect(await settle(container), isA<Unauthenticated>());
  });

  test('login stores the token and signs the user in', () async {
    final store = InMemorySessionStore();
    final container = ProviderContainer(
      overrides: baseOverrides(sessionStore: store),
    );
    addTearDown(container.dispose);
    await settle(container);

    await container
        .read(authControllerProvider.notifier)
        .login(
          phoneNumber: AuthTestData.demoPhone,
          password: AuthTestData.demoPassword,
        );

    expect(container.read(currentUserProvider)?.name, 'Chaltu Gemechu');
    expect(await store.readToken(), AuthTestData.token);
    expect(container.read(tokenHolderProvider).token, AuthTestData.token);
  });

  test('a password change keeps the session with the new token', () async {
    final store = InMemorySessionStore();
    final container = ProviderContainer(
      overrides: baseOverrides(sessionStore: store),
    );
    addTearDown(container.dispose);
    await settle(container);
    final controller = container.read(authControllerProvider.notifier);

    // Signed out: nothing to replace.
    await controller.replaceToken('ignored');
    expect(await store.readToken(), isNull);

    await controller.login(
      phoneNumber: AuthTestData.demoPhone,
      password: AuthTestData.demoPassword,
    );
    await controller.replaceToken('after-password-change');

    expect(container.read(authControllerProvider), isA<Authenticated>());
    expect(await store.readToken(), 'after-password-change');
    expect(container.read(tokenHolderProvider).token, 'after-password-change');
  });

  test('wrong credentials surface as invalidCredentials', () async {
    final container = ProviderContainer(overrides: baseOverrides());
    addTearDown(container.dispose);
    await settle(container);

    expect(
      () => container
          .read(authControllerProvider.notifier)
          .login(phoneNumber: AuthTestData.demoPhone, password: 'nope'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiErrorCode.invalidCredentials,
        ),
      ),
    );
  });

  test('a rejected stored token ends the session as expired', () async {
    final adapter = FakeHttpAdapter({
      'GET /users/profile': FakeResponse.error(401, 'Invalid or expired token'),
    });
    final store = InMemorySessionStore(
      token: 'old',
      userJson: jsonEncode(AuthTestData.demoUser.toJson()),
    );
    final container = ProviderContainer(
      overrides: [
        // The real ApiAuthRepository, backed by a fake HTTP adapter.
        ...baseOverrides(sessionStore: store, repositories: const []),
        apiClientProvider.overrideWith(
          (ref) => ApiClient(
            dio: fakeDio(adapter),
            tokens: ref.watch(tokenHolderProvider),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(authControllerProvider);
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(Duration.zero);
      if (container.read(authControllerProvider) is Unauthenticated) break;
    }

    final state = container.read(authControllerProvider);
    expect(state, isA<Unauthenticated>());
    expect((state as Unauthenticated).reason, AuthExitReason.sessionExpired);
    expect(await store.readToken(), isNull);
  });
}
