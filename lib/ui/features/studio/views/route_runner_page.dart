import 'package:flutter/material.dart';

import '../../../../domain/models/astrology_route.dart';
import '../../../core/widgets/astro_response_view.dart';
import '../../../core/widgets/birth_profile_sheet.dart';
import '../view_models/astrology_view_model.dart';

/// Interactive runner screen for any of the 40 ApiClay Astrology endpoints.
class RouteRunnerPage extends StatefulWidget {
  const RouteRunnerPage({
    super.key,
    required this.route,
    required this.viewModel,
  });

  final AstrologyRouteSpec route;
  final AstrologyViewModel viewModel;

  @override
  State<RouteRunnerPage> createState() => _RouteRunnerPageState();
}

class _RouteRunnerPageState extends State<RouteRunnerPage> {
  final _textCtrl = TextEditingController();
  final _targetLatCtrl = TextEditingController(text: '37.7749');
  final _targetLonCtrl = TextEditingController(text: '-122.4194');
  String _selectedOption = 'rajyog';

  @override
  void initState() {
    super.initState();
    switch (widget.route.inputKind) {
      case RouteInputKind.question:
        _textCtrl.text = 'What career breakthrough awaits me in the next 12 months?';
      case RouteInputKind.luckyNumber:
        _textCtrl.text = '981108';
      case RouteInputKind.compareNames:
        _textCtrl.text = 'Aaravv Sharma';
      case RouteInputKind.kitabEvent:
        _textCtrl.text = 'career_growth';
      case RouteInputKind.vastuGoal:
        _textCtrl.text = 'wealth';
      case RouteInputKind.transitEvents:
        _textCtrl.text = 'jupiter_transit,saturn_aspect';
      case RouteInputKind.reportMetaType:
        _selectedOption = 'rajyog';
      default:
        break;
    }
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _targetLatCtrl.dispose();
    _targetLonCtrl.dispose();
    super.dispose();
  }

  Map<String, dynamic> _collectExtraPayload() {
    switch (widget.route.inputKind) {
      case RouteInputKind.question:
        return {
          'question_text': _textCtrl.text.trim(),
          'question': _textCtrl.text.trim(),
        };
      case RouteInputKind.luckyNumber:
        return {'number': _textCtrl.text.trim(), 'system': 'chaldean'};
      case RouteInputKind.compareNames:
        return {
          'primary_name': widget.viewModel.primaryProfile.name,
          'alternate_name': _textCtrl.text.trim(),
          'system': 'chaldean',
        };
      case RouteInputKind.kitabEvent:
        return {
          'event_key': _textCtrl.text.trim(),
          'period_days': 90,
        };
      case RouteInputKind.relocationTarget:
        return {
          'target_lat': double.tryParse(_targetLatCtrl.text.trim()) ?? 37.7749,
          'target_lon': double.tryParse(_targetLonCtrl.text.trim()) ?? -122.4194,
        };
      case RouteInputKind.vastuGoal:
        return {'goal_key': _textCtrl.text.trim()};
      case RouteInputKind.vastuAssessment:
        return {
          'answers': {'main_entrance': 'north_east', 'kitchen': 'south_east'},
        };
      case RouteInputKind.transitEvents:
        return {
          'events': _textCtrl.text.trim(),
          'period_days': 60,
        };
      case RouteInputKind.reportMetaType:
        return {'meta_type': _selectedOption};
      case RouteInputKind.ayurvedaAnswers:
        return {
          'answers': {'sleep': 'moderate', 'digestion': 'strong', 'frame': 'medium'},
        };
      case RouteInputKind.rectification:
        return {
          'targets': {'ascendant': 'Virgo', 'career_milestone': '2022'},
        };
      default:
        return const {};
    }
  }

