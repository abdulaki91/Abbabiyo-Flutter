import 'package:abbabiyo/core/config/app_info.dart';
import 'package:abbabiyo/core/update/app_update.dart';
import 'package:abbabiyo/core/update/update_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_app_update_repository.dart';
import '../../helpers/pump_app.dart';

const _url = 'https://play.google.com/store/apps/details?id=x';

final class _Offline implements AppUpdateRepository {
  @override
  Future<AppUpdatePolicy> fetchPolicy() async => throw StateError('offline');
}

void main() {
  Future<AppUpdateStatus> statusFor(
    AppUpdateRepository repository, {
    int build = 9,
  }) async {
    final container = ProviderContainer(
      overrides: [
        ...baseOverrides(
          repositories: fakeRepositoryOverrides(appUpdate: repository),
        ),
        appInfoProvider.overrideWithValue(
          AppInfo(version: '2.0.0', buildNumber: build),
        ),
      ],
    );
    addTearDown(container.dispose);
    return (await container.read(appUpdateProvider.future)).status;
  }

  test('compares this build with the backend policy', () async {
    expect(
      await statusFor(
        const FakeAppUpdateRepository(
          AppUpdatePolicy(minBuild: 10, latestBuild: 12, updateUrl: _url),
        ),
      ),
      AppUpdateStatus.required,
    );
    expect(
      await statusFor(
        const FakeAppUpdateRepository(
          AppUpdatePolicy(minBuild: 5, latestBuild: 12, updateUrl: _url),
        ),
      ),
      AppUpdateStatus.available,
    );
    expect(
      await statusFor(
        const FakeAppUpdateRepository(
          AppUpdatePolicy(minBuild: 5, latestBuild: 9, updateUrl: _url),
        ),
      ),
      AppUpdateStatus.upToDate,
    );
  });

  test('never blocks when the policy cannot be read', () async {
    expect(await statusFor(_Offline()), AppUpdateStatus.upToDate);
    // Unknown build (e.g. tests, or the platform did not answer).
    expect(
      await statusFor(
        const FakeAppUpdateRepository(
          AppUpdatePolicy(minBuild: 99, updateUrl: _url),
        ),
        build: 0,
      ),
      AppUpdateStatus.upToDate,
    );
  });

  testWidgets('a build below the minimum is blocked', (tester) async {
    await pumpApp(
      tester,
      const UpdateGate(child: Text('The app')),
      repositories: fakeRepositoryOverrides(
        appUpdate: const FakeAppUpdateRepository(
          AppUpdatePolicy(minBuild: 10, updateUrl: _url),
        ),
      ),
      overrides: [
        appInfoProvider.overrideWithValue(
          const AppInfo(version: '2.0.0', buildNumber: 9),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('The app'), findsNothing);
    expect(find.text(enL10n.updateRequiredTitle), findsOneWidget);
    expect(find.text(enL10n.updateNow), findsOneWidget);
  });

  testWidgets('a newer build is offered until dismissed', (tester) async {
    await pumpApp(
      tester,
      const Scaffold(body: UpdateAvailableBanner()),
      repositories: fakeRepositoryOverrides(
        appUpdate: const FakeAppUpdateRepository(
          AppUpdatePolicy(latestBuild: 12, updateUrl: _url),
        ),
      ),
      overrides: [
        appInfoProvider.overrideWithValue(
          const AppInfo(version: '2.0.0', buildNumber: 9),
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.updateAvailable), findsOneWidget);

    await tester.tap(find.byTooltip(enL10n.commonClose));
    await tester.pumpAndSettle();
    expect(find.text(enL10n.updateAvailable), findsNothing);
  });
}
