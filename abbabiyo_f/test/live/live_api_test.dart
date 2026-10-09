// End-to-end checks against a running backend, through the same providers
// and repositories the app uses. Skipped unless LIVE_API_URL is set:
//
//   flutter test test/live --dart-define=LIVE_API_URL=https://abbabiyobackflut.abdulaki.com
//   flutter test test/live --dart-define=LIVE_API_URL=http://localhost:6000
//
// Creates a throwaway account (deleted at the end). Completing a password
// reset needs the SMS code, which is only readable when the backend runs on
// this computer with SMS_PROVIDER=log (Backend/logs/sms-outbox.log); against
// a hosted backend that step is skipped. AI and disease-detection checks are
// skipped, not failed, when Gemini or the classifier is unavailable.
import 'dart:io';

import 'package:abbabiyo/core/config/app_config.dart';
import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/session_store.dart';
import 'package:abbabiyo/features/auth/models/user.dart';
import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/chat/providers/chat_providers.dart';
import 'package:abbabiyo/features/community/providers/community_providers.dart';
import 'package:abbabiyo/features/diagnosis/providers/diagnosis_providers.dart';
import 'package:abbabiyo/features/farms/models/farm_location.dart';
import 'package:abbabiyo/features/farms/providers/farms_providers.dart';
import 'package:abbabiyo/features/home/providers/home_providers.dart';
import 'package:abbabiyo/features/profile/providers/profile_providers.dart';
import 'package:abbabiyo/features/weather/providers/weather_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

const _liveUrl = String.fromEnvironment('LIVE_API_URL');
const _aiTimeout = Timeout(Duration(minutes: 3));

