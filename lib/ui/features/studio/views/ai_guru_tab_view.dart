import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/astro_markdown_view.dart';
import '../../../core/widgets/specialized_views.dart';
import '../view_models/astrology_view_model.dart';

/// Conversational AI Astrologer tab combining live `/bounty_query` chat bubbles
/// (with rendered Markdown) and `/initial/chat` Soul Blueprint.
class AiGuruTabView extends StatefulWidget {
  const AiGuruTabView({super.key, required this.viewModel});

  final AstrologyViewModel viewModel;

  @override
  State<AiGuruTabView> createState() => _AiGuruTabViewState();
}

class _AiGuruTabViewState extends State<AiGuruTabView> {
  final _ctrl = TextEditingController();
  bool _showBlueprint = false;

  static const List<String> _prompts = [
    'What career breakthrough awaits me in the next 12 months?',
    'When is my most auspicious period for love & marriage?',
    'What are my strongest Raj Yogas and recommended gemstone?',
    'What should I focus on during my current Jupiter-Venus Dasha?',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    _ctrl.clear();
    setState(() => _showBlueprint = false);
    widget.viewModel.askAiGuru(text);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asking = vm.isLoadingRoute('/bounty_query');
    final chatError = vm.errorFor('/bounty_query');
    final initialRes = vm.resultFor('/initial/chat');
    final initialLoading = vm.isLoadingRoute('/initial/chat');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Vedic Astrologer',
                        style: AstroVedaTheme.serifDisplay(context, size: 24),
                      ),
                      Text(
                        'Grounded live in ${vm.primaryProfile.name}\'s birth chart, Dasha, Yogas & Lal Kitab',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        icon: Icon(Icons.chat_bubble_outline_rounded, size: 16),
                        label: Text('Ask Question'),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: Icon(Icons.auto_stories_rounded, size: 16),
                        label: Text('Soul Blueprint'),
                      ),
                    ],
                    selected: {_showBlueprint},
                    onSelectionChanged: (s) {
                      setState(() => _showBlueprint = s.first);
                      if (s.first) vm.ensureRouteLoaded('/initial/chat');
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: _showBlueprint
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                      children: [
                        if (initialLoading && initialRes == null)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Center(
                                child: Column(
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(height: 12),
                                    Text('Generating your Vedic Soul Blueprint...'),
                                  ],
                                ),
                              ),
                            ),
                          )
                        else if (initialRes?.data is Map)
                          InitialReadingView(raw: initialRes!.data as Map),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      children: [
                        if (vm.chatHistory.isEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isDark
                                    ? const [
                                        Color(0xFF1A1642),
                                        Color(0xFF11142D),
                                      ]
                                    : [
                                        scheme.primaryContainer
                                            .withValues(alpha: 0.45),
                                        Colors.white,
                                      ],
                              ),
                              border: Border.all(
                                color: AstroVedaTheme.mysticViolet
                                    .withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      color: AstroVedaTheme.celestialGold,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Ask Anything About Your Destiny',
                                      style: AstroVedaTheme.serifDisplay(
                                        context,
                                        size: 19,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Every reply synthesizes your live Lagna Kundli, Jaimini Karakas, Lal Kitab, BNN, Raj Yogas, and Mantras.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                        height: 1.45,
                                      ),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final q in _prompts)
                                      ActionChip(
                                        avatar: const Icon(
                                          Icons.bolt_rounded,
                                          size: 15,
                                          color: AstroVedaTheme.celestialGold,
                                        ),
                                        label: Text(q),
                                        onPressed: asking ? null : () => _send(q),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          for (final msg in vm.chatHistory) ...[
                            _ChatBubble(message: msg),
                            const SizedBox(height: 14),
                          ],
                        ],
                        if (asking)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Consulting your Vedic chart, Dasha & Yogas...',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (chatError != null)
                          Card(
                            color: scheme.errorContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Text(chatError),
                            ),
                          ),
                      ],
                    ),
            ),
            if (!_showBlueprint)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText:
                              'Ask about career, marriage, wealth, gemstones, or Dasha...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: asking ? null : _send,
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: const Text(
                        'Ask',
                        style: TextStyle(fontWeight: FontWeight.w800),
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

class _ChatBubble extends StatefulWidget {
  const _ChatBubble({required this.message});

  final AiChatMessage message;

  @override
  State<_ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<_ChatBubble> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final msg = widget.message;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (msg.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? AstroVedaTheme.saffronGold
                : AstroVedaTheme.charcoalInk,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(
            msg.text,
            style: TextStyle(
              color: isDark ? const Color(0xFF1D1303) : Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14.5,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AstroVedaTheme.celestialGold.withValues(alpha: 0.18),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    size: 16,
                    color: AstroVedaTheme.celestialGold,
                  ),
                ),
                const SizedBox(width: 9),
                Text(
                  'AstroVeda AI Guru',
                  style: AstroVedaTheme.serifDisplay(context, size: 16.5),
                ),
                const Spacer(),
                if (msg.enginesUsed.isNotEmpty)
                  Text(
                    '${msg.enginesUsed.length} Vedic Engines',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AstroVedaTheme.emeraldAura,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF171C3B)
                    : const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark
                      ? AstroVedaTheme.celestialGold.withValues(alpha: 0.35)
                      : const Color(0xFFFDE68A),
                ),
              ),
              child: AstroMarkdownView(markdown: msg.text, compact: true),
            ),
            if (msg.detailedMarkdown != null) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                ),
                label: Text(
                  _expanded
                      ? 'Hide Detailed Yogas, Remedies & Mantras'
                      : 'Show Detailed Yogas, Remedies & Mantras',
                ),
              ),
              if (_expanded) ...[
                const SizedBox(height: 6),
                AstroMarkdownView(markdown: msg.detailedMarkdown!),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
