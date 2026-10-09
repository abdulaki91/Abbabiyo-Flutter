import 'package:abbabiyo/core/update/app_update.dart';

/// Answers with [policy] (no update by default).
final class FakeAppUpdateRepository implements AppUpdateRepository {
  const FakeAppUpdateRepository([this.policy = const AppUpdatePolicy()]);

  final AppUpdatePolicy policy;

  @override
  Future<AppUpdatePolicy> fetchPolicy() async => policy;
}
