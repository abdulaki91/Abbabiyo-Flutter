import 'package:flutter/foundation.dart';

import '../widgets/simple_markdown.dart';

/// Something a farmer shares (a diagnosis, a treatment, an AI answer), in a
/// form that renders both as plain text and as an image card.
@immutable
final class ShareContent {
  const ShareContent({
    required this.kind,
    required this.title,
    this.subtitle,
    this.sections = const [],
    this.disclaimer,
  });

  /// What is shared, e.g. "Crop diagnosis".
  final String kind;
  final String title;
  final String? subtitle;
  final List<ShareSection> sections;

  /// Safety note shown after the content.
  final String? disclaimer;

  /// The message sent to Telegram, WhatsApp or SMS. [footer] (the app's
  /// store link) goes last.
  String toPlainText({required String footer}) {
    final buffer = StringBuffer()
      ..writeln(kind)
      ..writeln(title);
    if (subtitle case final subtitle?) buffer.writeln(subtitle);
    for (final section in sections) {
      buffer.writeln();
      if (section.heading case final heading?) buffer.writeln(heading);
      section.lines.forEach(buffer.writeln);
    }
    if (disclaimer case final disclaimer?) {
      buffer
        ..writeln()
        ..writeln(disclaimer);
    }
    buffer
      ..writeln()
      ..write(footer);
    return buffer.toString();
  }
}

@immutable
final class ShareSection {
  const ShareSection({this.heading, required this.lines});

  /// Plain-text section from Markdown (AI text): bullets become "•" lines
  /// and headings get an empty line before them.
  factory ShareSection.fromMarkdown(String markdown, {String? heading}) {
    final lines = <String>[];
    for (final block in parseMarkdownBlocks(markdown)) {
      final text = stripMarkdown(block.text);
      switch (block.kind) {
        case MarkdownBlockKind.heading:
          if (lines.isNotEmpty) lines.add('');
          lines.add(text);
        case MarkdownBlockKind.bullet:
          lines.add('• $text');
        case MarkdownBlockKind.numbered:
          lines.add('${block.marker} $text');
        case MarkdownBlockKind.paragraph:
          lines.add(text);
      }
    }
    return ShareSection(heading: heading, lines: lines);
  }

  /// A heading over "•" bullet lines.
  factory ShareSection.bullets(String heading, Iterable<String> items) =>
      ShareSection(
        heading: heading,
        lines: [for (final item in items) '• ${stripMarkdown(item)}'],
      );

  final String? heading;
  final List<String> lines;
}
