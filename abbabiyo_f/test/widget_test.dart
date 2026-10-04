import 'package:abbabiyo_f/app/app.dart';
import 'package:abbabiyo_f/core/l10n/l10n.dart';
import 'package:abbabiyo_f/features/auth/screens/splash_screen.dart';
import 'package:abbabiyo_f/features/auth/screens/welcome_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  for (final language in AppLanguage.values) {
    testWidgets(
      'app boots and routes a new user to onboarding (${language.code})',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            retry: (_, _) => null,
            overrides: baseOverrides(
              language: language,
              onboardingCompleted: false,
            ),
            child: const AbbAbiyoApp(),
          ),
        );
        expect(find.byType(SplashScreen), findsOneWidget);

        await tester.pumpAndSettle();

        expect(find.byType(WelcomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
