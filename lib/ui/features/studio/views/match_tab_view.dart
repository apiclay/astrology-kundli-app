import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/astro_response_view.dart';
import '../view_models/astrology_view_model.dart';

/// Auto-loaded Kundli Matchmaking & Relationship Compatibility tab (`/compatibility`).
class MatchTabView extends StatelessWidget {
  const MatchTabView({
    super.key,
    required this.viewModel,
    required this.onEditPartner,
    required this.onLaunchRoute,
  });

  final AstrologyViewModel viewModel;
  final VoidCallback onEditPartner;
  final ValueChanged<AstrologyRouteSpec> onLaunchRoute;

  @override
  Widget build(BuildContext context) {
    final route = AstrologyRouteCatalog.byPath('/compatibility');
    final result = viewModel.resultFor('/compatibility');
    final loading = viewModel.isLoadingRoute('/compatibility');
    final error = viewModel.errorFor('/compatibility');
    final p1 = viewModel.primaryProfile;
    final p2 = viewModel.partnerProfile;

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
                      'Kundli Match & Compatibility',
                      style: AstroVedaTheme.serifDisplay(context, size: 24),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p1.name} (${p1.dob})  ♥  ${p2.name} (${p2.dob})',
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
                      onPressed: onEditPartner,
                      icon: const Icon(Icons.favorite_border_rounded, size: 16),
                      label: const Text('Change Partner'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => onLaunchRoute(
                        AstrologyRouteCatalog.byPath('/compatibility/upcoming'),
                      ),
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: const Text('Daily Forecast'),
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
                        Text('Evaluating Ashtakoot, Houses & Numerology Harmony...'),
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
                primaryName: p1.name,
                partnerName: p2.name,
                developerMode: viewModel.developerMode,
              )
            else
              Center(
                child: FilledButton.icon(
                  onPressed: () => viewModel.runRoute(route),
                  icon: const Icon(Icons.favorite_rounded),
                  label: const Text('Calculate Match Score'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
