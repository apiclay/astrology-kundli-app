import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/services/astrology_api_service.dart';
import '../theme/app_theme.dart';
import 'astro_markdown_view.dart';
import 'cosmic_visuals.dart';
import 'kundli_chart_card.dart';
import 'lo_shu_grid_card.dart';
import 'specialized_views.dart';

/// Consumer-grade visual response renderer for all 40 ApiClay `@astrology` routes.
/// Routes major suites to purpose-built charts, gauges, and Markdown readers,
/// and renders all other endpoints with clean editorial cards (hiding raw API noise
/// unless Developer Mode is enabled in Settings).
class AstroResponseView extends StatefulWidget {
  const AstroResponseView({
    super.key,
    required this.result,
    this.primaryName = 'You',
    this.partnerName = 'Partner',
    this.developerMode = false,
  });

  final AstrologyCallResult result;
  final String primaryName;
  final String partnerName;
  final bool developerMode;

  @override
  State<AstroResponseView> createState() => _AstroResponseViewState();
}

class _AstroResponseViewState extends State<AstroResponseView> {
  bool _showRawJson = false;

  static const Set<String> _hiddenTechKeys = {
    'success',
    'status',
    'has_name',
    'profile_id',
    'blended_into_score',
    'mode',
    'question_index',
    'count',
    'language',
    'system',
    'max_score',
    'scoring_method',
    'unavailable',
    'ascendant_sign_number',
    'lagna_sign',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final data = widget.result.data;
    final path = widget.result.route.path;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.developerMode) ...[
          Row(
            children: [
              Chip(
                avatar:
                    Icon(Icons.bolt_rounded, size: 15, color: scheme.primary),
                label: Text(
                  'POST ${widget.result.route.vendorRoute}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _showRawJson = !_showRawJson),
                icon: Icon(
                  _showRawJson ? Icons.dashboard_rounded : Icons.code_rounded,
                  size: 17,
                ),
                label: Text(_showRawJson ? 'Visual View' : 'JSON'),
              ),
              IconButton(
                tooltip: 'Copy JSON response',
                icon: const Icon(Icons.copy_rounded, size: 17),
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
        ],
        if (_showRawJson && widget.developerMode)
          _buildRawJsonCard(data)
        else
          _buildConsumerVisuals(context, path, data),
      ],
    );
  }

  Widget _buildConsumerVisuals(
    BuildContext context,
    String path,
    dynamic data,
  ) {
    // 1. Birth Chart & Ashtakavarga
    final chart = VedicChartData.tryParse(data);
    if (chart != null && data is Map) {
      final dasha = data['current_dasha'] as Map<dynamic, dynamic>?;
      final sarva =
          data['ashtakavarga']?['sarvashtakavarga'] as Map<dynamic, dynamic>?;
      final scoresRaw = sarva?['scores'] as List<dynamic>? ?? const [];
      final scores = scoresRaw
          .map((e) => e is int ? e : int.tryParse('$e') ?? 0)
          .toList();
      final totalBindus = sarva?['total'] is int ? sarva!['total'] as int : null;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KundliChartCard(chart: chart),
          const SizedBox(height: 14),
          if (dasha != null) ...[
            DashaProgressCard(dashaData: dasha),
            const SizedBox(height: 14),
          ],
          PlanetPositionsCard(planets: chart.planetDetails),
          if (scores.length >= 12) ...[
            const SizedBox(height: 14),
            AshtakavargaBarChart(scores: scores, total: totalBindus),
          ],
        ],
      );
    }

    // 2. Compatibility Matchmaking
    if (path == '/compatibility' && data is Map) {
      return CompatibilityShowcaseView(
        data: data,
        primaryName: widget.primaryName,
        partnerName: widget.partnerName,
      );
    }

    // 3. Lucky Number Check
    if (path == '/numerology/check_number' && data is Map) {
      return LuckyNumberVerdictView(raw: data);
    }

