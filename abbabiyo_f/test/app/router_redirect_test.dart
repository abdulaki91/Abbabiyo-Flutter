import 'package:abbabiyo_f/app/router/app_router.dart';
import 'package:abbabiyo_f/app/router/app_routes.dart';
import 'package:abbabiyo_f/features/auth/models/user.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = User(id: 1, name: 'Chaltu', phoneNumber: '0911223344');

  String? redirect(AuthState auth, String location, {bool onboarded = true}) =>
      resolveRedirect(
        auth: auth,
        onboardingCompleted: onboarded,
        uri: Uri.parse(location),
      );

  test('waits on the splash screen while the session is restored', () {
    expect(redirect(const AuthUnknown(), AppRoutes.splash), isNull);
    expect(
      redirect(const AuthUnknown(), '/posts/5'),
      '${AppRoutes.splash}?from=%2Fposts%2F5',
    );
  });

  test('signed-out users see onboarding first, then login', () {
    expect(
      redirect(const Unauthenticated(), AppRoutes.splash, onboarded: false),
      AppRoutes.welcome,
    );
    expect(
      redirect(const Unauthenticated(), AppRoutes.splash),
      AppRoutes.login,
    );
    expect(redirect(const Unauthenticated(), AppRoutes.register), isNull);
    expect(
      redirect(const Unauthenticated(), AppRoutes.home),
      '${AppRoutes.login}?from=%2Fhome',
    );
  });

  test('signed-in users leave auth screens for home or the deep link', () {
    const auth = Authenticated(user);
    expect(redirect(auth, AppRoutes.splash), AppRoutes.home);
    expect(redirect(auth, AppRoutes.login), AppRoutes.home);
    expect(redirect(auth, '${AppRoutes.login}?from=%2Fposts%2F5'), '/posts/5');
    expect(redirect(auth, '${AppRoutes.login}?from=%2Flogin'), AppRoutes.home);
    expect(redirect(auth, AppRoutes.weather), isNull);
  });
}
