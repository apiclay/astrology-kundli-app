import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/astro_response_view.dart';
import '../view_models/astrology_view_model.dart';

/// Auto-loaded Birth Chart & Kundli flagship tab (`/charts`).
class KundliTabView extends StatelessWidget {
  const KundliTabView({
    super.key,
    required this.viewModel,
    required this.onEditProfile,
    required this.onLaunchRoute,
  });

  final AstrologyViewModel viewModel;
  final VoidCallback onEditProfile;
  final ValueChanged<AstrologyRouteSpec> onLaunchRoute;

  @override
  Widget build(BuildContext context) {
    final route = AstrologyRouteCatalog.byPath('/charts');
    final result = viewModel.resultFor('/charts');
    final loading = viewModel.isLoadingRoute('/charts');
    final error = viewModel.errorFor('/charts');
    final p = viewModel.primaryProfile;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vedic Birth Chart & Kundli',
                      style: AstroVedaTheme.serifDisplay(context, size: 24),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p.name} · ${p.dob} at ${p.tob} · ${p.cityName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: onEditProfile,
                      icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                      label: const Text('Edit Birth Details'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: loading
                          ? null
                          : () => viewModel.runRoute(route, forceRefresh: true),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Recalculate'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (loading && result == null)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Casting your Sidereal Lagna Kundli...'),
                      ],
                    ),
                  ),
                ),
              )
            else if (error != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(error),
                ),
              )
            else if (result != null)
              AstroResponseView(
                result: result,
                primaryName: p.name,
                developerMode: viewModel.developerMode,
              ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.grid_on_rounded, size: 16),
                  label: const Text('Extended Ashtakavarga Matrix'),
                  onPressed: () => onLaunchRoute(
                    AstrologyRouteCatalog.byPath('/charts/ashtakavarga-extended'),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 16),
                  label: const Text('Birth Time Rectification'),
                  onPressed: () => onLaunchRoute(
                    AstrologyRouteCatalog.byPath('/rectify'),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.auto_graph_rounded, size: 16),
                  label: const Text('Rajyog & Sade Sati Report'),
                  onPressed: () => onLaunchRoute(
                    AstrologyRouteCatalog.byPath('/my/report'),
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
