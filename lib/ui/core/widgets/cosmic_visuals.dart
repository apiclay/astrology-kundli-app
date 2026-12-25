import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shared zodiac & planetary glyph helpers for luxury consumer astrology cards.
class ZodiacMeta {
  const ZodiacMeta._();

  static String signGlyph(String sign) {
    final s = sign.toLowerCase();
    if (s.contains('aries') || s.contains('mesh')) return '♈';
    if (s.contains('taurus') || s.contains('vrish')) return '♉';
    if (s.contains('gemini') || s.contains('mithun')) return '♊';
    if (s.contains('cancer') || s.contains('kark')) return '♋';
    if (s.contains('leo') || s.contains('simh')) return '♌';
    if (s.contains('virgo') || s.contains('kanya')) return '♍';
    if (s.contains('libra') || s.contains('tula')) return '♎';
    if (s.contains('scorpio') || s.contains('vrishch')) return '♏';
    if (s.contains('sagittarius') || s.contains('dhanu')) return '♐';
    if (s.contains('capricorn') || s.contains('makar')) return '♑';
    if (s.contains('aquarius') || s.contains('kumbh')) return '♒';
    if (s.contains('pisces') || s.contains('meen')) return '♓';
    return '✦';
  }

  static String signNameFromNumber(int n) {
    const names = [
      'Aries',
      'Taurus',
      'Gemini',
      'Cancer',
      'Leo',
      'Virgo',
      'Libra',
      'Scorpio',
      'Sagittarius',
      'Capricorn',
      'Aquarius',
      'Pisces',
    ];
    return names[(n - 1).clamp(0, 11)];
  }

  static String planetGlyph(String planet) {
    final p = planet.toLowerCase();
    if (p.startsWith('sun')) return '☉';
    if (p.startsWith('moo')) return '☽';
    if (p.startsWith('mar')) return '♂';
    if (p.startsWith('mer')) return '☿';
    if (p.startsWith('jup')) return '♃';
    if (p.startsWith('ven')) return '♀';
    if (p.startsWith('sat')) return '♄';
    if (p.startsWith('rah')) return '☊';
    if (p.startsWith('ket')) return '☋';
    if (p.startsWith('ura')) return '♅';
    if (p.startsWith('nep')) return '♆';
    if (p.startsWith('plu')) return '♇';
    if (p.startsWith('asc')) return '↑';
    return '★';
  }

  static Color planetColor(String planet) {
    final p = planet.toLowerCase();
    if (p.startsWith('sun')) return const Color(0xFFF59E0B);
    if (p.startsWith('moo')) return const Color(0xFF93C5FD);
    if (p.startsWith('mar')) return const Color(0xFFF87171);
    if (p.startsWith('mer')) return const Color(0xFF34D399);
    if (p.startsWith('jup')) return const Color(0xFFFBBF24);
    if (p.startsWith('ven')) return const Color(0xFFF472B6);
    if (p.startsWith('sat')) return const Color(0xFFA78BFA);
    if (p.startsWith('rah') || p.startsWith('ket')) {
      return const Color(0xFF38BDF8);
    }
    return AstroVedaTheme.celestialGold;
  }

  static Color parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final cleaned = hex.replaceFirst('#', '').trim();
    if (cleaned.length == 6) {
      final val = int.tryParse('FF$cleaned', radix: 16);
      if (val != null) return Color(val);
    }
    return fallback;
  }
}

/// Animated luminous circular progress gauge for Compatibility, Strength & Lucky scores.
class ScoreRingGauge extends StatelessWidget {
  const ScoreRingGauge({
    super.key,
    required this.score,
    this.maxScore = 100,
    required this.label,
    this.subtitle,
    this.size = 136,
    this.accentColor,
    this.onDarkSurface = false,
  });

