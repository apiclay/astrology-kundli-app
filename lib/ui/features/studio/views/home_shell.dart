import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/birth_profile_sheet.dart';
import '../../../core/widgets/cosmic_visuals.dart';
import '../../../core/widgets/setup_dialog.dart';
import '../view_models/astrology_view_model.dart';
import 'ai_guru_tab_view.dart';
import 'explore_tab_view.dart';
import 'kundli_tab_view.dart';
import 'match_tab_view.dart';
import 'route_runner_page.dart';
import 'today_dashboard_view.dart';

/// BestKundli × Astrotalk inspired 3-column responsive portal on web/desktop
/// and clean bottom-nav mobile app on phones.
class AstroVedaHomeShell extends StatelessWidget {
  const AstroVedaHomeShell({
    super.key,
    required this.viewModel,
  });

  final AstrologyViewModel viewModel;

  void _openProfileEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BirthProfileSheet(
        title: 'Your Birth Profile',
        initial: viewModel.primaryProfile,
        onSave: viewModel.updatePrimaryProfile,
      ),
    );
  }

  void _openPartnerEditor(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BirthProfileSheet(
        title: 'Partner Birth Profile',
        initial: viewModel.partnerProfile,
        onSave: viewModel.updatePartnerProfile,
      ),
    );
  }

  void _openApiClaySetup(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ApiClaySetupDialog(
        initialConfig: viewModel.config,
        developerMode: viewModel.developerMode,
        onSave: viewModel.updateApiClayConfig,
        onToggleDeveloperMode: viewModel.setDeveloperMode,
      ),
    );
  }

  void _openRoute(BuildContext context, AstrologyRouteSpec route) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RouteRunnerPage(route: route, viewModel: viewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            final showRightRail = constraints.maxWidth >= 1180;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final activeIdx = AstroVedaTab.values.indexOf(viewModel.activeTab);

            final centerContent = switch (viewModel.activeTab) {
              AstroVedaTab.today => TodayDashboardView(
                  viewModel: viewModel,
                  onEditProfile: () => _openProfileEditor(context),
                  onLaunchRoute: (r) => _openRoute(context, r),
                  onSelectTab: viewModel.selectTab,
                ),
              AstroVedaTab.kundli => KundliTabView(
                  viewModel: viewModel,
                  onEditProfile: () => _openProfileEditor(context),
                  onLaunchRoute: (r) => _openRoute(context, r),
                ),
              AstroVedaTab.match => MatchTabView(
                  viewModel: viewModel,
                  onEditPartner: () => _openPartnerEditor(context),
                  onLaunchRoute: (r) => _openRoute(context, r),
                ),
              AstroVedaTab.aiGuru => AiGuruTabView(viewModel: viewModel),
              AstroVedaTab.explore => ExploreTabView(
                  viewModel: viewModel,
                  onLaunchRoute: (r) => _openRoute(context, r),
                ),
            };

            return Scaffold(
              body: Column(
                children: [
                  // 1. BestKundli-style Temple Crimson Top Utility Strip (Desktop)
                  if (isDesktop)
                    Container(
                      color: const Color(0xFF7F1D1D),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 7,
                      ),
                      child: Row(
                        children: [
                          for (final item in [
                            ('Numerology', '/numerology/quick'),
                            ('Karma', '/karma'),
                            ('Vastu', '/vastu'),
                            ('Lal Kitab', '/lal-kitab'),
                            ('Lomanshadi', '/lomanshadi'),
                            ('Yoga', '/yoga/prescription'),
                            ('Meditation', '/meditation/prescription'),
                          ]) ...[
                            InkWell(
                              onTap: () => _openRoute(
                                context,
                                AstrologyRouteCatalog.byPath(item.$2),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 2,
                                ),
                                child: Text(
                                  item.$1,
                                  style: const TextStyle(
                                    color: Color(0xFFFEF3C7),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const Text(
                              '|',
                              style: TextStyle(
                                color: Color(0x55FEF3C7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const Spacer(),
                          InkWell(
                            onTap: () =>
                                viewModel.selectTab(AstroVedaTab.aiGuru),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: Color(0xFF4ADE80),
                                    size: 8,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'AI Astrologer Online',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 2. Crisp White Main Navbar with Quick Pills & Astrotalk CTA
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AstroVedaTheme.midnightRail : Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        // Brand Emblem
                        InkWell(
                          onTap: () => viewModel.selectTab(AstroVedaTab.today),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(11),
                                  gradient: const LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFFDC2626),
                                      Color(0xFFD97706),
                                    ],
                                  ),
                                ),
                                child: const Icon(
                                  Icons.wb_sunny_rounded,
                                  color: Colors.white,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'AstroVeda',
                                    style: AstroVedaTheme.serifDisplay(
                                      context,
                                      size: 20,
                                      color: isDark
                                          ? const Color(0xFFF6C15A)
                                          : AstroVedaTheme.templeCrimson,
                                    ),
                                  ),
                                  if (isDesktop)
                                    Text(
                                      'Vedic Kundli & AI Jyotish',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isDesktop) ...[
                          const SizedBox(width: 22),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final pill in [
                                    ('Gemstones', '/gemstone'),
                                    ('Rudraksha', '/rudraksh'),
                                    ('RajYog & Sade Sati', '/my/report'),
                                    ('Transits', '/transit'),
                                    ('Lucky Number', '/numerology/check_number'),
                                    ('BNN Nadi', '/bnn'),
                                  ])
                                    Padding(
                                      padding: const EdgeInsets.only(right: 7),
                                      child: ActionChip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(
                                          pill.$1,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        onPressed: () => _openRoute(
                                          context,
                                          AstrologyRouteCatalog.byPath(pill.$2),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ] else
                          const Spacer(),
                        const SizedBox(width: 8),
                        // Bilingual EN / हिन्दी pill
                        OutlinedButton(
                          onPressed: viewModel.toggleLanguage,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                          ),
                          child: Text(
                            viewModel.primaryProfile.language == 'hi'
                                ? 'अA हिन्दी'
                                : 'अA EN',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Switch Light / Dark mode',
                          icon: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_outlined,
                            size: 20,
                          ),
                          onPressed: viewModel.toggleThemeMode,
                        ),
                        IconButton(
                          tooltip: 'ApiClay App Settings',
                          icon: const Icon(Icons.settings_outlined, size: 20),
                          onPressed: () => _openApiClaySetup(context),
                        ),
                        if (isDesktop) ...[
                          const SizedBox(width: 6),
                          FilledButton.icon(
                            onPressed: () =>
                                viewModel.selectTab(AstroVedaTab.aiGuru),
                            style: FilledButton.styleFrom(
                              backgroundColor: AstroVedaTheme.saffronGold,
                              foregroundColor: const Color(0xFF18181B),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 10,
                              ),
                            ),
                            icon: const Icon(Icons.chat_rounded, size: 16),
                            label: const Text(
                              'Ask AI Guru',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // 3. Main 3-Column Living Workspace (Left Nav Card + Center Content + Right Daily Aura Panel)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isDesktop)
                          SizedBox(
                            width: 236,
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(16, 16, 8, 24),
                              children: [
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (final tab in AstroVedaTab.values)
                                          _LeftNavItem(
                                            icon: tab.icon,
                                            label: tab == AstroVedaTab.today
                                                ? 'My Today'
                                                : tab == AstroVedaTab.kundli
                                                    ? 'Birth Kundli'
                                                    : tab == AstroVedaTab.match
                                                        ? 'Kundli Matching'
                                                        : tab ==
                                                                AstroVedaTab
                                                                    .aiGuru
                                                            ? 'AI Astrologer'
                                                            : 'All 40 Tools',
                                            selected: viewModel.activeTab == tab,
                                            onTap: () =>
                                                viewModel.selectTab(tab),
                                          ),
                                        const Divider(height: 20),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            'VEDIC MODULES',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 1.0,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        for (final s in [
                                          (
                                            'Lo Shu Numerology',
                                            Icons.grid_3x3_rounded,
                                            '/numerology/quick'
                                          ),
                                          (
                                            'Lucky Number Check',
                                            Icons.pin_rounded,
                                            '/numerology/check_number'
                                          ),
                                          (
                                            'Lal Kitab Upay',
                                            Icons.menu_book_rounded,
                                            '/lal-kitab'
                                          ),
                                          (
                                            'Live Transits',
                                            Icons.public_rounded,
                                            '/transit'
                                          ),
                                          (
                                            'Vastu Shastra',
                                            Icons.explore_rounded,
                                            '/vastu'
                                          ),
                                          (
                                            'Gemstone Advisor',
                                            Icons.diamond_outlined,
                                            '/gemstone'
                                          ),
                                        ])
                                          _LeftNavItem(
                                            icon: s.$2,
                                            label: s.$1,
                                            selected: false,
                                            onTap: () => _openRoute(
                                              context,
                                              AstrologyRouteCatalog.byPath(s.$3),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Expanded(child: centerContent),
                        if (showRightRail)
                          SizedBox(
                            width: 288,
                            child: _RightCosmicSidebar(
                              viewModel: viewModel,
                              onEditProfile: () => _openProfileEditor(context),
                              onAskTopic: (q) {
                                viewModel.selectTab(AstroVedaTab.aiGuru);
                                viewModel.askAiGuru(q);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: isDesktop
                  ? null
                  : NavigationBar(
                      selectedIndex: activeIdx,
                      onDestinationSelected: (i) =>
                          viewModel.selectTab(AstroVedaTab.values[i]),
                      destinations: [
                        for (final tab in AstroVedaTab.values)
                          NavigationDestination(
                            icon: Icon(tab.icon),
                            label: tab.label,
                          ),
                      ],
                    ),
            );
          },
        );
      },
    );
  }
}

class _LeftNavItem extends StatelessWidget {
  const _LeftNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (isDark
                    ? const Color(0x2EF6C15A)
                    : const Color(0xFFFEE2E2))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? (isDark
                        ? const Color(0xFFF6C15A)
                        : AstroVedaTheme.templeCrimson)
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? (isDark
                            ? const Color(0xFFF6C15A)
                            : AstroVedaTheme.templeCrimson)
                        : scheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// BestKundli-style Right Utility Panel: Live Profile, Daily Cosmic Snapshot & Trending Questions.
class _RightCosmicSidebar extends StatelessWidget {
  const _RightCosmicSidebar({
    required this.viewModel,
    required this.onEditProfile,
    required this.onAskTopic,
  });

  final AstrologyViewModel viewModel;
  final VoidCallback onEditProfile;
  final ValueChanged<String> onAskTopic;

  @override
  Widget build(BuildContext context) {
    final p = viewModel.primaryProfile;
    final chartRes = viewModel.resultFor('/charts');
    final attrRes = viewModel.resultFor('/astrological-attributes');
    final chartMap = chartRes?.data is Map ? chartRes!.data as Map : null;
    final asc = (chartMap?['ascendant_sign'] ?? 'Virgo').toString();
    final dasha = chartMap?['current_dasha'] as Map<dynamic, dynamic>?;
    final nakshatra = (dasha?['birth_nakshatra'] ?? 'Rohini').toString();
    final attrs = attrRes?.data is Map
        ? (attrRes!.data['data']?['attributes'] as Map<dynamic, dynamic>?)
        : null;
    final dosha =
        (attrs?['dosha_profile']?['astrological_tendency'] ?? 'Pitta-Kapha')
            .toString();
    final luckyNums = (attrs?['lucky_numbers']?['lucky'] as List? ?? [])
        .take(4)
        .map((e) => e is Map ? '${e['number']}' : '$e')
        .join(', ');
    final scheme = Theme.of(context).colorScheme;

    const topics = [
      ('#Career', 'What career breakthrough awaits me in the next 12 months?'),
      ('#Marriage', 'When is my most auspicious period for marriage & love?'),
      ('#Wealth', 'How do my wealth houses & Dhan Yogas look this year?'),
      ('#Gemstone', 'Which primary gemstone is safest and strongest for me?'),
      ('#RajYog', 'What are my strongest Raj Yogas in my birth chart?'),
      ('#Vastu', 'What Vastu adjustment will boost my career & peace?'),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 24),
      children: [
        // 1. Birth Profile Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFFFEE2E2),
                      child: Text(
                        p.name.isNotEmpty ? p.name[0].toUpperCase() : 'A',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AstroVedaTheme.templeCrimson,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            '${ZodiacMeta.signGlyph(asc)} $asc Lagna · $nakshatra',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${p.dob} · ${p.tob} · ${p.cityName}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onEditProfile,
                    icon: const Icon(Icons.edit_calendar_rounded, size: 15),
                    label: const Text('Change Birth Details'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 2. Trending Questions Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 16,
                      color: AstroVedaTheme.templeCrimson,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'ASK AI ASTROLOGER',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in topics)
                      ActionChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          t.$1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () => onAskTopic(t.$2),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // 3. Daily Vedic Snapshot Card (BestKundli Daily Panchang style)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.nights_stay_rounded,
                      size: 16,
                      color: AstroVedaTheme.celestialGold,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'DAILY COSMIC SNAPSHOT',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _SnapRow('Lagna Sign', '${ZodiacMeta.signGlyph(asc)} $asc'),
                _SnapRow('Nakshatra', nakshatra),
                _SnapRow(
                  'Mahadasha',
                  '${dasha?['mahadasha_lord'] ?? 'Jupiter'} → ${dasha?['antardasha_lord'] ?? 'Venus'}',
                ),
                _SnapRow('Ayurveda Dosha', dosha),
                if (luckyNums.isNotEmpty) _SnapRow('Lucky Numbers', luckyNums),
                _SnapRow(
                  'Data Source',
                  viewModel.isLiveConnected ? 'Live ApiClay' : 'Demo Preview',
                  highlight: viewModel.isLiveConnected,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SnapRow extends StatelessWidget {
  const _SnapRow(this.label, this.value, {this.highlight = false});

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: highlight ? AstroVedaTheme.emeraldAura : scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