void main() {
  late ProviderContainer container;
  late User user;
  late FarmLocation farm;

  // A fresh 09XXXXXXXX number for every run.
  final phone =
      '09${(DateTime.now().millisecondsSinceEpoch % 100000000).toString().padLeft(8, '0')}';
  var password = 'live-pass-1';

  setUpAll(() {
    final defaults = AppConfig.fromEnvironment();
    container = ProviderContainer(
      overrides: baseOverrides(
        config: AppConfig(
          apiBaseUrl: _liveUrl,
          diseaseDetectorUrl: defaults.diseaseDetectorUrl,
          openMeteoBaseUrl: defaults.openMeteoBaseUrl,
        ),
        sessionStore: InMemorySessionStore(),
        repositories: const [], // the real API repositories
      ),
    );
  });
  tearDownAll(() => container.dispose());

  /// Runs an AI or third-party call; skips the test if that service is down.
  Future<T?> external<T>(String what, Future<T> Function() call) async {
    try {
      return await call();
    } on ApiException catch (error) {
      final unavailable =
          error.isAiError ||
          error.code == ApiErrorCode.timeout ||
          error.code == ApiErrorCode.network ||
          error.code == ApiErrorCode.server;
      if (!unavailable) rethrow;
      markTestSkipped('$what unavailable: $error');
      return null;
    }
  }

  /// The last reset code sent to [phone], if the backend runs locally.
  Future<String?> latestResetCode() async {
    final outbox = File('Backend/logs/sms-outbox.log');
    if (!outbox.existsSync()) return null;
    final fields = (await outbox.readAsLines())
        .map((line) => line.split('\t'))
        .where((f) => f.length == 3 && f[1] == phone)
        .lastOrNull;
    if (fields == null) return null;
    return RegExp(r'\b\d{6}\b').firstMatch(fields[2])?.group(0);
  }

  Future<ApiErrorCode?> loginError(String password) async {
    try {
      await container
          .read(authRepositoryProvider)
          .login(phoneNumber: phone, password: password);
      return null;
    } on ApiException catch (error) {
      return error.code;
    }
  }

  group(
    'live backend $_liveUrl',
    skip: _liveUrl.isEmpty ? 'LIVE_API_URL not set' : null,
    () {
      test('registers and restores the session', () async {
        await container
            .read(authControllerProvider.notifier)
            .register(
              RegistrationRequest(
                name: 'Live Tester',
                phoneNumber: phone,
                password: password,
                region: 'Oromia',
                zone: 'East Shewa',
                woreda: 'Adama',
              ),
            );
        user = container.read(currentUserProvider)!;
        expect(user.phoneNumber, phone);

        final profile = await container
            .read(authRepositoryProvider)
            .fetchCurrentUser();
        expect(profile.id, user.id);
        expect(profile.woreda, 'Adama');
      });

      test('logs in and rejects a wrong password', () async {
        final session = await container
            .read(authRepositoryProvider)
            .login(phoneNumber: phone, password: password);
        expect(session.user.id, user.id);
        expect(await loginError('wrong-pass'), ApiErrorCode.invalidCredentials);
      });

      test('adds, renames and lists farms', () async {
        final farms = container.read(farmsRepositoryProvider);
        final added = await farms.addFarm(
          userId: user.id,
          name: 'Live maize plot',
          lat: 8.54,
          lon: 39.27,
        );
        farm = added.firstWhere((f) => f.name == 'Live maize plot');

        final renamed = await farms.updateFarm(
          userId: user.id,
          farmId: farm.id,
          name: 'Live teff plot',
          lat: farm.lat,
          lon: farm.lon,
        );
        farm = renamed.firstWhere((f) => f.id == farm.id);
        expect(farm.name, 'Live teff plot');
        expect(
          (await farms.fetchFarms(user.id)).map((f) => f.id),
          contains(farm.id),
        );

        // Farm coordinates are private to their owner.
        await expectLater(
          farms.fetchFarms(user.id + 1),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              ApiErrorCode.forbidden,
            ),
          ),
        );
      });

      test('updates the profile and uploads a photo', () async {
        final updated = await container
            .read(profileRepositoryProvider)
            .updateProfile(
              name: 'Live Tester Two',
              imagePath: 'assets/images/logo_mark.png',
            );
        expect(updated.name, 'Live Tester Two');
        expect(updated.profilePicture, isNotEmpty);

        final image = await Dio().get<List<int>>(
          updated.profilePicture,
          options: Options(responseType: ResponseType.bytes),
        );
        expect(image.statusCode, 200);
        expect(image.data, isNotEmpty);
      });

      test('posts with a photo, likes, comments and deletes', () async {
        final community = container.read(communityRepositoryProvider);
        final post = await community.createPost(
          text: 'Live test: how do I store teff after harvest?',
          imagePath: 'assets/images/golden_field.jpg',
        );
        expect(post.imageUrl, isNotEmpty);
        expect(
          (await community.fetchFeed()).map((p) => p.id),
          contains(post.id),
        );
        expect(
          (await community.fetchMyPosts()).map((p) => p.id),
          contains(post.id),
        );

        final like = await community.toggleLike(post.id);
        expect(like.liked, isTrue);
        expect(like.likeCount, 1);
        expect((await community.toggleLike(post.id)).liked, isFalse);

        final comment = await community.addComment(
          postId: post.id,
          text: 'Use hermetic bags.',
        );
        final edited = await community.updateComment(
          comment.id,
          postId: post.id,
          text: 'Use hermetic storage bags.',
        );
        expect(edited.text, 'Use hermetic storage bags.');
        expect((await community.fetchComments(post.id)).map((c) => c.id), [
          comment.id,
        ]);

        final updated = await community.updatePost(
          post.id,
          text: 'Live test (edited)',
        );
        expect(updated.text, 'Live test (edited)');

        await community.deleteComment(comment.id);
        await community.deletePost(post.id);
        expect(
          (await community.fetchMyPosts()).map((p) => p.id),
          isNot(contains(post.id)),
        );
      });

      test('fetches the weather forecast for the farm (Open-Meteo)', () async {
        final forecast = await container
            .read(weatherRepositoryProvider)
            .fetchForecast(
              lat: farm.lat,
              lon: farm.lon,
              locationName: farm.name,
            );
        expect(forecast.hourly, isNotEmpty);
        expect(forecast.daily.length, greaterThanOrEqualTo(7));
      });

      test(
        'answers a farming question (Gemini)',
        timeout: _aiTimeout,
        () async {
          final answer = await external(
            'AI chat',
            () => container
                .read(chatRepositoryProvider)
                .ask('When should I plant teff?', languageCode: 'en'),
          );
          if (answer != null) expect(answer.trim(), isNotEmpty);
        },
      );

      test(
        'gives farm recommendations in Afaan Oromoo (Gemini)',
        timeout: _aiTimeout,
        () async {
          final recommendations = await external(
            'AI recommendations',
            () => container
                .read(recommendationsRepositoryProvider)
                .fetch(farmerId: user.id, farmId: farm.id, languageCode: 'om'),
          );
          if (recommendations != null) {
            expect(recommendations.tips, isNotEmpty);
          }
        },
      );

      test(
        'classifies a maize photo and prescribes treatment',
        timeout: _aiTimeout,
        () async {
          final detection = container.read(diseaseDetectionRepositoryProvider);
          final prediction = await external(
            'Disease classifier',
            () => detection.classify('assets/images/maize_seedlings.jpg'),
          );
          if (prediction == null) return;
          expect(prediction.label, isNotEmpty);
          expect(prediction.confidence, inInclusiveRange(0, 100));

          final prescription = await external(
            'AI prescription',
            () => detection.prescribe(prediction.label, languageCode: 'am'),
          );
          if (prescription != null) {
            expect(prescription.disease, isNotEmpty);
          }
        },
      );

      test('changes the password', () async {
        final oldToken = container.read(tokenHolderProvider).token;
        final newToken = await container
            .read(profileRepositoryProvider)
            .changePassword(
              currentPassword: password,
              newPassword: 'live-pass-2',
            );
        expect(newToken, isNotNull);
        await container
            .read(authControllerProvider.notifier)
            .replaceToken(newToken!);

        // Other sessions are signed out. A separate client, so the 401 does
        // not end this test's session.
        await expectLater(
          ApiClient(
            dio: Dio(BaseOptions(baseUrl: '$_liveUrl/api')),
            tokens: TokenHolder()..token = oldToken,
          ).get('/users/profile'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              ApiErrorCode.unauthorized,
            ),
          ),
        );
        expect(
          await container.read(authRepositoryProvider).fetchCurrentUser(),
          isA<User>(),
        );

        expect(await loginError(password), ApiErrorCode.invalidCredentials);
        password = 'live-pass-2';
        expect(await loginError(password), isNull);
      });

      test('resets a forgotten password with the SMS code', () async {
        final reset = container.read(passwordResetRepositoryProvider);
        final resendAfter = await reset.requestResetCode(
          phone,
          languageCode: 'am',
        );
        expect(resendAfter, const Duration(seconds: 60));

        // An immediate second request hits the per-number cooldown.
        await expectLater(
          reset.requestResetCode(phone, languageCode: 'en'),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              ApiErrorCode.tooManyRequests,
            ),
          ),
        );

        final code = await latestResetCode();
        if (code == null) {
          markTestSkipped(
            'Code sent, but it is only readable when the backend runs on '
            'this computer (Backend/logs/sms-outbox.log).',
          );
          return;
        }

        await expectLater(
          reset.resetPassword(
            phoneNumber: phone,
            code: code == '000000' ? '111111' : '000000',
            newPassword: 'live-pass-3',
          ),
          throwsA(
            isA<ApiException>().having(
              (e) => e.code,
              'code',
              ApiErrorCode.resetCodeInvalid,
            ),
          ),
        );
        await reset.resetPassword(
          phoneNumber: phone,
          code: code,
          newPassword: 'live-pass-3',
        );
        expect(await loginError(password), ApiErrorCode.invalidCredentials);
        password = 'live-pass-3';
        // The reset signed out every session: sign in again.
        await container
            .read(authControllerProvider.notifier)
            .login(phoneNumber: phone, password: password);
        expect(container.read(currentUserProvider)?.id, user.id);
      });

      test('deletes the account', () async {
        await container.read(profileRepositoryProvider).deleteAccount();
        expect(await loginError(password), ApiErrorCode.invalidCredentials);
      });
    },
  );
}
