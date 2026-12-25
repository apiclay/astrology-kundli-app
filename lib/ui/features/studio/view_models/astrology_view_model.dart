import 'package:flutter/material.dart';

import '../../../../config/apiclay_config.dart';
import '../../../../data/repositories/astrology_repository.dart';
import '../../../../data/services/astrology_api_service.dart';
import '../../../../domain/models/astrology_route.dart';
import '../../../../domain/models/birth_profile.dart';

/// MVVM ViewModel coordinating all 7 Vedic suites and 40 ApiClay Astrology routes.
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

  AstrologySuite _selectedSuite = AstrologySuite.chartsAndAi;
  AstrologySuite get selectedSuite => _selectedSuite;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  // Defaults to Celestial Midnight & Antique Gold dark mode!
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  final Map<String, AstrologyCallResult> _results = {};
  final Set<String> _loadingRoutes = {};
  final Map<String, String> _routeErrors = {};

  bool isLoadingRoute(String path) => _loadingRoutes.contains(path);
  AstrologyCallResult? resultFor(String path) => _results[path];
  String? errorFor(String path) => _routeErrors[path];

  List<AstrologyRouteSpec> get visibleRoutes {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isNotEmpty) {
      return AstrologyRouteCatalog.all
          .where((r) =>
              r.title.toLowerCase().contains(q) ||
              r.description.toLowerCase().contains(q) ||
              r.path.toLowerCase().contains(q))
          .toList(growable: false);
    }
    return AstrologyRouteCatalog.bySuite(_selectedSuite);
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
  }

  void selectSuite(AstrologySuite suite) {
    _selectedSuite = suite;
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
  }

  Future<void> updatePartnerProfile(BirthProfile profile) async {
    _partnerProfile = profile;
    _results.clear();
    _routeErrors.clear();
    notifyListeners();
    await repository.savePartnerProfile(profile);
  }

  Future<void> updateApiClayConfig(ApiClayConfig config) async {
    _config = config;
    _results.clear();
    _routeErrors.clear();
    notifyListeners();
    await repository.saveApiClayConfig(config);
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
}
