import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../l10n/l10n.dart';
import '../utils/extensions.dart';
import 'feedback.dart';

/// Opens [url] in the browser (or the app that handles it, e.g. the Play
/// Store); shows the address in a message if that fails.
Future<void> openExternalLink(BuildContext context, String url) async {
  var opened = false;
  try {
    opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    opened = false;
  }
  if (!opened && context.mounted) {
    showAppSnackBar(
      context,
      context.l10n.settingsLinkFailed(url),
      type: SnackType.error,
    );
  }
}

/// "By creating an account you agree to the Terms of Use and the Privacy
/// Policy", with both linked.
class LegalNotice extends ConsumerStatefulWidget {
  const LegalNotice({super.key});

  @override
  ConsumerState<LegalNotice> createState() => _LegalNoticeState();
}

class _LegalNoticeState extends ConsumerState<LegalNotice> {
  late final _terms = TapGestureRecognizer();
  late final _privacy = TapGestureRecognizer();

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);
    final style = context.textTheme.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final link = style?.copyWith(
      color: context.colors.primary,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w600,
    );
    _terms.onTap = () => openExternalLink(context, config.termsUrl);
    _privacy.onTap = () => openExternalLink(context, config.privacyPolicyUrl);

    // The sentence comes with markers where the links go, so each language
    // can place them in its own word order.
    const termsMarker = '\u0001';
    const privacyMarker = '\u0002';
    final sentence = l10n.legalAgreement(termsMarker, privacyMarker);
    final spans = <InlineSpan>[];
    for (final part in sentence.split(
      RegExp(
        '(?=[$termsMarker$privacyMarker])|(?<=[$termsMarker$privacyMarker])',
      ),
    )) {
      spans.add(switch (part) {
        termsMarker => TextSpan(
          text: l10n.settingsTermsOfUse,
          style: link,
          recognizer: _terms,
        ),
        privacyMarker => TextSpan(
          text: l10n.settingsPrivacyPolicy,
          style: link,
          recognizer: _privacy,
        ),
        _ => TextSpan(text: part),
      });
    }

    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: TextAlign.center,
    );
  }
}
