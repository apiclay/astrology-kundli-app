import 'package:apiclay/apiclay.dart';

import '../../config/apiclay_config.dart';
import '../../domain/models/astrology_route.dart';
import 'apiclay_pass_store.dart';

/// Typed result returned from an ApiClay Astrology endpoint call (or Demo Mode).
class AstrologyCallResult {
  const AstrologyCallResult({
    required this.route,
    required this.data,
    required this.isDemoPreview,
    required this.fetchedAt,
  });

  final AstrologyRouteSpec route;
  final dynamic data;
  final bool isDemoPreview;
  final DateTime fetchedAt;
}

/// Stateless service wrapping the official `apiclay` Dart SDK (`pub.dev/packages/apiclay`).
///
/// Calls `https://apiclay.com/api/astrology` directly from the client device
/// using only a public Client App ID (`app_...`) — zero backend server required.
class AstrologyApiService {
  AstrologyApiService({ApiClayPassStore? passStore})
      : _passStore = passStore ?? SharedPrefsApiClayPassStore();

  final ApiClayPassStore _passStore;
  bool _started = false;

  bool get isLiveConnected => _started;

  void configure(ApiClayConfig config) {
    if (!config.hasAnyAppId) {
      _started = false;
      return;
    }
    ApiClay.start(
      ios: config.iosAppId.isEmpty ? null : config.iosAppId,
      android: config.androidAppId.isEmpty ? null : config.androidAppId,
      web: config.webAppId.isEmpty ? null : config.webAppId,
      passStore: _passStore,
    );
    _started = true;
  }

  Future<AstrologyCallResult> invokeRoute(
    AstrologyRouteSpec route,
    Map<String, dynamic> payload,
  ) async {
    if (!_started) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      return AstrologyCallResult(
        route: route,
        data: _buildDemoPreview(route, payload),
        isDemoPreview: true,
        fetchedAt: DateTime.now(),
      );
    }

