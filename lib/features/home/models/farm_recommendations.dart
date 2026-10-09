import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';
import '../../../core/utils/ethiopian_calendar.dart';
import '../../../core/widgets/simple_markdown.dart';

/// AI farming recommendations for a farm (`POST /api/recommendations`).
@immutable
final class FarmRecommendations {
  const FarmRecommendations({
    required this.tips,
    this.season,
    this.seasonText = '',
  });

  factory FarmRecommendations.fromJson(JsonMap json) {
    final seasonText = json.readString('season');
    return FarmRecommendations(
      seasonText: seasonText,
      season: EthiopianSeason.tryParse(seasonText),
      tips: parseTips(json.readString('recommendations')),
    );
  }

  /// Short, actionable tips (Markdown markers removed).
  final List<String> tips;
  final EthiopianSeason? season;

  /// Season as sent by the backend (English).
  final String seasonText;

  /// Turns the backend's free-text answer into a list of tips: list items
  /// when present, otherwise non-empty lines; intro lines ending with ':'
  /// are dropped.
  static List<String> parseTips(String text) {
    final blocks = parseMarkdownBlocks(text);
    final items = blocks.where(
      (b) =>
          b.kind == MarkdownBlockKind.bullet ||
          b.kind == MarkdownBlockKind.numbered,
    );
    final source = items.isNotEmpty
        ? items
        : blocks.where(
            (b) => b.kind != MarkdownBlockKind.heading && !b.text.endsWith(':'),
          );
    return [
      for (final block in source)
        if (stripMarkdown(block.text) case final tip when tip.isNotEmpty) tip,
    ];
  }
}
