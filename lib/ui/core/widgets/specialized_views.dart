import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'astro_markdown_view.dart';
import 'cosmic_visuals.dart';

/// Purpose-built Compatibility & Matchmaking consumer showcase (`/compatibility`).
class CompatibilityShowcaseView extends StatelessWidget {
  const CompatibilityShowcaseView({
    super.key,
    required this.data,
    required this.primaryName,
    required this.partnerName,
  });

  final Map<dynamic, dynamic> data;
  final String primaryName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final master = data['master_compatibility'] as Map<dynamic, dynamic>?;
    final numerology =
        data['numerology_compatibility'] as Map<dynamic, dynamic>?;
    final houseComp = data['house_compatibility'] as Map<dynamic, dynamic>?;
    final remediesTop5 = data['remedies_top5'] as List<dynamic>? ??
        (master?['remedies_top5'] as List<dynamic>?) ??
        const [];

    final composite = (master?['advanced_composite_score'] as num?)
            ?.toDouble() ??
        (master?['total_score'] as num?)?.toDouble() ??
        78.0;
    final level = (master?['compatibility_level'] ?? 'Compatible Match')
        .toString();
    final recommendation = (master?['recommendation'] ?? '').toString();

    final numScore = (numerology?['overall_score'] as num?)?.toDouble();
    final numLevel = (numerology?['compatibility_level'] ?? '').toString();
    final numDetail = (numerology?['verdict_detail'] ?? '').toString();
    final comparisons =
        numerology?['comparisons'] as List<dynamic>? ?? const [];

