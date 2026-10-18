import 'package:abbabiyo/core/config/app_config.dart';
import 'package:abbabiyo/core/share/share_content.dart';
import 'package:abbabiyo/core/share/share_service.dart';
import 'package:abbabiyo/core/share/share_sheet.dart';
import 'package:abbabiyo/features/chat/models/chat_models.dart';
import 'package:abbabiyo/features/chat/widgets/chat_share.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_share_service.dart';
import '../../helpers/pump_app.dart';

const _content = ShareContent(
  kind: 'Crop diagnosis',
  title: 'Common rust · Maize',
  subtitle: 'Confidence: 94%',
  sections: [
    ShareSection(heading: 'Treatment', lines: ['• Mancozeb 80% WP']),
  ],
  disclaimer: 'AI advice.',
);

void main() {
  group('shareTargetUri', () {
    test('percent-encodes the text for every app', () {
      const text = 'Rust on maize\nዋግ & more';
      final encoded = Uri.encodeComponent(text);
      expect(encoded, isNot(contains('+')));
      expect(
        shareTargetUri(ShareTarget.telegram, text).toString(),
        'tg://msg?text=$encoded',
      );
      expect(
        shareTargetUri(ShareTarget.whatsApp, text).toString(),
        'whatsapp://send?text=$encoded',
      );
    });

    test('uses each platform\'s SMS body syntax', () {
      expect(
        shareTargetUri(
          ShareTarget.sms,
          'a b',
          platform: TargetPlatform.android,
        ).toString(),
        'sms:?body=a%20b',
      );
      expect(
        shareTargetUri(
          ShareTarget.sms,
          'a b',
          platform: TargetPlatform.iOS,
        ).toString(),
        'sms:&body=a%20b',
      );
    });
  });

  group('ShareContent', () {
    test('lays out the plain text with the footer last', () {
      expect(
        _content.toPlainText(footer: 'Get AbbAbiyo'),
        'Crop diagnosis\n'
        'Common rust · Maize\n'
        'Confidence: 94%\n'
        '\n'
        'Treatment\n'
        '• Mancozeb 80% WP\n'
        '\n'
        'AI advice.\n'
        '\n'
        'Get AbbAbiyo',
      );
    });

    test('turns AI Markdown into plain lines', () {
      final section = ShareSection.fromMarkdown(
        'Fall armyworm is a **pest**.\n\n'
        '## Control\n'
        '- Hand-pick the *larvae*\n'
        '1. Spray in the evening',
      );
      expect(section.lines, [
        'Fall armyworm is a pest.',
        '',
        'Control',
        '• Hand-pick the larvae',
        '1. Spray in the evening',
      ]);
    });

    test('an AI answer carries its question', () {
      final answer = ChatMessage(
        id: 'a',
        role: ChatRole.assistant,
        text: 'Use 100 kg of NPS per hectare.',
        createdAt: DateTime(2026, 10, 18),
      );
      final content = chatAnswerShareContent(
        answer,
        enL10n,
        question: '  How much NPS for teff? ',
      );
      expect(content.title, enL10n.shareQuestion('How much NPS for teff?'));
      expect(content.sections.single.lines, ['Use 100 kg of NPS per hectare.']);
      expect(content.disclaimer, enL10n.chatDisclaimer);
      expect(chatAnswerShareContent(answer, enL10n).title, enL10n.chatTitle);
    });
  });

  group('ShareSheet', () {
    Future<void> openSheet(WidgetTester tester, FakeShareService share) async {
      await pumpApp(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showShareSheet(context, _content),
              child: const Text('open'),
            ),
          ),
        ),
        repositories: fakeRepositoryOverrides(share: share),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    String fullText() => _content.toPlainText(
      footer: enL10n.shareFooter(AppConfig.playStoreUrl),
    );

    testWidgets('opens SMS directly and closes', (tester) async {
      final share = FakeShareService(installed: {ShareTarget.sms});
      await openSheet(tester, share);
      expect(find.text(fullText()), findsOneWidget);

      await tester.tap(find.text(enL10n.shareSms));
      await tester.pumpAndSettle();
      expect(share.opened.single, (ShareTarget.sms, fullText()));
      expect(find.text(enL10n.shareSheetTitle), findsNothing);
    });

    testWidgets('falls back to the system sheet when Telegram is missing', (
      tester,
    ) async {
      final share = FakeShareService(installed: const {});
      await openSheet(tester, share);
      await tester.tap(find.text(enL10n.shareTelegram));
      await tester.pumpAndSettle();
      expect(share.opened, isEmpty);
      expect(share.sharedTexts.single, fullText());
    });

    testWidgets('shares the card as a PNG image', (tester) async {
      final share = FakeShareService();
      await openSheet(tester, share);
      await tester.tap(find.text(enL10n.shareFormatImage));
      await tester.pumpAndSettle();
      expect(find.byType(ShareCard), findsOneWidget);
      expect(find.text(enL10n.shareGetApp), findsOneWidget);

      // Rendering the image needs real async work.
      await tester.runAsync(() async {
        await tester.tap(find.text(enL10n.shareImageButton));
        for (var i = 0; i < 50 && share.sharedImages.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
      final png = share.sharedImages.single;
      // PNG signature.
      expect(png.sublist(0, 4), Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]));
    });

    testWidgets('closes and explains when sharing fails', (tester) async {
      await openSheet(
        tester,
        FakeShareService(failure: Exception('No activity')),
      );
      await tester.tap(find.text(enL10n.shareMoreApps));
      await tester.pumpAndSettle();
      expect(find.text(enL10n.shareSheetTitle), findsNothing);
      expect(find.text(enL10n.shareFailed), findsOneWidget);
    });
  });
}