  final double score;
  final double maxScore;
  final String label;
  final String? subtitle;
  final double size;
  final Color? accentColor;
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final fraction = (score / math.max(1, maxScore)).clamp(0.0, 1.0);
    final ringColor = accentColor ??
        (fraction >= 0.72
            ? const Color(0xFF34D399)
            : fraction >= 0.52
                ? AstroVedaTheme.saffronGold
                : AstroVedaTheme.cosmicRose);
    final scheme = Theme.of(context).colorScheme;
    final labelCol = onDarkSurface ? Colors.white : scheme.onSurface;
    final subCol =
        onDarkSurface ? const Color(0xFFCBD5E1) : scheme.onSurfaceVariant;
    final trackCol = onDarkSurface
        ? Colors.white.withValues(alpha: 0.16)
        : scheme.outlineVariant.withValues(alpha: 0.55);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animVal, _) {
        final shownValue = (animVal * maxScore);
        final numText = maxScore == 100
            ? '${shownValue.toStringAsFixed(0)}%'
            : shownValue.toStringAsFixed(1);
        return SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              progress: animVal,
              color: ringColor,
              trackColor: trackCol,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      numText,
                      style: AstroVedaTheme.serifDisplay(
                        context,
                        size: size * 0.24,
                        color: ringColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: labelCol,
                          ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              color: subCol,
                            ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 8;
    const strokeW = 9.5;

    final track = Paint()
      ..color = trackColor
      ..strokeWidth = strokeW
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    final sweep = 2 * math.pi * progress;
    if (sweep > 0.01) {
      final glow = Paint()
        ..color = color.withValues(alpha: 0.28)
        ..strokeWidth = strokeW + 6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        glow,
      );

      final arc = Paint()
        ..color = color
        ..strokeWidth = strokeW
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        arc,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

/// Visual 12-planet positions table parsed directly from `/charts`.
class PlanetPositionsCard extends StatelessWidget {
  const PlanetPositionsCard({
    super.key,
    required this.planets,
  });

  final List<Map<String, dynamic>> planets;

  @override
  Widget build(BuildContext context) {
    if (planets.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.blur_circular_rounded,
                  color: isDark ? AstroVedaTheme.celestialGold : scheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Planetary Placements',
                    overflow: TextOverflow.ellipsis,
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                ),
                Text(
                  '${planets.length} Bodies',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final p in planets) _PlanetTile(planet: p),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanetTile extends StatelessWidget {
  const _PlanetTile({required this.planet});

  final Map<String, dynamic> planet;

  @override
  Widget build(BuildContext context) {
    final name = (planet['name'] ?? '').toString();
    final signNum = planet['sign_number'] is int
        ? planet['sign_number'] as int
        : int.tryParse('${planet['sign_number']}') ?? 1;
    final sign = (planet['sign'] ?? ZodiacMeta.signNameFromNumber(signNum))
        .toString();
    final house = planet['house'];
    final degree = (planet['degree'] ?? '').toString();
    final retro = planet['retro'] == true;
    final pColor = ZodiacMeta.planetColor(name);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 218,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: isDark
            ? AstroVedaTheme.obsidianElevated.withValues(alpha: 0.85)
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: pColor.withValues(alpha: isDark ? 0.34 : 0.28),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: pColor.withValues(alpha: 0.16),
              border: Border.all(color: pColor.withValues(alpha: 0.5)),
            ),
            child: Center(
              child: Text(
                ZodiacMeta.planetGlyph(name),
                style: TextStyle(fontSize: 17, color: pColor),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    if (retro) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AstroVedaTheme.cosmicRose.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'R',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            color: AstroVedaTheme.cosmicRose,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${ZodiacMeta.signGlyph(sign)} $sign${degree.isNotEmpty ? ' · $degree' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                ),
              ],
            ),
          ),
          if (house != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: pColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'H$house',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: pColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Visual Vimshottari Mahadasha & Antardasha timeline progress card from `/charts`.
class DashaProgressCard extends StatelessWidget {
  const DashaProgressCard({
    super.key,
    required this.dashaData,
  });

  final Map<dynamic, dynamic> dashaData;

  static String _shortDate(dynamic raw) {
    final s = (raw ?? '').toString();
    if (s.length >= 10) return s.substring(0, 10);
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final maha = dashaData['mahadasha'] as Map<dynamic, dynamic>?;
    final antar = dashaData['antardasha'] as Map<dynamic, dynamic>?;
    final chain = (dashaData['current_dasha_string'] ?? '').toString();
    final nakshatra = (dashaData['birth_nakshatra'] ?? '').toString();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gold = isDark ? AstroVedaTheme.celestialGold : scheme.primary;

    final mahaLord =
        (maha?['lord'] ?? dashaData['mahadasha_lord'] ?? '').toString();
    final mahaDur = (maha?['duration_years'] as num?)?.toDouble() ?? 0;
    final mahaElap = (maha?['elapsed_years'] as num?)?.toDouble() ?? 0;
    final mahaFrac = mahaDur > 0 ? (mahaElap / mahaDur).clamp(0.0, 1.0) : 0.5;

    final antarLord =
        (antar?['lord'] ?? dashaData['antardasha_lord'] ?? '').toString();
    final antarDur = (antar?['duration_months'] as num?)?.toDouble() ?? 0;
    final antarElap = (antar?['elapsed_months'] as num?)?.toDouble() ?? 0;
    final antarFrac =
        antarDur > 0 ? (antarElap / antarDur).clamp(0.0, 1.0) : 0.25;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline_rounded, color: gold, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Active Vimshottari Dasha',
                    overflow: TextOverflow.ellipsis,
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                ),
                if (nakshatra.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AstroVedaTheme.mysticViolet.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AstroVedaTheme.mysticViolet.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '✦ $nakshatra Nakshatra',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AstroVedaTheme.mysticViolet,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (mahaLord.isNotEmpty) ...[
              const SizedBox(height: 16),
              _DashaBarRow(
                title: '$mahaLord Mahadasha',
                subtitle: maha != null
                    ? '${mahaElap.toStringAsFixed(1)} of ${mahaDur.toStringAsFixed(0)} yrs · ends ${_shortDate(maha['end_date'])}'
                    : 'Major Planetary Period',
                fraction: mahaFrac,
                color: ZodiacMeta.planetColor(mahaLord),
              ),
            ],
            if (antarLord.isNotEmpty) ...[
              const SizedBox(height: 14),
              _DashaBarRow(
                title: '$antarLord Antardasha',
                subtitle: antar != null
                    ? '${antarElap.toStringAsFixed(1)} of ${antarDur.toStringAsFixed(0)} mos · ends ${_shortDate(antar['end_date'])}'
                    : 'Active Sub-Period',
                fraction: antarFrac,
                color: ZodiacMeta.planetColor(antarLord),
              ),
            ],
            if (chain.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '5-Level Sequence:',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  for (final seg in chain.split('-'))
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ZodiacMeta.planetColor(seg).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${ZodiacMeta.planetGlyph(seg)} $seg',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: ZodiacMeta.planetColor(seg),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashaBarRow extends StatelessWidget {
  const _DashaBarRow({
    required this.title,
    required this.subtitle,
    required this.fraction,
    required this.color,
  });

  final String title;
  final String subtitle;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                subtitle,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            backgroundColor: scheme.outlineVariant.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

/// Visual 12-house Sarvashtakavarga strength bar chart parsed from `/charts`.
class AshtakavargaBarChart extends StatelessWidget {
  const AshtakavargaBarChart({
    super.key,
    required this.scores,
    this.total,
  });

  final List<int> scores;
  final int? total;

  @override
  Widget build(BuildContext context) {
    if (scores.length < 12) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final maxVal = scores.reduce(math.max).clamp(32, 60);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  color: isDark ? AstroVedaTheme.celestialGold : scheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Sarvashtakavarga House Strength',
                    overflow: TextOverflow.ellipsis,
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                ),
                if (total != null)
                  Text(
                    '$total Bindus',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AstroVedaTheme.celestialGold,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Houses scoring 28+ bindus signify abundant strength and smooth outcomes.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 136,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 12; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${scores[i]}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: scores[i] >= 30
                                    ? AstroVedaTheme.emeraldAura
                                    : (scores[i] >= 28
                                        ? AstroVedaTheme.celestialGold
                                        : scheme.onSurfaceVariant),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor:
                                      (scores[i] / maxVal).clamp(0.12, 1.0),
                                  widthFactor: 0.72,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(7),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: scores[i] >= 30
                                            ? const [
                                                AstroVedaTheme.emeraldAura,
                                                Color(0xFF059669),
                                              ]
                                            : scores[i] >= 28
                                                ? const [
                                                    AstroVedaTheme.celestialGold,
                                                    AstroVedaTheme.antiqueAmber,
                                                  ]
                                                : [
                                                    scheme.secondary
                                                        .withValues(alpha: 0.7),
                                                    scheme.secondary
                                                        .withValues(alpha: 0.35),
                                                  ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'H${i + 1}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today's Elemental Energy & Lucky Aura card powered live by `/astrological-attributes`.
class ElementalAuraCard extends StatelessWidget {
  const ElementalAuraCard({
    super.key,
    required this.attributes,
  });

  final Map<dynamic, dynamic> attributes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final elem = attributes['elemental_imbalance'] as Map<dynamic, dynamic>?;
    final analysis = (elem?['analysis'] ?? '').toString();
    final balance = elem?['balance'] as Map<dynamic, dynamic>? ?? {};
    final dosha =
        (attributes['dosha_profile']?['astrological_tendency'] ?? '').toString();

    final luckyNumsRaw =
        attributes['lucky_numbers']?['lucky'] as List<dynamic>? ?? [];
    final luckyNums = luckyNumsRaw
        .take(5)
        .map((e) => e is Map ? '${e['number']}' : '$e')
        .toList();

    final luckyLettersRaw =
        attributes['lucky_letters']?['lucky'] as List<dynamic>? ?? [];
    final luckyLetters = luckyLettersRaw
        .take(5)
        .map((e) => e is Map ? '${e['letter']}' : '$e')
        .toList();

    final colorBlocks =
        attributes['lucky_colors']?['element_support'] as List<dynamic>? ?? [];
    final luckyColors = <String>[];
    if (colorBlocks.isNotEmpty && colorBlocks.first is Map) {
      final list = (colorBlocks.first as Map)['support_colors'] as List? ?? [];
      for (final c in list.take(4)) {
        luckyColors.add(c.toString());
      }
    }

    const elemColors = {
      'Fire': Color(0xFFFB7185),
      'Earth': Color(0xFF34D399),
      'Air': Color(0xFF38BDF8),
      'Water': Color(0xFF818CF8),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.wb_sunny_rounded,
                  color: AstroVedaTheme.celestialGold,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Today's Cosmic Energy & Lucky Aura",
                    overflow: TextOverflow.ellipsis,
                    style: AstroVedaTheme.serifDisplay(context, size: 18),
                  ),
                ),
                if (dosha.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AstroVedaTheme.emeraldAura.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dosha,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AstroVedaTheme.emeraldAura,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (analysis.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF151936)
                      : scheme.primaryContainer.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AstroVedaTheme.celestialGold.withValues(alpha: 0.25),
                  ),
                ),
                child: Text(
                  analysis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                      ),
                ),
              ),
            ],
            if (balance.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  for (final entry in balance.entries)
                    SizedBox(
                      width: 180,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${entry.key}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${(entry.value as num).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: elemColors['${entry.key}'] ??
                                      AstroVedaTheme.celestialGold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value:
                                  ((entry.value as num).toDouble() / 50.0)
                                      .clamp(0.05, 1.0),
                              minHeight: 7,
                              backgroundColor:
                                  scheme.outlineVariant.withValues(alpha: 0.5),
                              valueColor: AlwaysStoppedAnimation(
                                elemColors['${entry.key}'] ??
                                    AstroVedaTheme.celestialGold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                if (luckyNums.isNotEmpty)
                  _AuraChipGroup(
                    label: 'LUCKY NUMBERS',
                    values: luckyNums,
                    color: AstroVedaTheme.celestialGold,
                  ),
                if (luckyColors.isNotEmpty)
                  _AuraChipGroup(
                    label: 'SUPPORT COLORS',
                    values: luckyColors,
                    color: AstroVedaTheme.cosmicCyan,
                  ),
                if (luckyLetters.isNotEmpty)
                  _AuraChipGroup(
                    label: 'LUCKY INITIALS',
                    values: luckyLetters,
                    color: AstroVedaTheme.mysticViolet,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AuraChipGroup extends StatelessWidget {
  const _AuraChipGroup({
    required this.label,
    required this.values,
    required this.color,
  });

  final String label;
  final List<String> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141833) : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            values.join(' · '),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
