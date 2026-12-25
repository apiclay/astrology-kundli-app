import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Authentic 3x3 Lo Shu Numerology Grid, Core Numbers & Planes of Expression
/// parsed directly from ApiClay `@astrology` `/numerology*` responses.
class LoShuGridCard extends StatelessWidget {
  const LoShuGridCard({
    super.key,
    required this.numerologyData,
  });

  final Map<String, dynamic> numerologyData;

  static Map<String, dynamic>? tryExtract(dynamic raw) {
    if (raw is! Map) return null;
    if (raw['lo_shu'] is Map) return Map<String, dynamic>.from(raw);
    if (raw['data'] is Map && (raw['data'] as Map)['lo_shu'] is Map) {
      return Map<String, dynamic>.from(raw['data'] as Map);
    }
    return null;
  }

  static const List<int> _order = [4, 9, 2, 3, 5, 7, 8, 1, 6];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loShu = numerologyData['lo_shu'] as Map<dynamic, dynamic>? ?? {};
    final grid = loShu['grid'] as Map<dynamic, dynamic>? ?? {};
    final planes = loShu['planes'] as Map<dynamic, dynamic>? ?? {};

    final metrics = [
      ('Life Path', numerologyData['life_path']),
      ('Destiny', numerologyData['destiny_number']),
      ('Psychic', numerologyData['psychic_number']),
      ('Soul Urge', numerologyData['soul_urge']),
      ('Personal Yr', numerologyData['personal_year']),
    ].where((m) => m.$2 != null).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.grid_3x3_rounded,
                  color: isDark ? AstroVedaTheme.celestialGold : scheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Lo Shu Sacred Numerology Grid',
                  style: AstroVedaTheme.serifDisplay(context, size: 19),
                ),
              ],
            ),
            if (metrics.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final m in metrics)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AstroVedaTheme.obsidianElevated
                            : scheme.primaryContainer.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AstroVedaTheme.celestialGold
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${m.$2}',
                            style: AstroVedaTheme.serifDisplay(
                              context,
                              size: 24,
                              color: isDark
                                  ? AstroVedaTheme.celestialGold
                                  : scheme.primary,
                            ),
                          ),
                          Text(
                            m.$1,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 24,
              runSpacing: 18,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 276,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 9,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 9,
                      mainAxisSpacing: 9,
                    ),
                    itemBuilder: (context, idx) {
                      final digit = _order[idx];
                      final countRaw = grid['$digit'] ?? grid[digit];
                      final count = countRaw is int
                          ? countRaw
                          : int.tryParse('$countRaw') ?? 0;
                      final present = count > 0;
                      final display = present
                          ? List.filled(count.clamp(1, 5), '$digit').join()
                          : '—';

                      return Container(
                        decoration: BoxDecoration(
                          gradient: present && isDark
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF2B224C),
                                    Color(0xFF1A1B3A),
                                  ],
                                )
                              : null,
                          color: present
                              ? (isDark ? null : scheme.primaryContainer)
                              : (isDark
                                  ? const Color(0xFF0A0D20)
                                  : scheme.surfaceContainerHighest),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: present
                                ? AstroVedaTheme.celestialGold
                                : scheme.outlineVariant,
                            width: present ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              display,
                              style: AstroVedaTheme.serifDisplay(
                                context,
                                size: 22,
                                color: present
                                    ? (isDark
                                        ? AstroVedaTheme.celestialGold
                                        : scheme.primary)
                                    : scheme.onSurfaceVariant
                                        .withValues(alpha: 0.35),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '#$digit',
                              style: TextStyle(
                                fontSize: 10,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                if (planes.isNotEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PLANES OF EXPRESSION',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            color: AstroVedaTheme.celestialGold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final entry in planes.entries.take(5))
                          if (entry.value is Map) ...[
                            _PlaneBar(plane: entry.value as Map),
                            const SizedBox(height: 10),
                          ],
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaneBar extends StatelessWidget {
  const _PlaneBar({required this.plane});

  final Map<dynamic, dynamic> plane;

  @override
  Widget build(BuildContext context) {
    final label = (plane['label'] ?? '').toString();
    final score = (plane['score'] ?? '').toString();
    final strength = (plane['strength'] ?? '').toString().toLowerCase();
    final frac = strength.contains('strong') || score.contains('Complete')
        ? 1.0
        : (strength.contains('partial') || score.contains('2/3') ? 0.66 : 0.33);
    final color = frac >= 0.9
        ? AstroVedaTheme.emeraldAura
        : (frac >= 0.6
            ? AstroVedaTheme.celestialGold
            : AstroVedaTheme.mysticViolet);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
            ),
            Text(
              score,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: frac,
            minHeight: 6,
            backgroundColor: scheme.outlineVariant.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
