import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../config/apiclay_config.dart';
import '../../domain/models/astrology_route.dart';
import '../../domain/models/birth_profile.dart';
import '../services/astrology_api_service.dart';

/// Single source of truth coordinating persistent profiles, ApiClay config,
/// exact schema-compliant payload assembly for all 40 routes, and session caching.
class AstrologyRepository {
  AstrologyRepository({required this.apiService});

  static const String _primaryKey = 'astroveda_primary_profile_v2';
  static const String _partnerKey = 'astroveda_partner_profile_v2';
  static const String _configKey = 'astroveda_apiclay_config_v2';

  final AstrologyApiService apiService;
  final Map<String, AstrologyCallResult> _sessionCache = {};

  bool get isLiveConnected => apiService.isLiveConnected;

  Future<({BirthProfile primary, BirthProfile partner, ApiClayConfig config})>
      initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final primaryRaw = prefs.getString(_primaryKey);
    final partnerRaw = prefs.getString(_partnerKey);
    final configRaw = prefs.getString(_configKey);

    final primary = primaryRaw != null
        ? BirthProfile.fromJson(jsonDecode(primaryRaw) as Map<String, dynamic>)
        : BirthProfile.samplePrimary;
    final partner = partnerRaw != null
        ? BirthProfile.fromJson(jsonDecode(partnerRaw) as Map<String, dynamic>)
        : BirthProfile.samplePartner;

    var config = ApiClayConfig.fromEnvironment();
    if (!config.hasAnyAppId && configRaw != null) {
      config = ApiClayConfig.fromJson(
        jsonDecode(configRaw) as Map<String, dynamic>,
      );
    }
    apiService.configure(config);
    return (primary: primary, partner: partner, config: config);
  }

  Future<void> savePrimaryProfile(BirthProfile profile) async {
    _sessionCache.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_primaryKey, jsonEncode(profile.toJson()));
  }

  Future<void> savePartnerProfile(BirthProfile profile) async {
    _sessionCache.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_partnerKey, jsonEncode(profile.toJson()));
  }

  Future<void> saveApiClayConfig(ApiClayConfig config) async {
    _sessionCache.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_configKey, jsonEncode(config.toJson()));
    apiService.configure(config);
  }

  Map<String, dynamic> buildPayload({
    required AstrologyRouteSpec route,
    required BirthProfile primary,
    required BirthProfile partner,
    Map<String, dynamic> extra = const {},
  }) {
    // `/initial/chat` strictly declares only dob, tob, lat, lon, language.
    if (route.path == '/initial/chat') {
      return {
        'dob': primary.dob,
        'tob': primary.tob,
        'lat': primary.lat,
        'lon': primary.lon,
        'language': primary.language,
      };
    }

    switch (route.inputKind) {
      case RouteInputKind.languageOnly:
        return {
          'language': primary.language,
          'lang': primary.language,
        };
      case RouteInputKind.partnerComparison:
        return {
          'profile1': primary.toApiPayload(),
          'profile2': partner.toApiPayload(),
          'language': primary.language,
          ...extra,
        };
      case RouteInputKind.rectification:
        return {
          'date': primary.dob,
          'lat': primary.lat,
          'lon': primary.lon,
          'targets': extra['targets'] ??
              {
                'ascendant': 'Virgo',
                'major_event': 'Career breakthrough in 2022',
              },
          'year_start': 2018,
          'year_end': 2026,
        };
      case RouteInputKind.standardBirth:
      case RouteInputKind.question:
      case RouteInputKind.luckyNumber:
      case RouteInputKind.compareNames:
      case RouteInputKind.kitabEvent:
      case RouteInputKind.relocationTarget:
      case RouteInputKind.vastuGoal:
      case RouteInputKind.vastuAssessment:
      case RouteInputKind.transitEvents:
      case RouteInputKind.reportMetaType:
      case RouteInputKind.ayurvedaAnswers:
        return {
          ...primary.toApiPayload(),
          ...extra,
        };
    }
  }

  Future<AstrologyCallResult> runRoute({
    required AstrologyRouteSpec route,
    required BirthProfile primary,
    required BirthProfile partner,
    Map<String, dynamic> extra = const {},
    bool forceRefresh = false,
  }) async {
    final payload = buildPayload(
      route: route,
      primary: primary,
      partner: partner,
      extra: extra,
    );
    final cacheKey = '${route.path}:${jsonEncode(payload)}';
    if (!forceRefresh && _sessionCache.containsKey(cacheKey)) {
      return _sessionCache[cacheKey]!;
    }
    final result = await apiService.invokeRoute(route, payload);
    _sessionCache[cacheKey] = result;
    return result;
  }
}
