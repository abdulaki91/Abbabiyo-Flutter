import 'package:abbabiyo_f/features/auth/data/auth_repository.dart';
import 'package:abbabiyo_f/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo_f/features/chat/data/chat_repository.dart';
import 'package:abbabiyo_f/features/chat/providers/chat_providers.dart';
import 'package:abbabiyo_f/features/community/data/community_repository.dart';
import 'package:abbabiyo_f/features/community/models/post.dart';
import 'package:abbabiyo_f/features/community/providers/community_providers.dart';
import 'package:abbabiyo_f/features/diagnosis/data/disease_detection_repository.dart';
import 'package:abbabiyo_f/features/diagnosis/providers/diagnosis_providers.dart';
import 'package:abbabiyo_f/features/farms/data/farms_repository.dart';
import 'package:abbabiyo_f/features/farms/data/location_service.dart';
import 'package:abbabiyo_f/features/farms/providers/farms_providers.dart';
import 'package:abbabiyo_f/features/home/data/recommendations_repository.dart';
import 'package:abbabiyo_f/features/home/providers/home_providers.dart';
import 'package:abbabiyo_f/features/profile/data/profile_repository.dart';
import 'package:abbabiyo_f/features/profile/providers/profile_providers.dart';
import 'package:abbabiyo_f/features/weather/data/weather_repository.dart';
import 'package:abbabiyo_f/features/weather/providers/weather_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../fakes/auth/auth_test_data.dart';
import '../fakes/auth/fake_auth_repository.dart';
import '../fakes/chat/fake_chat_repository.dart';
import '../fakes/community/fake_community_repository.dart';
import '../fakes/diagnosis/fake_disease_detection_repository.dart';
import '../fakes/farms/fake_farms_repository.dart';
import '../fakes/home/fake_recommendations_repository.dart';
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
  ];
}
