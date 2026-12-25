import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Authentic 3x3 Lo Shu Numerology Grid & core number summary parsed directly
/// from ApiClay `@astrology` `/numerology*` responses.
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

  // Traditional Lo Shu sacred square order (rows top -> bottom)
  static const List<int> _order = [4, 9, 2, 3, 5, 7, 8, 1, 6];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loShu = numerologyData['lo_shu'] as Map<dynamic, dynamic>? ?? {};
    final grid = loShu['grid'] as Map<dynamic, dynamic>? ?? {};

    final metrics = [
      ('Life Path', numerologyData['life_path']),
      ('Destiny', numerologyData['destiny_number']),
      ('Psychic', numerologyData['psychic_number']),
      ('Soul Urge', numerologyData['soul_urge']),
      ('Personal Yr', numerologyData['personal_year']),
    ].where((m) => m.$2 != null).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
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
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF192045)
                            : scheme.primaryContainer.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AstroVedaTheme.celestialGold
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${m.$2}',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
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
            const SizedBox(height: 16),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 9,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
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
                        color: present
                            ? (isDark
                                ? const Color(0xFF28224A)
                                : scheme.primaryContainer)
                            : (isDark
                                ? const Color(0xFF0B0F26)
                                : scheme.surfaceContainerHighest),
                        borderRadius: BorderRadius.circular(14),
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
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: present
                                  ? (isDark
                                      ? AstroVedaTheme.celestialGold
                                      : scheme.primary)
                                  : scheme.onSurfaceVariant
                                      .withValues(alpha: 0.4),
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
            ),
          ],
        ),
      ),
    );
  }
}
