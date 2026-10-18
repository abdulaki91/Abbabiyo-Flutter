import 'package:abbabiyo/core/share/share_service.dart';
import 'package:abbabiyo/core/update/app_update.dart';
import 'package:abbabiyo/features/auth/data/auth_repository.dart';
import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/chat/data/chat_repository.dart';
import 'package:abbabiyo/features/chat/providers/chat_providers.dart';
import 'package:abbabiyo/features/community/data/community_repository.dart';
import 'package:abbabiyo/features/community/models/post.dart';
import 'package:abbabiyo/features/community/providers/community_providers.dart';
import 'package:abbabiyo/features/diagnosis/data/disease_detection_repository.dart';
import 'package:abbabiyo/features/diagnosis/providers/diagnosis_providers.dart';
import 'package:abbabiyo/features/farms/data/farms_repository.dart';
import 'package:abbabiyo/features/farms/data/location_service.dart';
import 'package:abbabiyo/features/farms/providers/farms_providers.dart';
import 'package:abbabiyo/features/home/data/recommendations_repository.dart';
import 'package:abbabiyo/features/home/providers/home_providers.dart';
import 'package:abbabiyo/features/moderation/data/moderation_repository.dart';
import 'package:abbabiyo/features/moderation/providers/moderation_providers.dart';
import 'package:abbabiyo/features/profile/data/profile_repository.dart';
import 'package:abbabiyo/features/profile/providers/profile_providers.dart';
import 'package:abbabiyo/features/weather/data/weather_repository.dart';
import 'package:abbabiyo/features/weather/providers/weather_providers.dart';
import 'package:abbabiyo/features/weather_widget/data/weather_widget_store.dart';
import 'package:abbabiyo/features/weather_widget/providers/weather_widget_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../fakes/auth/auth_test_data.dart';
import '../fakes/auth/fake_auth_repository.dart';
import '../fakes/chat/fake_chat_repository.dart';
import '../fakes/community/fake_community_repository.dart';
import '../fakes/diagnosis/fake_disease_detection_repository.dart';
import '../fakes/fake_app_update_repository.dart';
import '../fakes/farms/fake_farms_repository.dart';
import '../fakes/home/fake_recommendations_repository.dart';
import '../fakes/moderation/fake_moderation_repository.dart';
import '../fakes/fake_share_service.dart';
import '../fakes/fake_weather_widget_store.dart';
import '../fakes/profile/fake_profile_repository.dart';
import '../fakes/weather/fake_weather_repository.dart';

/// Replaces every repository that talks to the backend, a third-party API or
/// the device with an in-memory fake (the app itself always uses the real
/// implementations). Pass a repository to use it instead of the default fake.
List<Override> fakeRepositoryOverrides({
  AuthRepository? auth,
  PasswordResetRepository? passwordReset,
  FarmsRepository? farms,
  LocationService? location,
  ChatRepository? chat,
  CommunityRepository? community,
  DiseaseDetectionRepository? detection,
  RecommendationsRepository? recommendations,
  ProfileRepository? profile,
  WeatherRepository? weather,
  ModerationRepository? moderation,
  AppUpdateRepository? appUpdate,
  ShareService? share,
  WeatherWidgetStore? weatherWidget,
}) {
  return [
    authRepositoryProvider.overrideWith((ref) => auth ?? FakeAuthRepository()),
    passwordResetRepositoryProvider.overrideWith(
      (ref) => passwordReset ?? FakePasswordResetRepository(),
    ),
    farmsRepositoryProvider.overrideWith(
      (ref) => farms ?? FakeFarmsRepository(),
    ),
    locationServiceProvider.overrideWith(
      (ref) => location ?? const FakeLocationService(),
    ),
    chatRepositoryProvider.overrideWith(
      (ref) => chat ?? const FakeChatRepository(),
    ),
    communityRepositoryProvider.overrideWith((ref) {
      if (community != null) return community;
      final userId = ref.watch(currentUserIdProvider) ?? 1;
      final user = ref.read(currentUserProvider);
      return FakeCommunityRepository(
        me: PostAuthor(
          id: userId,
          name: user?.name ?? 'Farmer',
          profilePicture: user?.profilePicture ?? '',
        ),
      );
    }),
    diseaseDetectionRepositoryProvider.overrideWith(
      (ref) => detection ?? FakeDiseaseDetectionRepository(),
    ),
    recommendationsRepositoryProvider.overrideWith(
      (ref) => recommendations ?? const FakeRecommendationsRepository(),
    ),
    profileRepositoryProvider.overrideWith(
      (ref) =>
          profile ??
          FakeProfileRepository(
            ref.read(currentUserProvider) ?? AuthTestData.demoUser,
          ),
    ),
    weatherRepositoryProvider.overrideWith(
      (ref) => weather ?? const FakeWeatherRepository(),
    ),
    moderationRepositoryProvider.overrideWith(
      (ref) => moderation ?? FakeModerationRepository(),
    ),
    appUpdateRepositoryProvider.overrideWith(
      (ref) => appUpdate ?? const FakeAppUpdateRepository(),
    ),
    shareServiceProvider.overrideWith((ref) => share ?? FakeShareService()),
    weatherWidgetStoreProvider.overrideWith(
      (ref) => weatherWidget ?? FakeWeatherWidgetStore(),
    ),
  ];
}
