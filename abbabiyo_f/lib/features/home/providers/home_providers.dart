import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/settings/app_settings.dart';
import '../../auth/providers/auth_providers.dart';
import '../../chat/models/chat_models.dart';
import '../../chat/providers/chat_providers.dart';
import '../../community/models/post.dart';
import '../../community/providers/community_providers.dart';
import '../../diagnosis/models/diagnosis.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';
import '../../farms/providers/farms_providers.dart';
import '../data/recommendations_api_repository.dart';
import '../data/recommendations_mock_repository.dart';
import '../data/recommendations_repository.dart';
import '../models/farm_recommendations.dart';

final recommendationsRepositoryProvider = Provider<RecommendationsRepository>((
  ref,
) {
  final config = ref.watch(appConfigProvider);
  return config.useMockData
      ? const MockRecommendationsRepository()
      : ApiRecommendationsRepository(
          ref.watch(apiClientProvider),
          timeout: config.aiReceiveTimeout,
        );
});

/// Recommendations for the active farm in the current language (null when
/// the user has no farm). Cached for 30 minutes: each request costs an AI
/// call on the backend.
final farmRecommendationsProvider =
    FutureProvider.autoDispose<FarmRecommendations?>((ref) async {
      final farm = await ref.watch(selectedFarmProvider.future);
      final userId = ref.watch(currentUserIdProvider);
      if (farm == null || userId == null) return null;
      final language = ref.watch(appLanguageProvider);
      final link = ref.keepAlive();
      final timer = Timer(const Duration(minutes: 30), link.close);
      ref.onDispose(timer.cancel);
      return ref
          .watch(recommendationsRepositoryProvider)
          .fetch(
            farmerId: userId,
            farmId: farm.id,
            languageCode: language.code,
          );
    });

/// One entry of the dashboard's recent-activity list.
sealed class RecentActivity {
  const RecentActivity(this.date);

  final DateTime date;
}

final class DiagnosisActivity extends RecentActivity {
  DiagnosisActivity(this.diagnosis) : super(diagnosis.createdAt);

  final Diagnosis diagnosis;
}

final class ChatActivity extends RecentActivity {
  ChatActivity(this.conversation) : super(conversation.updatedAt);

  final Conversation conversation;
}

final class PostActivity extends RecentActivity {
  PostActivity(this.post) : super(post.createdAt);

  final Post post;
}

/// Latest diagnoses, chats and own posts, newest first.
final recentActivityProvider = Provider<List<RecentActivity>>((ref) {
  final diagnoses = ref.watch(diagnosisHistoryProvider).value ?? const [];
  final conversations = ref.watch(conversationsProvider);
  final posts = ref.watch(myPostsProvider).value ?? const [];
  return [
    for (final d in diagnoses.take(3)) DiagnosisActivity(d),
    for (final c in conversations.take(3)) ChatActivity(c),
    for (final p in posts.take(3)) PostActivity(p),
  ]..sort((a, b) => b.date.compareTo(a.date));
});
