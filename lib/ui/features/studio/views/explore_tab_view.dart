import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/astrology_view_model.dart';

/// Clean consumer catalog of all 40 live Vedic Astrology features.
/// Hides technical API path slugs unless Developer Mode is enabled in Settings.
class ExploreTabView extends StatelessWidget {
  const ExploreTabView({
    super.key,
    required this.viewModel,
    required this.onLaunchRoute,
  });

  final AstrologyViewModel viewModel;
  final ValueChanged<AstrologyRouteSpec> onLaunchRoute;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = viewModel.selectedExploreSuite;
    final routes = viewModel.visibleExploreRoutes;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Explore Vedic Studios',
                      style: AstroVedaTheme.serifDisplay(context, size: 24),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '40 authentic Jyotish, Numerology, Lal Kitab, Vastu, Ayurveda & Yoga tools powered live.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: viewModel.setSearchQuery,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText:
                            'Search Kundli, Lucky Number, Lal Kitab, Vastu, Gemstone, Yoga...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('All 40 Tools'),
                              selected: selected == null,
                              onSelected: (_) =>
                                  viewModel.selectExploreSuite(null),
                            ),
                          ),
                          for (final suite in AstrologySuite.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                avatar: Icon(
                                  suite.icon,
                                  size: 16,
                                  color: suite.accentColor,
                                ),
                                label: Text(suite.title),
                                selected: selected == suite,
                                onSelected: (_) =>
                                    viewModel.selectExploreSuite(suite),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.crossAxisExtent >= 860
                      ? 3
                      : (constraints.crossAxisExtent >= 560 ? 2 : 1);
                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: 158,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, idx) {
                        final r = routes[idx];
                        final accent = r.suite.accentColor;
                        return InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => onLaunchRoute(r),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isDark
                                    ? [
                                        accent.withValues(alpha: 0.11),
                                        AstroVedaTheme.obsidianCard,
                                      ]
                                    : [
                                        accent.withValues(alpha: 0.08),
                                        Colors.white,
                                      ],
                              ),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            r.suite.icon,
                                            size: 13,
                                            color: accent,
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            viewModel.developerMode
                                                ? r.path
                                                : r.suite.title,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: accent,
                                              fontFamily: viewModel.developerMode
                                                  ? 'monospace'
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.arrow_outward_rounded,
                                      size: 16,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 11),
                                Text(
                                  r.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AstroVedaTheme.serifDisplay(
                                    context,
                                    size: 16.5,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Expanded(
                                  child: Text(
                                    r.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                          height: 1.4,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: routes.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
