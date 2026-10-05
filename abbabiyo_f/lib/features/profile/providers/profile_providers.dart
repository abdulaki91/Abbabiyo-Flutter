import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../community/providers/community_providers.dart';
import '../../diagnosis/providers/diagnosis_providers.dart';
import '../../farms/providers/farms_providers.dart';
import '../data/profile_api_repository.dart';
import '../data/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiClientProvider)),
);

/// Counts shown on the profile header (null while loading).
typedef ProfileStats = ({int? farms, int? diagnoses, int? posts});

final profileStatsProvider = Provider<ProfileStats>((ref) {
  return (
    farms: ref.watch(farmsProvider).value?.length,
    diagnoses: ref.watch(diagnosisHistoryProvider).value?.length,
    posts: ref.watch(myPostsProvider).value?.length,
  );
});
