import 'package:abbabiyo/core/network/api_client.dart';
import 'package:abbabiyo/core/network/api_exception.dart';
import 'package:abbabiyo/core/storage/session_store.dart';

import '../../fakes/auth/auth_test_data.dart';

import 'package:abbabiyo/features/auth/providers/auth_providers.dart';
import 'package:abbabiyo/features/profile/data/profile_api_repository.dart';
import 'package:abbabiyo/features/profile/screens/change_password_screen.dart';
import 'package:abbabiyo/features/profile/screens/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('ApiProfileRepository', () {
    late FakeHttpAdapter adapter;
    late ApiProfileRepository repository;

    setUp(() {
      adapter = FakeHttpAdapter();
      repository = ApiProfileRepository(
        ApiClient(dio: fakeDio(adapter), tokens: TokenHolder()..token = 't'),
      );
    });

    test('sends only changed fields as JSON when there is no photo', () async {
      adapter.routes['PUT /users/profile'] = FakeResponse.ok({
        'user': {
          'id': 1,
          'name': 'New Name',
          'phoneNumber': '0911223344',
          'region': 'Oromia',
        },
      });
      final user = await repository.updateProfile(name: 'New Name');
      expect(user.name, 'New Name');
      expect(adapter.requests.single.data, {'name': 'New Name'});
    });

    test('returns the new session token after a password change', () async {
      adapter.routes['PUT /users/change-password'] = FakeResponse.ok({
        'user': {'id': 1, 'name': 'Abebe'},
        'token': 'new-token',
      });
      expect(
        await repository.changePassword(
          currentPassword: 'a',
          newPassword: 'bbbbbb',
        ),
        'new-token',
      );

      // Older backends sent no token (and kept old sessions valid).
      adapter.routes['PUT /users/change-password'] = FakeResponse.ok({
        'user': {'id': 1, 'name': 'Abebe'},
      });
      expect(
        await repository.changePassword(
          currentPassword: 'a',
          newPassword: 'bbbbbb',
        ),
        isNull,
      );
    });

    test('maps the backend change-password bug to a friendly error', () {
      adapter.routes['PUT /users/change-password'] = FakeResponse.error(
        500,
        'UserModel.hashPassword is not a function',
      );
      expect(
        repository.changePassword(currentPassword: 'a', newPassword: 'bbbbbb'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiErrorCode.passwordChangeUnavailable,
          ),
        ),
      );
    });

    test('deletes the account', () async {
      adapter.routes['DELETE /users/account'] = FakeResponse.ok({
        'success': true,
      });
      await repository.deleteAccount();
      expect(adapter.requests.single.method, 'DELETE');
    });
  });

  testWidgets('profile screen shows the user and stats', (tester) async {
    await pumpApp(
      tester,
      const ProfileScreen(),
      overrides: [
        currentUserProvider.overrideWithValue(AuthTestData.demoUser),
        currentUserIdProvider.overrideWithValue(AuthTestData.demoUser.id),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Chaltu Gemechu'), findsOneWidget);
    expect(find.text('Adama, East Shewa, Oromia'), findsOneWidget);
    expect(find.text(enL10n.profileStatFarms), findsOneWidget);
    // Two mock farms.
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('wrong current password is shown inline', (tester) async {
    await pumpApp(
      tester,
      const ChangePasswordScreen(),
      overrides: [currentUserProvider.overrideWithValue(AuthTestData.demoUser)],
    );
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'not-my-password');
    await tester.enterText(fields.at(1), 'newpass1');
    await tester.enterText(fields.at(2), 'newpass1');
    await tester.tap(
      find.widgetWithText(FilledButton, enL10n.profileChangePassword),
    );
    await tester.pumpAndSettle();
    expect(find.text(enL10n.errorCurrentPasswordIncorrect), findsOneWidget);
  });
}