    final paramsMap = master?['parameters'] as Map<dynamic, dynamic>? ?? {};
    final houseDetails =
        houseComp?['house_details'] as List<dynamic>? ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Hero Match Ring Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [
                      Color(0xFF21143B),
                      Color(0xFF15193B),
                      Color(0xFF1E132F),
                    ]
                  : const [
                      Color(0xFF312E81),
                      Color(0xFF4C1D95),
                      Color(0xFF1E293B),
                    ],
            ),
            border: Border.all(
              color: AstroVedaTheme.cosmicRose.withValues(alpha: 0.4),
            ),
          ),
          child: LayoutBuilder(
            builder: (context, mBox) {
              final gauge = ScoreRingGauge(
                score: composite,
                maxScore: 100,
                label: level,
                subtitle: 'Composite Score',
                size: 148,
                onDarkSurface: true,
                accentColor: composite >= 72
                    ? const Color(0xFF4ADE80)
                    : const Color(0xFFFACC15),
              );
              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$primaryName  ♥  $partnerName',
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontFamilyFallback: ['Times New Roman', 'serif'],
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (recommendation.isNotEmpty)
                    Text(
                      recommendation,
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (numScore != null)
                        _DarkStatPill(
                          label: 'Numerology',
                          value: '${numScore.toStringAsFixed(0)}% · $numLevel',
                          color: const Color(0xFF4ADE80),
                        ),
                      if (houseComp?['overall_score'] != null)
                        _DarkStatPill(
                          label: 'House Harmony',
                          value:
                              '${houseComp!['overall_score']}% · ${houseComp['interpretation'] ?? ''}',
                          color: const Color(0xFFFDE047),
                        ),
                    ],
                  ),
                ],
              );

              if (mBox.maxWidth >= 560) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    gauge,
                    const SizedBox(width: 28),
                    Expanded(child: details),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: gauge),
                  const SizedBox(height: 18),
                  details,
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // 2. Numerology Love & Life Path Harmony
        if (comparisons.isNotEmpty || numDetail.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        color: AstroVedaTheme.cosmicRose,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Numerology & Soul Harmony',
                        style: AstroVedaTheme.serifDisplay(context, size: 18),
                      ),
                      const Spacer(),
                      if (numScore != null)
                        Text(
                          '${numScore.toStringAsFixed(0)} / 100',
                          style: const TextStyle(
                            color: AstroVedaTheme.emeraldAura,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  if (numDetail.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      numDetail,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  for (final raw in comparisons.take(4))
                    if (raw is Map && raw['unavailable'] != true) ...[
                      _MatchBarItem(
                        title:
                            '${raw['dimension']} (${raw['number_a'] ?? ''} + ${raw['number_b'] ?? ''})',
                        score: (raw['score'] as num?)?.toDouble() ?? 75,
                        note: (raw['harmony_note'] ?? '').toString(),
                        color: AstroVedaTheme.cosmicRose,
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 3. Vedic Parameters Breakdown
        if (paramsMap.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.balance_rounded,
                        color: AstroVedaTheme.celestialGold,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Vedic Compatibility Dimensions',
                        style: AstroVedaTheme.serifDisplay(context, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  for (final entry in paramsMap.entries.take(6))
                    if (entry.value is Map) ...[
                      _MatchBarItem(
                        title:
                            '${(entry.value as Map)['label'] ?? entry.key}'
                            '${(entry.value as Map)['level'] != null ? ' · ${(entry.value as Map)['level']}' : ''}',
                        score: ((entry.value as Map)['compatibility'] as num?)
                                ?.toDouble() ??
                            ((entry.value as Map)['score'] as num?)
                                ?.toDouble() ??
                            65,
                        note: ((entry.value as Map)['comprehensive_analysis'] ??
                                (entry.value as Map)['summary'] ??
                                '')
                            .toString(),
                        color: AstroVedaTheme.celestialGold,
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 4. House-by-House Harmony
        if (houseDetails.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.home_work_rounded,
                        color: AstroVedaTheme.cosmicCyan,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Key Relationship Houses',
                        style: AstroVedaTheme.serifDisplay(context, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final h in houseDetails.take(6))
                        if (h is Map)
                          Container(
                            width: 156,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AstroVedaTheme.obsidianElevated
                                  : scheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AstroVedaTheme.cosmicCyan
                                    .withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'House ${h['house']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${(h['average_score'] as num?)?.toStringAsFixed(0) ?? '--'}% Harmony',
                                  style: const TextStyle(
                                    color: AstroVedaTheme.cosmicCyan,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'P1: ${(h['person1_score'] as num?)?.toStringAsFixed(0) ?? '-'} · P2: ${(h['person2_score'] as num?)?.toStringAsFixed(0) ?? '-'}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                          color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 5. Top Remedies
        if (remediesTop5.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.spa_rounded,
                        color: AstroVedaTheme.emeraldAura,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Harmonizing Vedic Remedies',
                        style: AstroVedaTheme.serifDisplay(context, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final r in remediesTop5.take(5))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '✦  ',
                            style: TextStyle(color: AstroVedaTheme.emeraldAura),
                          ),
                          Expanded(
                            child: Text(
                              r is Map
                                  ? (r['remedy'] ??
                                          r['description'] ??
                                          r['title'] ??
                                          r.values.first)
                                      .toString()
                                  : r.toString(),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DarkStatPill extends StatelessWidget {
  const _DarkStatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: color,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchBarItem extends StatelessWidget {
  const _MatchBarItem({
    required this.title,
    required this.score,
    required this.note,
    required this.color,
  });

  final String title;
  final double score;
  final String note;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final frac = (score / 100.0).clamp(0.05, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
            Text(
              '${score.toStringAsFixed(0)}%',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: frac,
            minHeight: 7,
            backgroundColor: scheme.outlineVariant.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            note,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
          ),
        ],
      ],
    );
  }
}

/// Purpose-built Lucky Number Verdict & Vibration card (`/numerology/check_number`).
class LuckyNumberVerdictView extends StatelessWidget {
  const LuckyNumberVerdictView({
    super.key,
    required this.raw,
  });

  final Map<dynamic, dynamic> raw;

  @override
  Widget build(BuildContext context) {
    final data = (raw['data'] is Map ? raw['data'] as Map : raw);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final inputNum = (data['input']?['number'] ?? '').toString();
    final system = (data['system'] ?? 'chaldean').toString().toUpperCase();
    final verdict = data['verdict'] as Map<dynamic, dynamic>?;
    final verdictIcon = (verdict?['icon'] ?? '✨').toString();
    final verdictLabel =
        (verdict?['label'] ?? 'Numerology Vibration Analyzed').toString();
    final verdictLevel = (verdict?['level'] ?? '').toString();

    final reduction = data['reduction'] as Map<dynamic, dynamic>?;
    final steps = (reduction?['steps'] as List<dynamic>? ?? [])
        .map((e) => '$e')
        .toList();
    final rootNum = reduction?['root'] ?? data['root_profile']?['number'];
    final compound = reduction?['compound_meaning'] as Map<dynamic, dynamic>?;

    final rootProfile = data['root_profile'] as Map<dynamic, dynamic>?;
    final meaning = rootProfile?['meaning'] as Map<dynamic, dynamic>?;
    final luckyAttr =
        rootProfile?['lucky_attributes'] as Map<dynamic, dynamic>?;
    final planet = (rootProfile?['planet'] ?? meaning?['ruling_planet'] ?? '')
        .toString();
    final accent = ZodiacMeta.parseHexColor(
      (meaning?['colour_hex'] ?? luckyAttr?['colour_hex'])?.toString(),
      AstroVedaTheme.celestialGold,
    );
    final strength = (meaning?['strength_rating'] as num?)?.toDouble() ?? 8.0;
    final tags = (meaning?['keyword_tags'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final matches = data['matches'] as List<dynamic>? ?? const [];

    final isPositive = verdictLevel.contains('good') ||
        verdictLevel.contains('pure') ||
        verdictLevel.contains('strong');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Verdict & Reduction Hero Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent.withValues(alpha: isDark ? 0.28 : 0.16),
                isDark ? const Color(0xFF121530) : Colors.white,
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.2),
          ),
          child: Wrap(
            spacing: 20,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (isPositive
                                ? AstroVedaTheme.emeraldAura
                                : AstroVedaTheme.celestialGold)
                            .withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$verdictIcon  $verdictLabel',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: isPositive
                              ? AstroVedaTheme.emeraldAura
                              : AstroVedaTheme.celestialGold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$inputNum  →  ${steps.join(' → ')}',
                      style: AstroVedaTheme.serifDisplay(context, size: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${meaning?['emoji'] ?? '✦'} ${meaning?['label'] ?? 'Root $rootNum'} · Ruled by $planet ($system)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    if (compound?['name'] != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${compound!['name']}: ${compound['plain_english'] ?? ''}',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(height: 1.48),
                      ),
                    ],
                  ],
                ),
              ),
              ScoreRingGauge(
                score: strength,
                maxScore: 10,
                label: 'Vibration',
                subtitle: '$planet · ${meaning?['element'] ?? ''}',
                size: 132,
                accentColor: accent,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Lucky Attributes & Traits Bento
        if (luckyAttr != null || tags.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sacred Resonance & Lucky Elements',
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (luckyAttr?['stone'] != null)
                        _MetaBadge(
                          icon: Icons.diamond_outlined,
                          label: 'Gemstone',
                          value: '${luckyAttr!['stone']}',
                          color: accent,
                        ),
                      if (luckyAttr?['metal'] != null)
                        _MetaBadge(
                          icon: Icons.shield_moon_outlined,
                          label: 'Metal',
                          value: '${luckyAttr!['metal']}',
                          color: AstroVedaTheme.celestialGold,
                        ),
                      if (luckyAttr?['day'] != null)
                        _MetaBadge(
                          icon: Icons.calendar_today_rounded,
                          label: 'Power Day',
                          value: '${luckyAttr!['day']}',
                          color: AstroVedaTheme.cosmicCyan,
                        ),
                      if (luckyAttr?['direction'] != null)
                        _MetaBadge(
                          icon: Icons.explore_outlined,
                          label: 'Direction',
                          value: '${luckyAttr!['direction']}',
                          color: AstroVedaTheme.emeraldAura,
                        ),
                      if (luckyAttr?['colour_name'] != null)
                        _MetaBadge(
                          icon: Icons.palette_outlined,
                          label: 'Color',
                          value: '${luckyAttr!['colour_name']}',
                          color: accent,
                        ),
                    ],
                  ),
                  if (tags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 7,
                      runSpacing: 7,
                      children: [
                        for (final t in tags)
                          Chip(
                            label: Text(
                              t[0].toUpperCase() + t.substring(1),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 3. Birth Profile Alignment Bars
        if (matches.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alignment With Your Birth Numbers',
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                  const SizedBox(height: 14),
                  for (final m in matches)
                    if (m is Map) ...[
                      _MatchBarItem(
                        title:
                            '${m['label']} (#${m['number']})${m['match'] == true ? ' · Direct Match ★' : ''}',
                        score: (((m['compatibility']?['score'] as num?)
                                        ?.toDouble() ??
                                    7.5) *
                                10)
                            .clamp(0, 100),
                        note:
                            (m['compatibility']?['harmony_note'] ?? '').toString(),
                        color: m['match'] == true
                            ? AstroVedaTheme.emeraldAura
                            : accent,
                      ),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AstroVedaTheme.obsidianElevated : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: color,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Jewel-toned Sacred Gemstone Advisor view (`/gemstone`).
class GemstoneAdvisorView extends StatelessWidget {
  const GemstoneAdvisorView({super.key, required this.raw});

  final Map<dynamic, dynamic> raw;

  @override
  Widget build(BuildContext context) {
    final data = (raw['data'] is Map ? raw['data'] as Map : raw);
    final catalog = (data['catalog'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .toList();
    if (catalog.isEmpty) return const SizedBox.shrink();

    // Sort highest suitability_score first so recommended gems lead!
    catalog.sort((a, b) {
      final sa = (a['suitability_score'] as num?)?.toDouble() ?? 0;
      final sb = (b['suitability_score'] as num?)?.toDouble() ?? 0;
      return sb.compareTo(sa);
    });

    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final gem in catalog.take(6)) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              _gemColor('${gem['gem']}'),
                              _gemColor('${gem['gem']}').withValues(alpha: 0.5),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.diamond_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${gem['gem'] ?? ''}'
                              '${gem['gem_hindi'] != null ? ' · ${gem['gem_hindi']}' : ''}',
                              style:
                                  AstroVedaTheme.serifDisplay(context, size: 18),
                            ),
                            Text(
                              '${gem['metal'] ?? ''} · ${gem['finger'] ?? ''} Finger · ${gem['day'] ?? ''} · ${gem['min_ratti'] ?? ''}-${gem['max_ratti'] ?? ''} Ratti',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      if (gem['suitability'] != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _suitabilityColor('${gem['suitability']}')
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${gem['suitability']}'
                                .replaceAll('_', ' ')
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color:
                                  _suitabilityColor('${gem['suitability']}'),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (gem['personalized_summary'] != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${gem['personalized_summary']}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(height: 1.5),
                    ),
                  ],
                  if (gem['mantra'] != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AstroVedaTheme.celestialGold
                            .withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.music_note_rounded,
                            size: 16,
                            color: AstroVedaTheme.celestialGold,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${gem['mantra']}',
                              style: const TextStyle(
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w700,
                                color: AstroVedaTheme.celestialGold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Color _gemColor(String name) {
    final n = name.toLowerCase();
    if (n.contains('emerald') || n.contains('panna')) {
      return const Color(0xFF10B981);
    }
    if (n.contains('ruby') || n.contains('coral')) {
      return const Color(0xFFEF4444);
    }
    if (n.contains('sapphire') && n.contains('blue')) {
      return const Color(0xFF3B82F6);
    }
    if (n.contains('yellow')) return const Color(0xFFF59E0B);
    if (n.contains('pearl') || n.contains('diamond')) {
      return const Color(0xFF94A3B8);
    }
    return AstroVedaTheme.mysticViolet;
  }

  Color _suitabilityColor(String s) {
    final l = s.toLowerCase();
    if (l.contains('primary') || l.contains('benefic') || l.contains('recommend')) {
      return AstroVedaTheme.emeraldAura;
    }
    if (l.contains('caution') || l.contains('avoid')) {
      return AstroVedaTheme.cosmicRose;
    }
    return AstroVedaTheme.celestialGold;
  }
}

/// Live Planetary Sky Board (`/transit`).
class LiveTransitsView extends StatelessWidget {
  const LiveTransitsView({super.key, required this.data});

  final Map<dynamic, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final transit = data['current_transit'] as Map<dynamic, dynamic>?;
    final positions =
        (transit?['planetary_positions'] as List<dynamic>? ?? [])
            .whereType<Map>()
            .toList();
    if (positions.isEmpty) return const SizedBox.shrink();

    final analysis = data['transit_analysis'] as Map<dynamic, dynamic>?;
    final retroList =
        (analysis?['retrograde_planets'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList();

    final normalized = positions
        .map(
          (p) => <String, dynamic>{
            'name': p['name'],
            'sign': p['zodiac_sign'],
            'sign_number': p['zodiac_sign_number'] ?? 1,
            'degree': (p['formatted_position'] ?? '')
                .toString()
                .split(' ')
                .take(2)
                .join(' '),
            'retro': p['is_retrograde'] == true || p['isRetro'] == 'true',
          },
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (analysis != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  _MetaBadge(
                    icon: Icons.bolt_rounded,
                    label: 'Fastest Mover',
                    value: '${analysis['fastest_moving'] ?? 'Moon'}',
                    color: AstroVedaTheme.cosmicCyan,
                  ),
                  _MetaBadge(
                    icon: Icons.public_rounded,
                    label: 'Ayanamsha',
                    value: '${transit?['ayanamsha'] ?? 'Lahiri'} Sidereal',
                    color: AstroVedaTheme.celestialGold,
                  ),
                  if (retroList.isNotEmpty)
                    _MetaBadge(
                      icon: Icons.replay_rounded,
                      label: 'Retrograde Now',
                      value: retroList.join(', '),
                      color: AstroVedaTheme.cosmicRose,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        PlanetPositionsCard(planets: normalized),
      ],
    );
  }
}

/// Soul Blueprint view for `/initial/chat`.
class InitialReadingView extends StatelessWidget {
  const InitialReadingView({super.key, required this.raw});

  final Map<dynamic, dynamic> raw;

  @override
  Widget build(BuildContext context) {
    final resp = raw['response'] as Map<dynamic, dynamic>?;
    if (resp == null) return const SizedBox.shrink();
    final ascList = resp['ascendant'] as List<dynamic>? ?? [];
    final asc = ascList.isNotEmpty && ascList.first is Map
        ? ascList.first as Map
        : null;
    final houses = (resp['personal_characteristics'] as List<dynamic>? ?? [])
        .whereType<Map>()
        .toList();
    final details = resp['planet_details'] as Map<dynamic, dynamic>?;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (asc != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        ZodiacMeta.signGlyph('${asc['ascendant'] ?? ''}'),
                        style: const TextStyle(
                          fontSize: 28,
                          color: AstroVedaTheme.celestialGold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${asc['ascendant'] ?? ''} Ascendant Blueprint',
                              style:
                                  AstroVedaTheme.serifDisplay(context, size: 20),
                            ),
                            Text(
                              'Ruler: ${asc['ascendant_lord'] ?? ''} · Nakshatra: ${asc['ascendant_nakshatra'] ?? ''} · Fasting Day: ${asc['day_for_fasting'] ?? ''}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (asc['flagship_qualities'] != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Core Strengths',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AstroVedaTheme.emeraldAura,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${asc['flagship_qualities']}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(height: 1.52),
                    ),
                  ],
                  if (asc['general_prediction'] != null) ...[
                    const SizedBox(height: 12),
                    AstroMarkdownView(
                      markdown: '${asc['general_prediction']}',
                      compact: true,
                    ),
                  ],
                  if (asc['gayatri_mantra'] != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AstroVedaTheme.celestialGold
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AstroVedaTheme.celestialGold
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PERSONAL GAYATRI MANTRA',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.9,
                              color: AstroVedaTheme.celestialGold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${asc['gayatri_mantra']}',
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w700,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (details != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (details['lucky_gem'] is List &&
                      (details['lucky_gem'] as List).isNotEmpty)
                    _MetaBadge(
                      icon: Icons.diamond_outlined,
                      label: 'Lucky Gems',
                      value: (details['lucky_gem'] as List).take(3).join(', '),
                      color: AstroVedaTheme.emeraldAura,
                    ),
                  if (details['lucky_colors'] is List &&
                      (details['lucky_colors'] as List).isNotEmpty)
                    _MetaBadge(
                      icon: Icons.palette_outlined,
                      label: 'Lucky Colors',
                      value:
                          (details['lucky_colors'] as List).take(3).join(', '),
                      color: AstroVedaTheme.celestialGold,
                    ),
                  if (details['lucky_letters'] is List &&
                      (details['lucky_letters'] as List).isNotEmpty)
                    _MetaBadge(
                      icon: Icons.abc_rounded,
                      label: 'Lucky Letters',
                      value: (details['lucky_letters'] as List)
                          .take(5)
                          .join(' · '),
                      color: AstroVedaTheme.mysticViolet,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (houses.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '12-House Life Insights',
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                  const SizedBox(height: 12),
                  for (final h in houses.take(6))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'House ${h['current_house']} · ${ZodiacMeta.signGlyph('${h['current_zodiac'] ?? ''}')} ${h['current_zodiac'] ?? ''} (Lord: ${h['lord_of_zodiac'] ?? ''})',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AstroVedaTheme.celestialGold,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${h['personalised_prediction'] ?? ''}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(height: 1.48),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
