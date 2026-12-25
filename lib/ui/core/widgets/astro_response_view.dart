import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/services/astrology_api_service.dart';
import '../theme/app_theme.dart';
import 'kundli_chart_card.dart';
import 'lo_shu_grid_card.dart';

/// Flagship visual renderer for all 40 ApiClay `@astrology` endpoints:
/// - Interactive North & South Indian Kundli Chart when `planets` arrive
/// - Current Dasha & Moon Nakshatra highlights when `/charts` data arrives
/// - 3x3 Lo Shu Numerology Grid when `lo_shu` arrives
/// - AI Astrologer chat bubbles for `/initial/chat` & `/bounty_query`
/// - Clean structured cards + toggleable raw JSON inspector with 1-tap Copy
class AstroResponseView extends StatefulWidget {
  const AstroResponseView({
    super.key,
    required this.result,
  });

  final AstrologyCallResult result;

  @override
  State<AstroResponseView> createState() => _AstroResponseViewState();
}

class _AstroResponseViewState extends State<AstroResponseView> {
  bool _showRawJson = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = widget.result.data;
    final chart = VedicChartData.tryParse(data);
    final loShu = LoShuGridCard.tryExtract(data);
    final isChatRoute = widget.result.route.path == '/initial/chat' ||
        widget.result.route.path == '/bounty_query';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.result.isDemoPreview)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: scheme.tertiary.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: scheme.tertiary, size: 19),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Demo Preview Mode — open Settings (gear icon) and add your free ApiClay public App ID (app_...) to run live Vedic calculations.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Chip(
              avatar: Icon(Icons.bolt_rounded, size: 16, color: scheme.primary),
              label: Text(
                'POST ${widget.result.route.vendorRoute}',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => setState(() => _showRawJson = !_showRawJson),
              icon: Icon(
                _showRawJson ? Icons.dashboard_rounded : Icons.code_rounded,
                size: 18,
              ),
              label: Text(_showRawJson ? 'Visual View' : 'JSON'),
            ),
            IconButton(
              tooltip: 'Copy JSON response',
              icon: const Icon(Icons.copy_rounded, size: 18),
              onPressed: () {
                final pretty =
                    const JsonEncoder.withIndent('  ').convert(data);
                Clipboard.setData(ClipboardData(text: pretty));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied JSON response')),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_showRawJson)
          _buildRawJsonCard(data)
        else ...[
          if (chart != null) ...[
            KundliChartCard(chart: chart),
            const SizedBox(height: 12),
            if (data is Map) _buildChartHighlights(context, data),
          ],
          if (loShu != null) ...[
            LoShuGridCard(numerologyData: loShu),
            const SizedBox(height: 12),
          ],
          if (isChatRoute && data is Map && data['response'] is Map) ...[
            _buildAiChatBubbles(
              context,
              Map<String, dynamic>.from(data['response'] as Map),
            ),
            const SizedBox(height: 12),
          ] else
            _buildStructuredValue(context, data, depth: 0),
        ],
      ],
    );
  }

  Widget _buildChartHighlights(BuildContext context, Map<dynamic, dynamic> data) {
    final dasha = data['current_dasha'] as Map<dynamic, dynamic>?;
    final nameInfo = data['name_letter_info'] as Map<dynamic, dynamic>?;
    if (dasha == null && nameInfo == null) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pills = <(String, String)>[
      if (dasha?['current_dasha_string'] != null)
        ('Active Dasha', '${dasha!['current_dasha_string']}'),
      if (dasha?['birth_nakshatra'] != null)
        ('Birth Nakshatra', '${dasha!['birth_nakshatra']}'),
      if (nameInfo?['recommended_letter'] != null)
        (
          'Lucky Name Sound',
          '${nameInfo!['recommended_letter']} (${nameInfo['recommended_letter_devanagari'] ?? ''})',
        ),
    ];
    if (pills.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              for (final p in pills)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.$1.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: isDark
                            ? AstroVedaTheme.celestialGold
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p.$2,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAiChatBubbles(
    BuildContext context,
    Map<String, dynamic> response,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final entry in response.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: entry.key == 'your_question'
                    ? (isDark
                        ? const Color(0xFF282052)
                        : scheme.primaryContainer)
                    : (isDark ? const Color(0xFF111632) : Colors.white),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: entry.key == 'your_question'
                      ? scheme.secondary.withValues(alpha: 0.55)
                      : AstroVedaTheme.celestialGold.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        entry.key == 'your_question'
                            ? Icons.person_rounded
                            : Icons.auto_awesome_rounded,
                        size: 16,
                        color: entry.key == 'your_question'
                            ? scheme.secondary
                            : AstroVedaTheme.celestialGold,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _humanizeKey(entry.key),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: entry.key == 'your_question'
                              ? scheme.secondary
                              : (isDark
                                  ? AstroVedaTheme.celestialGold
                                  : scheme.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildStructuredValue(context, entry.value, depth: 1),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRawJsonCard(dynamic data) {
    final pretty = const JsonEncoder.withIndent('  ').convert(data);
    return Card(
      color: const Color(0xFF070A18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          pretty,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            height: 1.48,
            color: Color(0xFFE2E8F0),
          ),
        ),
      ),
    );
  }

  Widget _buildStructuredValue(
    BuildContext context,
    dynamic value, {
    required int depth,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (value == null) return const Text('—');
    if (value is String || value is num || value is bool) {
      return SelectableText(
        value.toString(),
        style: textTheme.bodyMedium?.copyWith(height: 1.48),
      );
    }

    if (value is List) {
      if (value.isEmpty) {
        return Text(
          'No items returned.',
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < value.length && i < 30; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _buildStructuredValue(
                    context,
                    value[i],
                    depth: depth + 1,
                  ),
                ),
              ),
            ),
          if (value.length > 30)
            Text(
              '+ ${value.length - 30} more items (tap JSON to inspect all)',
              style: textTheme.bodySmall,
            ),
        ],
      );
    }

    if (value is Map) {
      final entries = value.entries
          .where((e) => e.key != 'success' && e.key != 'status')
          .toList();
      final scalarEntries = entries
          .where((e) => e.value is! Map && e.value is! List)
          .toList();
      final nestedEntries = entries
          .where((e) => e.value is Map || e.value is List)
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (scalarEntries.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Wrap(
                  spacing: 18,
                  runSpacing: 12,
                  children: [
                    for (final entry in scalarEntries)
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 130,
                          maxWidth: 460,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _humanizeKey(entry.key.toString()),
                              style: textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                            const SizedBox(height: 3),
                            SelectableText(
                              entry.value?.toString() ?? '—',
                              style: textTheme.bodyMedium?.copyWith(height: 1.4),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          for (final entry in nestedEntries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: depth >= 1
                  ? ExpansionTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      title: Text(
                        _humanizeKey(entry.key.toString()),
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      children: [
                        _buildStructuredValue(
                          context,
                          entry.value,
                          depth: depth + 1,
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(
                            _humanizeKey(entry.key.toString()),
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                        _buildStructuredValue(
                          context,
                          entry.value,
                          depth: depth + 1,
                        ),
                      ],
                    ),
            ),
        ],
      );
    }

    return SelectableText(value.toString());
  }

  String _humanizeKey(String raw) {
    return raw
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
