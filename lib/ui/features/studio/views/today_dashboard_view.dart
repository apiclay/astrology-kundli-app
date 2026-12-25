import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/cosmic_visuals.dart';
import '../view_models/astrology_view_model.dart';

/// BestKundli × Astrotalk inspired Bright Consumer Home Feed ("My Today").
/// Features 3 color-blocked hero action banners, Astrotalk-style 4-tile services,
/// live Active Vimshottari Dasha, and live Elemental Energy & Lucky Aura.
class TodayDashboardView extends StatelessWidget {
  const TodayDashboardView({
    super.key,
    required this.viewModel,
    required this.onEditProfile,
    required this.onLaunchRoute,
    required this.onSelectTab,
  });

  final AstrologyViewModel viewModel;
  final VoidCallback onEditProfile;
  final ValueChanged<AstrologyRouteSpec> onLaunchRoute;
  final ValueChanged<AstroVedaTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final profile = viewModel.primaryProfile;
    final chartRes = viewModel.resultFor('/charts');
    final attrRes = viewModel.resultFor('/astrological-attributes');
    final chartLoading = viewModel.isLoadingRoute('/charts');
    final attrLoading = viewModel.isLoadingRoute('/astrological-attributes');

    final chartMap = chartRes?.data is Map ? chartRes!.data as Map : null;
    final ascSign = (chartMap?['ascendant_sign'] ?? 'Virgo').toString();
    final dashaMap = chartMap?['current_dasha'] as Map<dynamic, dynamic>?;
    final birthNakshatra = (dashaMap?['birth_nakshatra'] ?? 'Rohini').toString();
    final sarvaTotal = chartMap?['ashtakavarga']?['sarvashtakavarga']?['total'];

    String moonSign = 'Taurus';
    String sunSign = 'Cancer';
    final rawPlanets = chartMap?['planets'];
    if (rawPlanets is List) {
      for (final p in rawPlanets) {
        if (p is Map) {
          final n = (p['name'] ?? '').toString().toLowerCase();
          if (n == 'moon' && p['sign'] != null) moonSign = '${p['sign']}';
          if (n == 'sun' && p['sign'] != null) sunSign = '${p['sign']}';
        }
      }
    }