  void _editPartner() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BirthProfileSheet(
        title: 'Partner Birth Profile',
        initial: widget.viewModel.partnerProfile,
        onSave: widget.viewModel.updatePartnerProfile,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          route.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              label: Text(
                route.path,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final isLoading = widget.viewModel.isLoadingRoute(route.path);
          final result = widget.viewModel.resultFor(route.path);
          final error = widget.viewModel.errorFor(route.path);
          final p = widget.viewModel.primaryProfile;
          final partner = widget.viewModel.partnerProfile;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            route.description,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(height: 1.45),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: const Icon(Icons.person_rounded, size: 16),
                                label: Text('${p.name} · ${p.dob} · ${p.tob}'),
                              ),
                              Chip(
                                avatar: const Icon(Icons.translate_rounded, size: 16),
                                label: Text(p.language == 'hi' ? 'हिन्दी (hi)' : 'English (en)'),
                              ),
                              if (route.inputKind ==
                                  RouteInputKind.partnerComparison)
                                ActionChip(
                                  avatar: const Icon(Icons.favorite_rounded, size: 16),
                                  label: Text('Partner: ${partner.name} (Edit)'),
                                  onPressed: _editPartner,
                                ),
                            ],
                          ),
                          ..._buildExtraInputs(route),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => widget.viewModel.runRoute(
                                      route,
                                      extra: _collectExtraPayload(),
                                      forceRefresh: result != null,
                                    ),
                            icon: isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.auto_awesome_rounded),
                            label: Text(
                              isLoading
                                  ? 'Calculating Vedic Reading...'
                                  : (result == null
                                      ? 'Generate Vedic Reading'
                                      : 'Refresh Reading'),
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (error != null)
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (result != null) AstroResponseView(result: result),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildExtraInputs(AstrologyRouteSpec route) {
    switch (route.inputKind) {
      case RouteInputKind.question:
        return [
          const SizedBox(height: 14),
          TextField(
            controller: _textCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Ask Your Astrology Question',
            ),
          ),
        ];
      case RouteInputKind.luckyNumber:
        return [
          const SizedBox(height: 14),
          TextField(
            controller: _textCtrl,
            decoration: const InputDecoration(
              labelText: 'Number to Evaluate (phone, house, or plate)',
            ),
          ),
        ];
      case RouteInputKind.compareNames:
        return [
          const SizedBox(height: 14),
          TextField(
            controller: _textCtrl,
            decoration: const InputDecoration(
              labelText: 'Alternate Name / Brand Spelling',
            ),
          ),
        ];
      case RouteInputKind.kitabEvent:
        return [
          const SizedBox(height: 14),
          TextField(
            controller: _textCtrl,
            decoration: const InputDecoration(labelText: 'Kitab Event Key'),
          ),
        ];
      case RouteInputKind.vastuGoal:
        return [
          const SizedBox(height: 14),
          TextField(
            controller: _textCtrl,
            decoration: const InputDecoration(
              labelText: 'Vastu Goal (wealth, career, health, peace)',
            ),
          ),
        ];
      case RouteInputKind.transitEvents:
        return [
          const SizedBox(height: 14),
          TextField(
            controller: _textCtrl,
            decoration: const InputDecoration(
              labelText: 'Events to Scan (comma-separated)',
            ),
          ),
        ];
      case RouteInputKind.relocationTarget:
        return [
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _targetLatCtrl,
                  decoration: const InputDecoration(labelText: 'Target City Lat'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _targetLonCtrl,
                  decoration: const InputDecoration(labelText: 'Target City Lon'),
                ),
              ),
            ],
          ),
        ];
      case RouteInputKind.reportMetaType:
        return [
          const SizedBox(height: 14),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'rajyog', label: Text('Rajyog')),
              ButtonSegment(value: 'sadesati', label: Text('Sade Sati')),
              ButtonSegment(value: 'remedies', label: Text('Remedies')),
            ],
            selected: {_selectedOption},
            onSelectionChanged: (s) =>
                setState(() => _selectedOption = s.first),
          ),
        ];
      default:
        return const [];
    }
  }
}
