import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Native, zero-dependency Markdown renderer styled for sacred Vedic readings.
/// Renders `# / ## / ###` headings, `**bold**`, `*italic*`, bullet lists,
/// and Sanskrit/Devanagari mantras cleanly with zero raw markdown symbols.
class AstroMarkdownView extends StatelessWidget {
  const AstroMarkdownView({
    super.key,
    required this.markdown,
    this.compact = false,
  });

  final String markdown;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AstroVedaTheme.celestialGold : scheme.primary;
    final lines = markdown.replaceAll('\r\n', '\n').split('\n');

    final widgets = <Widget>[];
    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        widgets.add(SizedBox(height: compact ? 5 : 8));
        continue;
      }

      // Skip ugly relative web links like "[More mantras](/mantra?...)"
      if (trimmed.startsWith('- 🔗 [') || trimmed.startsWith('🔗 [')) {
        continue;
      }

      if (trimmed.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: compact ? 8 : 14, bottom: 6),
            child: Text(
              _stripInline(trimmed.substring(2)),
              style: AstroVedaTheme.serifDisplay(
                context,
                size: compact ? 18 : 21,
                color: accent,
              ),
            ),
          ),
        );
      } else if (trimmed.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: compact ? 8 : 13, bottom: 5),
            child: Row(
              children: [
                Container(
                  width: 3.5,
                  height: 16,
                  margin: const EdgeInsets.only(right: 9),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Expanded(
                  child: Text(
                    _stripInline(trimmed.substring(3)),
                    style: AstroVedaTheme.serifDisplay(
                      context,
                      size: compact ? 15.5 : 17.5,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (trimmed.startsWith('### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 3),
            child: Text(
              _stripInline(trimmed.substring(4)),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
            ),
          ),
        );
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        final leadingSpaces = line.length - line.trimLeft().length;
        final indent = leadingSpaces >= 2 ? 18.0 : 4.0;
        final content = trimmed.substring(2).trim();
        final isPositive = content.startsWith('✅');
        final isCaution = content.startsWith('⛔');
        widgets.add(
          Padding(
            padding: EdgeInsets.only(left: indent, bottom: 4.5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isPositive && !isCaution)
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 8),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: scheme.onSurface.withValues(alpha: 0.92),
                          ),
                      children: _parseInline(
                        content,
                        baseColor: scheme.onSurface.withValues(alpha: 0.92),
                        boldColor: scheme.onSurface,
                        italicColor: accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.55,
                      color: scheme.onSurface.withValues(alpha: 0.92),
                    ),
                children: _parseInline(
                  trimmed,
                  baseColor: scheme.onSurface.withValues(alpha: 0.92),
                  boldColor: scheme.onSurface,
                  italicColor: accent,
                ),
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  String _stripInline(String s) =>
      s.replaceAll('**', '').replaceAll('*', '').trim();

  List<InlineSpan> _parseInline(
    String text, {
    required Color baseColor,
    required Color boldColor,
    required Color italicColor,
  }) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'(\*\*[^*]+\*\*|\*[^*]+\*)');
    var start = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > start) {
        spans.add(
          TextSpan(
            text: text.substring(start, m.start),
            style: TextStyle(color: baseColor),
          ),
        );
      }
      final token = m.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: boldColor,
            ),
          ),
        );
      } else if (token.startsWith('*') && token.endsWith('*')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: italicColor,
            ),
          ),
        );
      }
      start = m.end;
    }
    if (start < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(start),
          style: TextStyle(color: baseColor),
        ),
      );
    }
    return spans;
  }
}
