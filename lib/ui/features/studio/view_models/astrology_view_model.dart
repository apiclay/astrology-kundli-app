import 'package:flutter/material.dart';

import '../../../../config/apiclay_config.dart';
import '../../../../data/repositories/astrology_repository.dart';
import '../../../../data/services/astrology_api_service.dart';
import '../../../../domain/models/astrology_route.dart';
import '../../../../domain/models/birth_profile.dart';

/// Top-level consumer navigation tabs for AstroVeda.
enum AstroVedaTab {
  today(label: 'Today', icon: Icons.wb_twilight_rounded),
  kundli(label: 'Kundli', icon: Icons.diamond_rounded),
  match(label: 'Match', icon: Icons.favorite_rounded),
  aiGuru(label: 'AI Guru', icon: Icons.auto_awesome_rounded),
  explore(label: 'Explore', icon: Icons.explore_rounded);

  const AstroVedaTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// One message turn in the conversational AI Astrologer view.
class AiChatMessage {
  const AiChatMessage({
    required this.isUser,
    required this.text,
    this.detailedMarkdown,
    this.enginesUsed = const [],
    required this.sentAt,
  });

  final bool isUser;
  final String text;
  final String? detailedMarkdown;
  final List<String> enginesUsed;
  final DateTime sentAt;
}

/// MVVM ViewModel coordinating the consumer dashboard, live auto-loading,
/// AI Guru chat thread, and all 40 ApiClay Astrology endpoints.
class AstrologyViewModel extends ChangeNotifier {
  AstrologyViewModel({required this.repository});

  final AstrologyRepository repository;

  bool _isInitializing = true;
  bool get isInitializing => _isInitializing;

  BirthProfile _primaryProfile = BirthProfile.samplePrimary;
  BirthProfile get primaryProfile => _primaryProfile;

  BirthProfile _partnerProfile = BirthProfile.samplePartner;
  BirthProfile get partnerProfile => _partnerProfile;

  ApiClayConfig _config = ApiClayConfig.fromEnvironment();
  ApiClayConfig get config => _config;
  bool get isLiveConnected => repository.isLiveConnected;

  AstroVedaTab _activeTab = AstroVedaTab.today;
  AstroVedaTab get activeTab => _activeTab;

  AstrologySuite? _selectedExploreSuite;
  AstrologySuite? get selectedExploreSuite => _selectedExploreSuite;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  /// Optional Developer Mode tucked inside Settings to inspect raw API routes & JSON.
  bool _developerMode = false;
  bool get developerMode => _developerMode;

  final Map<String, AstrologyCallResult> _results = {};
  final Set<String> _loadingRoutes = {};
  final Map<String, String> _routeErrors = {};
  final List<AiChatMessage> _chatHistory = [];

  bool isLoadingRoute(String path) => _loadingRoutes.contains(path);
  AstrologyCallResult? resultFor(String path) => _results[path];
  String? errorFor(String path) => _routeErrors[path];
  List<AiChatMessage> get chatHistory => List.unmodifiable(_chatHistory);

  List<AstrologyRouteSpec> get visibleExploreRoutes {
    final q = _searchQuery.trim().toLowerCase();
    final base = _selectedExploreSuite == null
        ? AstrologyRouteCatalog.all
        : AstrologyRouteCatalog.bySuite(_selectedExploreSuite!);
    if (q.isEmpty) return base;
    return AstrologyRouteCatalog.all
        .where(
          (r) =>
              r.title.toLowerCase().contains(q) ||
              r.description.toLowerCase().contains(q) ||
              r.suite.title.toLowerCase().contains(q),
        )
        .toList(growable: false);
  }

