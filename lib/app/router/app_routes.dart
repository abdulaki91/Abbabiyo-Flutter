import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Every route path in the app. Features navigate with the [AppNavigation]
/// helpers instead of raw strings.
abstract final class AppRoutes {
  // Signed-out flow.
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  static const authRoutes = {
    welcome,
    login,
    register,
    forgotPassword,
    resetPassword,
  };

  // Bottom-navigation tabs.
  static const home = '/home';
  static const diagnose = '/diagnose';
  static const chat = '/chat';
  static const community = '/community';
  static const profile = '/profile';

  // Full-screen routes.
  static const diagnoses = '/diagnoses';
  static String diagnosis(String id) => '/diagnoses/$id';
  static const treatments = '/treatments';
  static String treatment(String diagnosisId, int index) =>
      '/treatments/$diagnosisId/$index';
  static const weather = '/weather';
  static const calculator = '/calculator';
  static const notifications = '/notifications';
  static const chats = '/chats';
  static const newPost = '/posts/new';
  static String post(int id) => '/posts/$id';
  static String editPost(int id) => '/posts/$id/edit';
  static const myPosts = '/my-posts';
  static const farms = '/farms';
  static const newFarm = '/farms/new';
  static String editFarm(int id) => '/farms/$id/edit';
  static const editProfile = '/account/edit';
  static const changePassword = '/account/password';
  static const blockedUsers = '/account/blocked';
  static const settings = '/settings';
}

extension AppNavigation on BuildContext {
  // Tabs (replace the current location).
  void goHome() => go(AppRoutes.home);
  void goDiagnose() => go(AppRoutes.diagnose);
  void goCommunity() => go(AppRoutes.community);
  void goProfile() => go(AppRoutes.profile);

  /// Opens the AI chat tab, optionally sending [prompt] as the first
  /// question (e.g. "Ask AI about this disease").
  void goChat({String? prompt}) => go(
    Uri(
      path: AppRoutes.chat,
      // `n` makes each request unique so the same question can be asked
      // again later (the chat screen sends a given prompt id only once).
      queryParameters: prompt == null
          ? null
          : {'q': prompt, 'n': '${DateTime.now().microsecondsSinceEpoch}'},
    ).toString(),
  );

  // Signed-out flow.
  void goWelcome() => go(AppRoutes.welcome);
  void goLogin() => go(AppRoutes.login);
  void goRegister() => go(AppRoutes.register);
  void pushForgotPassword() => push(AppRoutes.forgotPassword);
  void pushResetPassword(String phone) => push(
    Uri(
      path: AppRoutes.resetPassword,
      queryParameters: {'phone': phone},
    ).toString(),
  );

  // Pushed screens.
  Future<void> pushDiagnosisHistory() => push(AppRoutes.diagnoses);
  Future<void> pushDiagnosisResult(String id) => push(AppRoutes.diagnosis(id));
  Future<void> pushTreatments() => push(AppRoutes.treatments);
  Future<void> pushTreatment(String diagnosisId, int index) =>
      push(AppRoutes.treatment(diagnosisId, index));
  Future<void> pushWeather() => push(AppRoutes.weather);
  Future<void> pushCalculator() => push(AppRoutes.calculator);
  Future<void> pushNotifications() => push(AppRoutes.notifications);
  Future<void> pushChatHistory() => push(AppRoutes.chats);
  Future<void> pushNewPost() => push(AppRoutes.newPost);
  Future<void> pushPostDetail(int postId) => push(AppRoutes.post(postId));
  Future<void> pushEditPost(int postId) => push(AppRoutes.editPost(postId));
  Future<void> pushMyPosts() => push(AppRoutes.myPosts);
  Future<void> pushFarms() => push(AppRoutes.farms);
  Future<void> pushNewFarm() => push(AppRoutes.newFarm);
  Future<void> pushEditFarm(int farmId) => push(AppRoutes.editFarm(farmId));
  Future<void> pushEditProfile() => push(AppRoutes.editProfile);
  Future<void> pushChangePassword() => push(AppRoutes.changePassword);
  Future<void> pushBlockedUsers() => push(AppRoutes.blockedUsers);
  Future<void> pushSettings() => push(AppRoutes.settings);
}
