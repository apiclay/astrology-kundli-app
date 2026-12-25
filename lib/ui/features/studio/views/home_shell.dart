import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/birth_profile_sheet.dart';
import '../../../core/widgets/cosmic_hero_banner.dart';
import '../../../core/widgets/setup_dialog.dart';
import '../view_models/astrology_view_model.dart';
import 'route_runner_page.dart';

/// Adaptive root shell showcasing all 7 Vedic suites (40 ApiClay Astrology routes).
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

  void _openApiClaySetup(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ApiClaySetupDialog(
        initialConfig: viewModel.config,
        onSave: viewModel.updateApiClayConfig,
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
            final isWide = constraints.maxWidth >= 860;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Scaffold(
              appBar: AppBar(
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: isDark
                          ? AstroVedaTheme.celestialGold
                          : Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'AstroVeda',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: viewModel.toggleLanguage,
                    child: Text(
                      viewModel.primaryProfile.language == 'hi' ? 'हिन्दी' : 'EN',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Toggle Cosmic Dark / Ivory Light theme',
                    icon: Icon(
                      viewModel.themeMode == ThemeMode.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                    ),
                    onPressed: viewModel.toggleThemeMode,
                  ),
                  IconButton(
                    tooltip: 'ApiClay App ID Settings',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => _openApiClaySetup(context),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: Row(
                children: [
                  if (isWide)
                    NavigationRail(
                      extended: constraints.maxWidth >= 1140,
                      selectedIndex: AstrologySuite.values
                          .indexOf(viewModel.selectedSuite),
                      onDestinationSelected: (idx) =>
                          viewModel.selectSuite(AstrologySuite.values[idx]),
                      destinations: [
                        for (final suite in AstrologySuite.values)
                          NavigationRailDestination(
                            icon: Icon(suite.icon),
                            label: Text(suite.title),
                          ),
                      ],
                    ),
                  if (isWide) const VerticalDivider(width: 1),
                  Expanded(
                    child: _SuiteWorkspaceBody(
                      viewModel: viewModel,
                      showSuiteChips: !isWide,
                      onEditProfile: () => _openProfileEditor(context),
                      onOpenSetup: () => _openApiClaySetup(context),
                      onLaunchRoute: (r) => _openRoute(context, r),
                    ),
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

class _SuiteWorkspaceBody extends StatelessWidget {
  const _SuiteWorkspaceBody({
    required this.viewModel,
    required this.showSuiteChips,
    required this.onEditProfile,
    required this.onOpenSetup,
    required this.onLaunchRoute,
  });

  final AstrologyViewModel viewModel;
  final bool showSuiteChips;
  final VoidCallback onEditProfile;
  final VoidCallback onOpenSetup;
  final ValueChanged<AstrologyRouteSpec> onLaunchRoute;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final routes = viewModel.visibleRoutes;
    final suite = viewModel.selectedSuite;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CosmicHeroBanner(
                      profile: viewModel.primaryProfile,
                      isLiveConnected: viewModel.isLiveConnected,
                      onEditProfile: onEditProfile,
                      onOpenSetup: onOpenSetup,
                      onLaunchRoute: onLaunchRoute,
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: viewModel.setSearchQuery,
                      decoration: InputDecoration(
                        hintText:
                            'Search all ${AstrologyRouteCatalog.all.length} Vedic charts, numerology, Vastu, Lal Kitab & yoga routes...',
                        prefixIcon: const Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (showSuiteChips) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final s in AstrologySuite.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  avatar: Icon(s.icon, size: 16),
                                  label: Text(s.title),
                                  selected: viewModel.searchQuery.isEmpty &&
                                      viewModel.selectedSuite == s,
                                  onSelected: (_) => viewModel.selectSuite(s),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Row(
                      children: [
                        Icon(suite.icon, color: suite.accentColor),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                viewModel.searchQuery.isEmpty
                                    ? suite.title
                                    : 'Search Results (${routes.length})',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                viewModel.searchQuery.isEmpty
                                    ? suite.subtitle
                                    : 'Matching routes across all 40 ApiClay Astrology endpoints',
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
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 360,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 184,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final route = routes[index];
                    return _RouteFeatureCard(
                      route: route,
                      hasCachedResult: viewModel.resultFor(route.path) != null,
                      onTap: () => onLaunchRoute(route),
                    );
                  },
                  childCount: routes.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteFeatureCard extends StatelessWidget {
  const _RouteFeatureCard({
    required this.route,
    required this.hasCachedResult,
    required this.onTap,
  });

  final AstrologyRouteSpec route;
  final bool hasCachedResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: route.suite.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: route.suite.accentColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        route.path,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: route.suite.accentColor,
                        ),
                      ),
                    ),
                  ),
                  if (hasCachedResult) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: Color(0xFF4ADE80),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 11),
              Text(
                route.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  route.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                ),
              ),
              Row(
                children: [
                  Text(
                    'Explore Reading',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: scheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