  Future<void> initialize() async {
    _isInitializing = true;
    notifyListeners();
    try {
      final loaded = await repository.initialize();
      _primaryProfile = loaded.primary;
      _partnerProfile = loaded.partner;
      _config = loaded.config;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
    // Auto-populate Today's Cosmos & Birth Chart immediately in background!
    prefetchTodayCosmos();
  }

  void prefetchTodayCosmos() {
    ensureRouteLoaded('/charts');
    ensureRouteLoaded('/astrological-attributes');
  }

  Future<void> ensureRouteLoaded(
    String path, {
    Map<String, dynamic> extra = const {},
  }) async {
    if (_results.containsKey(path) || _loadingRoutes.contains(path)) return;
    await runRoute(AstrologyRouteCatalog.byPath(path), extra: extra);
  }

  void selectTab(AstroVedaTab tab) {
    _activeTab = tab;
    notifyListeners();
    if (tab == AstroVedaTab.today) {
      prefetchTodayCosmos();
    } else if (tab == AstroVedaTab.kundli) {
      ensureRouteLoaded('/charts');
    } else if (tab == AstroVedaTab.match) {
      ensureRouteLoaded('/compatibility');
    } else if (tab == AstroVedaTab.aiGuru) {
      ensureRouteLoaded('/initial/chat');
    }
  }

  void selectExploreSuite(AstrologySuite? suite) {
    _selectedExploreSuite = suite;
    _searchQuery = '';
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setDeveloperMode(bool enabled) {
    _developerMode = enabled;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final nextLang = _primaryProfile.language == 'en' ? 'hi' : 'en';
    await updatePrimaryProfile(_primaryProfile.copyWith(language: nextLang));
  }

  Future<void> updatePrimaryProfile(BirthProfile profile) async {
    _primaryProfile = profile;
    _results.clear();
    _routeErrors.clear();
    notifyListeners();
    await repository.savePrimaryProfile(profile);
    prefetchTodayCosmos();
    if (_activeTab == AstroVedaTab.match) ensureRouteLoaded('/compatibility');
    if (_activeTab == AstroVedaTab.aiGuru) ensureRouteLoaded('/initial/chat');
  }

  Future<void> updatePartnerProfile(BirthProfile profile) async {
    _partnerProfile = profile;
    _results.remove('/compatibility');
    _results.remove('/compatibility/upcoming');
    _routeErrors.remove('/compatibility');
    notifyListeners();
    await repository.savePartnerProfile(profile);
    if (_activeTab == AstroVedaTab.match) {
      ensureRouteLoaded('/compatibility');
    }
  }

  Future<void> updateApiClayConfig(ApiClayConfig config) async {
    _config = config;
    _results.clear();
    _routeErrors.clear();
    notifyListeners();
    await repository.saveApiClayConfig(config);
    prefetchTodayCosmos();
  }

  Future<void> runRoute(
    AstrologyRouteSpec route, {
    Map<String, dynamic> extra = const {},
    bool forceRefresh = false,
  }) async {
    _loadingRoutes.add(route.path);
    _routeErrors.remove(route.path);
    notifyListeners();
    try {
      final result = await repository.runRoute(
        route: route,
        primary: _primaryProfile,
        partner: _partnerProfile,
        extra: extra,
        forceRefresh: forceRefresh,
      );
      _results[route.path] = result;
    } catch (e) {
      _routeErrors[route.path] = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loadingRoutes.remove(route.path);
      notifyListeners();
    }
  }

  /// Sends a natural-language question to `/bounty_query` and appends a rich
  /// consumer chat bubble (zero raw `Free Text / Paid Text / Question Index` labels).
  Future<void> askAiGuru(String question) async {
    final trimmed = question.trim();
    if (trimmed.isEmpty || _loadingRoutes.contains('/bounty_query')) return;

    _chatHistory.add(
      AiChatMessage(isUser: true, text: trimmed, sentAt: DateTime.now()),
    );
    _loadingRoutes.add('/bounty_query');
    _routeErrors.remove('/bounty_query');
    notifyListeners();

    try {
      final route = AstrologyRouteCatalog.byPath('/bounty_query');
      final result = await repository.runRoute(
        route: route,
        primary: _primaryProfile,
        partner: _partnerProfile,
        extra: {'question_text': trimmed, 'question': trimmed},
        forceRefresh: true,
      );
      _results['/bounty_query'] = result;

      final parsed = _extractAiReply(result.data);
      _chatHistory.add(
        AiChatMessage(
          isUser: false,
          text: parsed.summary,
          detailedMarkdown: parsed.details,
          enginesUsed: parsed.engines,
          sentAt: DateTime.now(),
        ),
      );
    } catch (e) {
      _routeErrors['/bounty_query'] =
          e.toString().replaceFirst('Exception: ', '');
    } finally {
      _loadingRoutes.remove('/bounty_query');
      notifyListeners();
    }
  }

  ({String summary, String? details, List<String> engines}) _extractAiReply(
    dynamic data,
  ) {
    if (data is Map) {
      final replies = data['replies'];
      if (replies is List && replies.isNotEmpty && replies.first is Map) {
        final first = replies.first as Map;
        final freeText = (first['free_text'] ?? '').toString().trim();
        final paidText = (first['paid_text'] ?? '').toString().trim();
        final enginesRaw = first['engines_used'];
        final engines = enginesRaw is List
            ? enginesRaw.map((e) => e.toString()).toList()
            : <String>[];
        return (
          summary: freeText.isNotEmpty
              ? freeText
              : (paidText.isNotEmpty
                  ? paidText
                  : 'Your Vedic chart reading is ready below.'),
          details: paidText.isNotEmpty && paidText != freeText ? paidText : null,
          engines: engines,
        );
      }
      if (data['response'] is Map) {
        final resp = data['response'] as Map;
        final parts = resp.entries
            .map((e) => '**${e.key}:** ${e.value}')
            .join('\n\n');
        return (summary: parts, details: null, engines: const []);
      }
    }
    return (
      summary: 'Your Vedic astrology insight has been generated.',
      details: null,
      engines: const [],
    );
  }
}