    // 4. Lo Shu Numerology
    final loShu = LoShuGridCard.tryExtract(data);
    if (loShu != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoShuGridCard(numerologyData: loShu),
          const SizedBox(height: 14),
          _buildEditorialFallback(
            context,
            Map<String, dynamic>.from(loShu)..remove('lo_shu'),
            depth: 0,
          ),
        ],
      );
    }

    // 5. Ask AI Astrologer (`/bounty_query`)
    if (path == '/bounty_query' && data is Map && data['replies'] is List) {
      final replies = data['replies'] as List;
      if (replies.isNotEmpty && replies.first is Map) {
        final first = replies.first as Map;
        final freeText = (first['free_text'] ?? '').toString().trim();
        final paidText = (first['paid_text'] ?? '').toString().trim();
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (freeText.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AstroVedaTheme.celestialGold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color:
                            AstroVedaTheme.celestialGold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: AstroMarkdownView(markdown: freeText, compact: true),
                  ),
                  const SizedBox(height: 14),
                ],
                if (paidText.isNotEmpty) AstroMarkdownView(markdown: paidText),
              ],
            ),
          ),
        );
      }
    }

    // 6. Initial Birth Reading (`/initial/chat`)
    if (path == '/initial/chat' && data is Map) {
      return InitialReadingView(raw: data);
    }

    // 7. Gemstone Advisor (`/gemstone`)
    if (path == '/gemstone' && data is Map) {
      return GemstoneAdvisorView(raw: data);
    }

    // 8. Live Transits (`/transit`)
    if (path == '/transit' && data is Map) {
      return LiveTransitsView(data: data);
    }

    // 9. Astrological Attributes (`/astrological-attributes`)
    if (path == '/astrological-attributes' &&
        data is Map &&
        data['data']?['attributes'] is Map) {
      final attrs = data['data']['attributes'] as Map;
      return ElementalAuraCard(attributes: attrs);
    }

    // 10. Clean Editorial Card Fallback for all other routes
    return _buildEditorialFallback(context, data, depth: 0);
  }

  Widget _buildEditorialFallback(
    BuildContext context,
    dynamic value, {
    required int depth,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (value == null) return const SizedBox.shrink();

    if (value is String) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: AstroMarkdownView(markdown: value),
        ),
      );
    }

    if (value is Map) {
      // Unwrap single top-level envelope like {"data": {...}}
      if (depth == 0 && value.containsKey('data') && value['data'] is Map) {
        return _buildEditorialFallback(context, value['data'], depth: 0);
      }

      final entries = value.entries
          .where((e) {
            final key = e.key.toString().toLowerCase();
            if (_hiddenTechKeys.contains(key)) return false;
            if (e.value == null) return false;
            if (e.value is String && (e.value as String).trim().isEmpty) {
              return false;
            }
            if (e.value is List && (e.value as List).isEmpty) return false;
            if (e.value is Map && (e.value as Map).isEmpty) return false;
            return true;
          })
          .toList();

      if (entries.isEmpty) return const SizedBox.shrink();

      final scalars = entries
          .where((e) => e.value is! Map && e.value is! List)
          .toList();
      final complex =
          entries.where((e) => e.value is Map || e.value is List).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (scalars.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 18,
                      runSpacing: 12,
                      children: [
                        for (final e in scalars.where(
                          (s) => s.value.toString().length < 75,
                        ))
                          ConstrainedBox(
                            constraints: const BoxConstraints(
                              minWidth: 110,
                              maxWidth: 280,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _prettyKey(e.key.toString()),
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: isDark
                                        ? AstroVedaTheme.celestialGold
                                        : scheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  e.value.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    for (final e in scalars.where(
                      (s) => s.value.toString().length >= 75,
                    )) ...[
                      const SizedBox(height: 14),
                      Text(
                        _prettyKey(e.key.toString()),
                        style: AstroVedaTheme.serifDisplay(
                          context,
                          size: 16,
                          color: isDark
                              ? AstroVedaTheme.celestialGold
                              : scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AstroMarkdownView(
                        markdown: e.value.toString(),
                        compact: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (complex.isNotEmpty) const SizedBox(height: 12),
          for (final e in complex.take(10)) ...[
            if (depth < 1)
              Card(
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    initiallyExpanded: complex.length <= 3,
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(18, 0, 18, 16),
                    title: Text(
                      _prettyKey(e.key.toString()),
                      style: AstroVedaTheme.serifDisplay(context, size: 16.5),
                    ),
                    children: [
                      _buildEditorialFallback(
                        context,
                        e.value,
                        depth: depth + 1,
                      ),
                    ],
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _prettyKey(e.key.toString()),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: AstroVedaTheme.celestialGold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildEditorialFallback(
                      context,
                      e.value,
                      depth: depth + 1,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
          ],
        ],
      );
    }

    if (value is List) {
      if (value.isEmpty) return const SizedBox.shrink();
      final allStrings = value.every((e) => e is! Map && e is! List);
      if (allStrings) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in value.take(15))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '✦  ',
                      style: TextStyle(color: AstroVedaTheme.celestialGold),
                    ),
                    Expanded(
                      child: AstroMarkdownView(
                        markdown: item.toString(),
                        compact: true,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in value.take(8)) ...[
            _buildEditorialFallback(context, item, depth: depth + 1),
            const SizedBox(height: 8),
          ],
        ],
      );
    }

    return Text(value.toString());
  }

  Widget _buildRawJsonCard(dynamic data) {
    final pretty = const JsonEncoder.withIndent('  ').convert(data);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          pretty,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12.5,
            height: 1.45,
          ),
        ),
      ),
    );
  }

  String _prettyKey(String raw) {
    final cleaned = raw.replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (cleaned.isEmpty) return raw;
    return cleaned
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
