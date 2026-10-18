import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/app_settings.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/calculator/screens/fertilizer_calculator_screen.dart';
import '../../features/chat/screens/chat_history_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/community/screens/community_screen.dart';
import '../../features/community/screens/my_posts_screen.dart';
import '../../features/community/screens/post_detail_screen.dart';
import '../../features/community/screens/post_editor_screen.dart';
import '../../features/diagnosis/screens/diagnose_screen.dart';
import '../../features/diagnosis/screens/diagnosis_history_screen.dart';
import '../../features/diagnosis/screens/diagnosis_result_screen.dart';
import '../../features/farms/screens/farm_form_screen.dart';
import '../../features/farms/screens/farms_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/moderation/screens/blocked_users_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/profile/screens/change_password_screen.dart';
import '../../features/profile/screens/edit_profile_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/treatments/screens/treatment_detail_screen.dart';
import '../../features/treatments/screens/treatments_screen.dart';
import '../../features/weather/screens/weather_screen.dart';
import 'app_routes.dart';
import 'main_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects when the session or onboarding state changes, without
  // rebuilding the router itself.
  final refresh = ValueNotifier<int>(0);
  ref
    ..listen(authControllerProvider, (_, _) => refresh.value++)
    ..listen(
      appSettingsProvider.select((s) => s.onboardingCompleted),
      (_, _) => refresh.value++,
    )
    ..onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) => resolveRedirect(
      auth: ref.read(authControllerProvider),
      onboardingCompleted: ref.read(appSettingsProvider).onboardingCompleted,
      uri: state.uri,
    ),
    routes: _routes,
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Pure redirect logic (unit-tested).
@visibleForTesting
String? resolveRedirect({
  required AuthState auth,
  required bool onboardingCompleted,
  required Uri uri,
}) {
  final path = uri.path;
  final isSplash = path == AppRoutes.splash;
  final isAuthRoute = AppRoutes.authRoutes.contains(path);
  final from = uri.queryParameters['from'];

  String withFrom(String target) {
    final destination = isSplash || isAuthRoute ? from : uri.toString();
    if (destination == null || destination.isEmpty) return target;
    return Uri(path: target, queryParameters: {'from': destination}).toString();
  }

  switch (auth) {
    case AuthUnknown():
      return isSplash ? null : withFrom(AppRoutes.splash);
    case Unauthenticated():
      if (!onboardingCompleted) {
        return path == AppRoutes.welcome ? null : withFrom(AppRoutes.welcome);
      }
      return isAuthRoute ? null : withFrom(AppRoutes.login);
    case Authenticated():
      if (!isSplash && !isAuthRoute) return null;
      final isSafe =
          from != null &&
          from.startsWith('/') &&
          !from.startsWith(AppRoutes.splash) &&
          !AppRoutes.authRoutes.contains(Uri.parse(from).path);
      return isSafe ? from : AppRoutes.home;
  }
}

int? _intParam(GoRouterState state, String name) =>
    int.tryParse(state.pathParameters[name] ?? '');

final _routes = <RouteBase>[
  GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
  GoRoute(path: AppRoutes.welcome, builder: (_, _) => const WelcomeScreen()),
  GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
  GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterScreen()),
  GoRoute(
    path: AppRoutes.forgotPassword,
    builder: (_, _) => const ForgotPasswordScreen(),
  ),
  GoRoute(
    path: AppRoutes.resetPassword,
    builder: (_, state) =>
        ResetPasswordScreen(phone: state.uri.queryParameters['phone'] ?? ''),
  ),
  StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => MainShell(shell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, _) => const HomeScreen()),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.diagnose,
            builder: (_, _) => const DiagnoseScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.chat,
            builder: (_, state) => ChatScreen(
              initialPrompt: state.uri.queryParameters['q'],
              promptId: state.uri.queryParameters['n'],
            ),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.community,
            builder: (_, _) => const CommunityScreen(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.diagnoses,
    builder: (_, _) => const DiagnosisHistoryScreen(),
    routes: [
      GoRoute(
        path: ':diagnosisId',
        builder: (_, state) => DiagnosisResultScreen(
          diagnosisId: state.pathParameters['diagnosisId'] ?? '',
        ),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.treatments,
    builder: (_, _) => const TreatmentsScreen(),
    routes: [
      GoRoute(
        path: ':diagnosisId/:index',
        builder: (_, state) => TreatmentDetailScreen(
          diagnosisId: state.pathParameters['diagnosisId'] ?? '',
          index: _intParam(state, 'index') ?? 0,
        ),
      ),
    ],
  ),
  GoRoute(path: AppRoutes.weather, builder: (_, _) => const WeatherScreen()),
  GoRoute(
    path: AppRoutes.calculator,
    builder: (_, _) => const FertilizerCalculatorScreen(),
  ),
  GoRoute(
    path: AppRoutes.notifications,
    builder: (_, _) => const NotificationsScreen(),
  ),
  GoRoute(path: AppRoutes.chats, builder: (_, _) => const ChatHistoryScreen()),
  GoRoute(path: AppRoutes.newPost, builder: (_, _) => const PostEditorScreen()),
  GoRoute(
    path: '/posts/:postId',
    builder: (_, state) =>
        PostDetailScreen(postId: _intParam(state, 'postId') ?? 0),
    routes: [
      GoRoute(
        path: 'edit',
        builder: (_, state) =>
            PostEditorScreen(postId: _intParam(state, 'postId')),
      ),
    ],
  ),
  GoRoute(path: AppRoutes.myPosts, builder: (_, _) => const MyPostsScreen()),
  GoRoute(
    path: AppRoutes.farms,
    builder: (_, _) => const FarmsScreen(),
    routes: [
      GoRoute(path: 'new', builder: (_, _) => const FarmFormScreen()),
      GoRoute(
        path: ':farmId/edit',
        builder: (_, state) =>
            FarmFormScreen(farmId: _intParam(state, 'farmId')),
      ),
    ],
  ),
  GoRoute(
    path: AppRoutes.editProfile,
    builder: (_, _) => const EditProfileScreen(),
  ),
  GoRoute(
    path: AppRoutes.changePassword,
    builder: (_, _) => const ChangePasswordScreen(),
  ),
  GoRoute(
    path: AppRoutes.blockedUsers,
    builder: (_, _) => const BlockedUsersScreen(),
  ),
  GoRoute(path: AppRoutes.settings, builder: (_, _) => const SettingsScreen()),
];
