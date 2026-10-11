import 'package:flutter/material.dart';

List<String> descriptionBullets(String? text) {
  if (text == null) return const [];
  final lines = text
      .split(RegExp(r'[\r\n]+'))
      .map((l) => l.trim().replaceFirst(RegExp(r'^([-•*·]|\d+[.)])\s*'), ''))
      .where((l) => l.isNotEmpty)
      .toList();

  if (lines.length == 1) {
    final sentences = lines.first
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (sentences.length > 1) return sentences;
  }
  return lines;
}

class BulletDescription extends StatelessWidget {
  const BulletDescription({
    super.key,
    required this.text,
    this.maxItems,
    this.style,
    this.compact = false,
  });

  final String? text;

  /// Show only the first [maxItems] points and a "+N more" hint.
  final int? maxItems;
  final TextStyle? style;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final all = descriptionBullets(text);
    if (all.isEmpty) return const SizedBox.shrink();

    final shown = maxItems == null ? all : all.take(maxItems!).toList();
    final hidden = all.length - shown.length;
    final textStyle = style ??
        (compact ? theme.textTheme.bodySmall : theme.textTheme.bodyMedium);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in shown)
          Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 1.5 : 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7, right: 8),
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    line,
                    style: textStyle,
                    maxLines: maxItems == null ? null : 2,
                    overflow: maxItems == null ? null : TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2, left: 13),
            child: Text(
              '+$hidden more',
              style: textStyle?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}