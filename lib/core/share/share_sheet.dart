import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../utils/extensions.dart';
import '../widgets/images.dart';
import 'share_content.dart';
import 'share_service.dart';

/// Lets the farmer send [content] to Telegram, WhatsApp or SMS, as text or
/// as an image card. Every share carries the app's store link.
Future<void> showShareSheet(BuildContext context, ShareContent content) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => ShareSheet(content: content),
  );
}

/// App-bar button that opens [showShareSheet].
class ShareIconButton extends StatelessWidget {
  const ShareIconButton({super.key, required this.content});

  /// Built on tap, so it always reflects the current language.
  final ShareContent Function() content;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.shareAction,
      onPressed: () => showShareSheet(context, content()),
      icon: const Icon(Icons.share_rounded),
    );
  }
}

class ShareSheet extends ConsumerStatefulWidget {
  const ShareSheet({super.key, required this.content});

  final ShareContent content;

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> {
  final _cardKey = GlobalKey();
  var _asImage = false;
  var _busy = false;

  ShareService get _service => ref.read(shareServiceProvider);

  String get _text => widget.content.toPlainText(
    footer: context.l10n.shareFooter(AppConfig.playStoreUrl),
  );

  /// Where the iPad share popover points.
  Rect? get _origin {
    final box = context.findRenderObject() as RenderBox?;
    return box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.shareFailed;
    try {
      await action();
      if (mounted) navigator.pop();
    } on Object {
      // Snack bars show under the sheet, so close it first.
      if (mounted) navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _sendTo(ShareTarget target) => _run(() async {
    final text = _text;
    // Not installed: let the farmer pick another app.
    if (!await _service.openApp(target, text)) {
      await _service.shareText(
        text,
        subject: widget.content.title,
        origin: _origin,
      );
    }
  });

  Future<void> _shareMore() => _run(
    () => _service.shareText(
      _text,
      subject: widget.content.title,
      origin: _origin,
    ),
  );

  Future<void> _shareImage() => _run(() async {
    final caption = context.l10n.shareFooter(AppConfig.playStoreUrl);
    final png = await _captureCard();
    await _service.shareImage(
      png,
      fileName: 'abbabiyo-${DateTime.now().millisecondsSinceEpoch}.png',
      text: caption,
      origin: _origin,
    );
  });

  Future<Uint8List> _captureCard() async {
    final boundary =
        _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.shareSheetTitle, style: context.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                icon: const Icon(Icons.notes_rounded),
                label: Text(l10n.shareFormatText),
              ),
              ButtonSegment(
                value: true,
                icon: const Icon(Icons.image_outlined),
                label: Text(l10n.shareFormatImage),
              ),
            ],
            selected: {_asImage},
            onSelectionChanged: (selection) =>
                setState(() => _asImage = selection.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          Flexible(
            child: _asImage
                ? SingleChildScrollView(
                    child: FittedBox(
                      fit: BoxFit.fitWidth,
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: ShareCard(content: widget.content),
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: AppRadius.lgAll,
                    ),
                    child: SingleChildScrollView(
                      child: Text(_text, style: context.textTheme.bodySmall),
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (_asImage) ...[
            FilledButton.icon(
              onPressed: _busy ? null : _shareImage,
              icon: const Icon(Icons.share_rounded),
              label: Text(l10n.shareImageButton),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.shareImageHint,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ] else
            Row(
              children: [
                _TargetButton(
                  icon: Icons.telegram,
                  color: const Color(0xFF229ED9),
                  label: l10n.shareTelegram,
                  onTap: _busy ? null : () => _sendTo(ShareTarget.telegram),
                ),
                _TargetButton(
                  icon: Icons.chat_rounded,
                  color: const Color(0xFF1DA851),
                  label: l10n.shareWhatsApp,
                  onTap: _busy ? null : () => _sendTo(ShareTarget.whatsApp),
                ),
                _TargetButton(
                  icon: Icons.sms_rounded,
                  color: colors.primary,
                  label: l10n.shareSms,
                  onTap: _busy ? null : () => _sendTo(ShareTarget.sms),
                ),
                _TargetButton(
                  icon: Icons.more_horiz_rounded,
                  color: colors.secondary,
                  label: l10n.shareMoreApps,
                  onTap: _busy ? null : _shareMore,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TargetButton extends StatelessWidget {
  const _TargetButton({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.lgAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The image version of [content]: a branded card, always in the light
/// theme and at a fixed width so every phone produces the same picture.
class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.content});

  final ShareContent content;

  static const width = 360.0;
  static const _maxLinesPerSection = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MediaQuery.withNoTextScaling(
      child: Theme(
        data: AppTheme.light,
        child: Builder(
          builder: (context) {
            final colors = context.colors;
            final text = context.textTheme;
            return Container(
              width: width,
              color: colors.surface,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 40),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Abbabiyo',
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              content.kind,
                              style: text.labelMedium?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    content.title,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleLarge,
                  ),
                  if (content.subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  for (final section in content.sections) ...[
                    const SizedBox(height: AppSpacing.md),
                    if (section.heading case final heading?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: Text(
                          heading,
                          style: text.titleSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                    for (final line in section.lines.take(_maxLinesPerSection))
                      Text(
                        line,
                        maxLines: 5,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    if (section.lines.length > _maxLinesPerSection)
                      Text('…', style: text.bodyMedium),
                  ],
                  if (content.disclaimer case final disclaimer?) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.semanticColors.warningContainer,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Text(
                        disclaimer,
                        style: text.bodySmall?.copyWith(
                          color: context.semanticColors.onWarningContainer,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Icon(
                        Icons.download_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.shareGetApp,
                          style: text.labelLarge?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