    final attrsMap = attrRes?.data is Map
        ? (attrRes!.data['data']?['attributes'] as Map<dynamic, dynamic>?)
        : null;
    final firstName = profile.name.split(' ').first;
    final isHi = profile.language == 'hi';
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // 1. BestKundli-style Top 3 Vibrant Color-Blocked Action Tiles
        LayoutBuilder(
          builder: (context, box) {
            final tiles = [
              _ColorBannerCard(
                gradient: const [Color(0xFF6D28D9), Color(0xFF4C1D95)],
                icon: Icons.diamond_rounded,
                bigValue: '${ZodiacMeta.signGlyph(ascSign)} $ascSign Lagna',
                label: 'Open Birth Kundli & 12 Planets',
                onTap: () => onSelectTab(AstroVedaTab.kundli),
              ),
              _ColorBannerCard(
                gradient: const [Color(0xFF15803D), Color(0xFF166534)],
                icon: Icons.auto_awesome_rounded,
                bigValue: '${dashaMap?['mahadasha_lord'] ?? 'Jupiter'} · ${dashaMap?['antardasha_lord'] ?? 'Venus'}',
                label: 'Ask AI Astrologer Free',
                onTap: () => onSelectTab(AstroVedaTab.aiGuru),
              ),
              _ColorBannerCard(
                gradient: const [Color(0xFFB91C1C), Color(0xFF7F1D1D)],
                icon: Icons.favorite_rounded,
                bigValue: sarvaTotal != null ? '$sarvaTotal Bindus' : 'Kundli Match',
                label: 'Check Compatibility & Gun Milan',
                onTap: () => onSelectTab(AstroVedaTab.match),
              ),
            ];
            if (box.maxWidth >= 640) {
              return Row(
                children: [
                  Expanded(child: tiles[0]),
                  const SizedBox(width: 12),
                  Expanded(child: tiles[1]),
                  const SizedBox(width: 12),
                  Expanded(child: tiles[2]),
                ],
              );
            }
            return Column(
              children: [
                tiles[0],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: tiles[1]),
                    const SizedBox(width: 10),
                    Expanded(child: tiles[2]),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 14),

        // 2. Astrotalk-style Warm Welcome & Instant AI Chat Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? const [Color(0xFF1E1A3E), Color(0xFF131733)]
                  : const [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
            ),
            border: Border.all(
              color: isDark
                  ? const Color(0x45F6C15A)
                  : const Color(0xFFFDE68A),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isHi
                              ? 'नमस्ते, $firstName — आपका दैनिक ज्योतिष'
                              : 'Good Cosmic Alignment, $firstName',
                          style: AstroVedaTheme.serifDisplay(context, size: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${ZodiacMeta.signGlyph(ascSign)} $ascSign Rising · ${ZodiacMeta.signGlyph(moonSign)} $moonSign Moon ($birthNakshatra) · ${ZodiacMeta.signGlyph(sunSign)} $sunSign Sun',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () => onSelectTab(AstroVedaTab.aiGuru),
                    style: FilledButton.styleFrom(
                      backgroundColor: AstroVedaTheme.saffronGold,
                      foregroundColor: const Color(0xFF18181B),
                    ),
                    icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                    label: const Text(
                      'Chat Now →',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Astrotalk 4-Tile Service Strip
              LayoutBuilder(
                builder: (context, sBox) {
                  final cols = sBox.maxWidth >= 600 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: cols,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: cols == 4 ? 1.85 : 2.2,
                    children: [
                      _QuickServiceCard(
                        icon: Icons.grid_3x3_rounded,
                        title: 'Lo Shu Grid',
                        sub: '3×3 Numerology',
                        color: const Color(0xFFD97706),
                        onTap: () => onLaunchRoute(
                          AstrologyRouteCatalog.byPath('/numerology/quick'),
                        ),
                      ),
                      _QuickServiceCard(
                        icon: Icons.pin_rounded,
                        title: 'Lucky Number',
                        sub: 'Phone & Vehicle',
                        color: AstroVedaTheme.templeCrimson,
                        onTap: () => onLaunchRoute(
                          AstrologyRouteCatalog.byPath('/numerology/check_number'),
                        ),
                      ),
                      _QuickServiceCard(
                        icon: Icons.public_rounded,
                        title: 'Live Transits',
                        sub: 'Current Gochar',
                        color: AstroVedaTheme.cosmicCyan,
                        onTap: () => onLaunchRoute(
                          AstrologyRouteCatalog.byPath('/transit'),
                        ),
                      ),
                      _QuickServiceCard(
                        icon: Icons.hexagon_rounded,
                        title: 'Gemstones',
                        sub: 'Ratna & Mantra',
                        color: AstroVedaTheme.emeraldAura,
                        onTap: () => onLaunchRoute(
                          AstrologyRouteCatalog.byPath('/gemstone'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3. Active Vimshottari Dasha Progress Card
        if (dashaMap != null) ...[
          DashaProgressCard(dashaData: dashaMap),
          const SizedBox(height: 14),
        ] else if (chartLoading) ...[
          const _LoadingNotice('Loading your Vimshottari Dasha...'),
          const SizedBox(height: 14),
        ],

        // 4. Today's Cosmic Energy & Lucky Aura Card
        if (attrsMap != null) ...[
          ElementalAuraCard(attributes: attrsMap),
          const SizedBox(height: 14),
        ] else if (attrLoading) ...[
          const _LoadingNotice("Loading today's cosmic energy & lucky aura..."),
          const SizedBox(height: 14),
        ],

        // 5. Explore More Vedic Suites Footer Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.explore_rounded,
                  color: AstroVedaTheme.templeCrimson,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '40 Full Vedic Astrology, Lal Kitab, BNN, Vastu & Ayurveda Tools',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Every tool runs live from your birth chart — zero backend required.',
                        style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => onSelectTab(AstroVedaTab.explore),
                  child: const Text('Browse All 40 →'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorBannerCard extends StatelessWidget {
  const _ColorBannerCard({
    required this.gradient,
    required this.icon,
    required this.bigValue,
    required this.label,
    required this.onTap,
  });

  final List<Color> gradient;
  final IconData icon;
  final String bigValue;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 22),
            const SizedBox(height: 6),
            Text(
              bigValue,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickServiceCard extends StatelessWidget {
  const _QuickServiceCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String sub;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AstroVedaTheme.obsidianElevated : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? color.withValues(alpha: 0.3)
                : AstroVedaTheme.cardBorderLight,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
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

class _LoadingNotice extends StatelessWidget {
  const _LoadingNotice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