    try {
      final response = await ApiClay.call(route.vendorRoute, payload, 'POST');
      return AstrologyCallResult(
        route: route,
        data: response,
        isDemoPreview: false,
        fetchedAt: DateTime.now(),
      );
    } on ApiClayException catch (e) {
      final retryHint = e.retryAfter > 0
          ? ' Retry after ${e.retryAfter}s.'
          : '';
      throw Exception(
        'ApiClay (${e.code}, HTTP ${e.status}): ${e.message}$retryHint',
      );
    }
  }

  /// Realistic preview data matching live `@astrology` response schemas so anyone
  /// cloning AstroVeda from GitHub can explore all 40 screens immediately.
  Map<String, dynamic> _buildDemoPreview(
    AstrologyRouteSpec route,
    Map<String, dynamic> payload,
  ) {
    final name = (payload['name'] ?? 'Aarav Sharma').toString();
    final dob = (payload['dob'] ?? '15/08/1990').toString();
    final tob = (payload['tob'] ?? '10:30').toString();
    final lang = (payload['language'] ?? 'en').toString();

    if (route.path == '/charts' ||
        route.path == '/charts/ashtakavarga-extended') {
      return {
        'success': true,
        'profile_name': name,
        'ascendant_sign': 'Virgo',
        'ascendant_sign_number': 6,
        'birth_info': {
          'date_of_birth': dob,
          'time_of_birth': tob,
          'latitude': payload['lat'] ?? 28.6139,
          'longitude': payload['lon'] ?? 77.2090,
        },
        'planets': [
          {'name': 'Ascendant', 'house': 1, 'sign': 'Virgo', 'sign_number': 6, 'degree': '12°14′', 'retro': false},
          {'name': 'Sun', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '28°24′', 'retro': false},
          {'name': 'Moon', 'house': 9, 'sign': 'Taurus', 'sign_number': 2, 'degree': '18°56′', 'retro': false},
          {'name': 'Mars', 'house': 8, 'sign': 'Aries', 'sign_number': 1, 'degree': '22°08′', 'retro': false},
          {'name': 'Mercury', 'house': 12, 'sign': 'Leo', 'sign_number': 5, 'degree': '14°41′', 'retro': false},
          {'name': 'Jupiter', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '06°19′', 'retro': false},
          {'name': 'Venus', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '09°37′', 'retro': false},
          {'name': 'Saturn', 'house': 4, 'sign': 'Sagittarius', 'sign_number': 9, 'degree': '25°11′', 'retro': true},
          {'name': 'Rahu', 'house': 5, 'sign': 'Capricorn', 'sign_number': 10, 'degree': '12°52′', 'retro': true},
          {'name': 'Ketu', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '12°52′', 'retro': true},
        ],
        'current_dasha': {
          'current_dasha_string': 'Jupiter Mahadasha · Saturn Antardasha',
          'mahadasha_lord': 'Jupiter',
          'antardasha_lord': 'Saturn',
          'pratyantardasha_lord': 'Mercury',
          'birth_nakshatra': 'Rohini (Pada 3)',
        },
        'name_letter_info': {
          'moon_nakshatra': 'Rohini',
          'moon_pada': 3,
          'recommended_letter': 'Vi',
          'recommended_letter_devanagari': 'वी',
          'nakshatra_lord': 'Moon',
        },
        'moon_nakshatra_details': {
          'nakshatra_name': 'Rohini',
          'summary': lang == 'hi'
              ? 'रोहिणी नक्षत्र रचनात्मकता, स्थिरता और नेतृत्व क्षमता प्रदान करता है।'
              : 'Rohini Nakshatra confers creative magnetism, steady ambition, and strong resourcefulness.',
        },
      };
    }

    if (route.path.startsWith('/numerology')) {
      return {
        'success': true,
        'data': {
          'life_path': 6,
          'destiny_number': 6,
          'expression': 9,
          'psychic_number': 6,
          'soul_urge': 5,
          'personal_year': 6,
          'personal_month': 9,
          'personal_day': 7,
          'lo_shu': {
            'grid': {'1': 2, '5': 1, '8': 1, '9': 2},
            'present': [1, 5, 8, 9],
            'absent': [2, 3, 4, 6, 7],
            'arrows_present': ['determination_9_5_1'],
            'planes': {
              'will': {'label': 'Will Plane (9-5-1)', 'score': 'Complete', 'strength': 'strong'},
              'practical': {'label': 'Practical Plane (8-1-6)', 'score': '2/3', 'strength': 'partial'},
              'mental': {'label': 'Mental Plane (4-9-2)', 'score': '1/3', 'strength': 'weak'},
              'emotional': {'label': 'Emotional Plane (3-5-7)', 'score': '1/3', 'strength': 'weak'},
            },
          },
          'meta': {
            'name': name,
            'dob': dob,
            'system': payload['system'] ?? 'chaldean',
            'language': lang,
          },
        },
      };
    }

    if (route.path == '/initial/chat' || route.path == '/bounty_query') {
      final question = payload['question_text']?.toString();
      return {
        'success': true,
        'response': {
          if (question != null && question.isNotEmpty) 'your_question': question,
          'ascendant': lang == 'hi'
              ? 'कन्या लग्न (Virgo): विश्लेषणात्मक बुद्धि, व्यावहारिक निर्णय और सटीक योजना आपकी मुख्य शक्ति है।'
              : 'Virgo Ascendant (Kanya Lagna): Sharp analytical clarity, structured execution, and calm problem-solving guide your outer path.',
          'personal_characteristics': lang == 'hi'
              ? 'वृषभ चंद्रमा (रोहिणी नक्षत्र) आपको भावनात्मक धैर्य, कलात्मक रुचि और दीर्घकालिक समृद्धि की ओर ले जाता है।'
              : 'Your Moon in Taurus (Rohini Nakshatra) brings grounded emotional patience, artistic taste, and steady long-term prosperity.',
          'planet_aspects':
              'Exalted Jupiter & Venus in the 11th house of gains create a supportive Dhan & Labha Yoga — strong networks and mentorship accelerate career breakthroughs.',
          'remedy_tip':
              'Start key initiatives on Wednesdays or Thursdays; keep a clear northeast study/work corner to strengthen Mercury & Jupiter clarity.',
        },
      };
    }

    if (route.path.startsWith('/compatibility')) {
      final p1 = payload['profile1'] as Map<String, dynamic>?;
      final p2 = payload['profile2'] as Map<String, dynamic>?;
      return {
        'success': true,
        'pair': '${p1?['name'] ?? name} & ${p2?['name'] ?? 'Meera Iyer'}',
        'overall_harmony_score': '29.5 / 36 (82%) · Auspicious Match',
        'highlights': {
          'emotional_sync': 'High (Moon trine harmony — deep mutual comfort)',
          'communication': 'Strong (Mercury-Venus alignment supports candid dialogue)',
          'long_term_growth': 'Very Positive (Jupiter blesses shared goals & prosperity)',
        },
        'guidance':
            'Connect your free ApiClay public App ID in Settings to run full live Ashtakoot & multi-sector compatibility calculations.',
      };
    }

    return {
      'success': true,
      'route': route.vendorRoute,
      'profile': '$name · $dob $tob ($lang)',
      'preview_summary':
          'Interactive Demo Preview for ${route.title}. Tap the Settings gear icon and paste your free ApiClay public App ID (app_...) to fetch live Vedic calculations directly via the apiclay SDK — zero backend needed.',
      'key_insights': [
        'Endpoint wired: POST ${route.vendorRoute}',
        'Language active: ${lang == 'hi' ? 'Hindi (हिन्दी)' : 'English (en)'}',
        'Security model: Public App ID only — zero secret API keys inside the app',
      ],
    };
  }
}
