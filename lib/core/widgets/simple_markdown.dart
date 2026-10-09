import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../utils/extensions.dart';

/// Renders the small Markdown subset Gemini answers use: headings (`#`),
/// bullet (`-`, `*`, `•`) and numbered (`1.`) lists, **bold**, *italic* and
/// `code`. Everything else is shown as plain text. Selectable for copying.
class SimpleMarkdown extends StatelessWidget {
  const SimpleMarkdown(
    this.text, {
    super.key,
    this.style,
    this.selectable = true,
  });

  final String text;
  final TextStyle? style;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final base = style ?? context.textTheme.bodyLarge!;
    final blocks = parseMarkdownBlocks(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(
              top: i == 0
                  ? 0
                  : blocks[i].kind == MarkdownBlockKind.heading
                  ? AppSpacing.md
                  : AppSpacing.xs,
            ),
            child: _Block(block: blocks[i], base: base, selectable: selectable),
          ),
      ],
    );
  }
}

enum MarkdownBlockKind { paragraph, heading, bullet, numbered }

final class MarkdownBlock {
  const MarkdownBlock(this.kind, this.text, {this.marker});

  final MarkdownBlockKind kind;
  final String text;

  /// "1." for numbered items.
  final String? marker;
}

final _heading = RegExp(r'^#{1,6}\s+(.*)$');
final _bullet = RegExp(r'^[-*•]\s+(.*)$');
final _numbered = RegExp(r'^(\d{1,3})[.)]\s+(.*)$');

/// Splits Markdown into blocks (exposed for tests and for list parsing).
List<MarkdownBlock> parseMarkdownBlocks(String source) {
  final blocks = <MarkdownBlock>[];
  for (final rawLine in source.replaceAll('\r\n', '\n').split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final heading = _heading.firstMatch(line);
    final bullet = _bullet.firstMatch(line);
    final numbered = _numbered.firstMatch(line);
    if (heading != null) {
      blocks.add(MarkdownBlock(MarkdownBlockKind.heading, heading.group(1)!));
    } else if (bullet != null) {
      blocks.add(MarkdownBlock(MarkdownBlockKind.bullet, bullet.group(1)!));
    } else if (numbered != null) {
      blocks.add(
        MarkdownBlock(
          MarkdownBlockKind.numbered,
          numbered.group(2)!,
          marker: '${numbered.group(1)}.',
        ),
      );
    } else {
      blocks.add(MarkdownBlock(MarkdownBlockKind.paragraph, line));
    }
  }
  return blocks;
}

/// Removes Markdown emphasis markers, for plain-text uses (lists, titles).
String stripMarkdown(String text) => text
    .replaceAll(RegExp(r'\*\*|__'), '')
    .replaceAll(RegExp(r'(?<!\w)[*_](?!\s)|(?<!\s)[*_](?!\w)'), '')
    .replaceAll('`', '')
    .trim();

class _Block extends StatelessWidget {
  const _Block({
    required this.block,
    required this.base,
    required this.selectable,
  });

  final MarkdownBlock block;
  final TextStyle base;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final style = block.kind == MarkdownBlockKind.heading
        ? base.copyWith(fontWeight: FontWeight.w700)
        : base;
    final span = TextSpan(style: style, children: _inline(block.text, style));
    final textWidget = selectable ? SelectableText.rich(span) : Text.rich(span);
    final marker = switch (block.kind) {
      MarkdownBlockKind.bullet => '•',
      MarkdownBlockKind.numbered => block.marker,
      _ => null,
    };
    if (marker == null) return textWidget;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24,
          child: Text(
            marker,
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(child: textWidget),
      ],
    );
  }

  static final _inlinePattern = RegExp(
    r'\*\*(.+?)\*\*|__(.+?)__|`(.+?)`|\*(?!\s)(.+?)\*|_(?!\s)(.+?)_',
  );

  List<InlineSpan> _inline(String text, TextStyle style) {
    final spans = <InlineSpan>[];
    var index = 0;
    for (final match in _inlinePattern.allMatches(text)) {
      if (match.start > index) {
        spans.add(TextSpan(text: text.substring(index, match.start)));
      }
      final bold = match.group(1) ?? match.group(2);
      final code = match.group(3);
      final italic = match.group(4) ?? match.group(5);
      if (bold != null) {
        spans.add(
          TextSpan(
            text: bold,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else if (code != null) {
        spans.add(
          TextSpan(
            text: code,
            style: TextStyle(
              fontFamily: 'monospace',
              backgroundColor: style.color?.withValues(alpha: 0.08),
            ),
          ),
        );
      } else if (italic != null) {
        spans.add(
          TextSpan(
            text: italic,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      }
      index = match.end;
    }
    if (index < text.length) spans.add(TextSpan(text: text.substring(index)));
    return spans;
  }
}
