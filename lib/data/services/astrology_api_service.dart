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
      await Future<void>.delayed(const Duration(milliseconds: 160));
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
          {'name': 'Sun', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '28°24′', 'retro': false},
          {'name': 'Moon', 'house': 9, 'sign': 'Taurus', 'sign_number': 2, 'degree': '18°56′', 'retro': false},
          {'name': 'Mars', 'house': 8, 'sign': 'Aries', 'sign_number': 1, 'degree': '22°08′', 'retro': false},
          {'name': 'Mercury', 'house': 12, 'sign': 'Leo', 'sign_number': 5, 'degree': '25°27′', 'retro': false},
          {'name': 'Jupiter', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '06°19′', 'retro': false},
          {'name': 'Venus', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '09°37′', 'retro': false},
          {'name': 'Saturn', 'house': 4, 'sign': 'Sagittarius', 'sign_number': 9, 'degree': '25°11′', 'retro': true},
          {'name': 'Rahu', 'house': 5, 'sign': 'Capricorn', 'sign_number': 10, 'degree': '12°52′', 'retro': true},
          {'name': 'Ketu', 'house': 11, 'sign': 'Cancer', 'sign_number': 4, 'degree': '12°52′', 'retro': true},
        ],
        'current_dasha': {
          'current_dasha_string': 'Jupiter-Venus-Venus-Rahu-Mercury',
          'mahadasha_lord': 'Jupiter',
          'antardasha_lord': 'Venus',
          'birth_nakshatra': 'Rohini',
          'mahadasha': {
            'lord': 'Jupiter',
            'duration_years': 16,
            'elapsed_years': 8.1,
            'remaining_years': 7.9,
            'start_date': '2018-12-02',
            'end_date': '2034-12-02',
          },
          'antardasha': {
            'lord': 'Venus',
            'duration_months': 32.0,
            'elapsed_months': 2.4,
            'remaining_months': 29.6,
            'start_date': '2026-10-14',
            'end_date': '2029-06-14',
          },
        },
        'ashtakavarga': {
          'lagna_sign': 6,
          'sarvashtakavarga': {
            'scores': [28, 37, 31, 31, 19, 22, 31, 23, 31, 26, 33, 25],
            'total': 337,
          },
        },
        'name_letter_info': {
          'moon_nakshatra': 'Rohini',
          'recommended_letter': 'Vi',
          'recommended_letter_devanagari': 'वी',
        },
      };
    }

    if (route.path == '/astrological-attributes') {
      return {
        'success': true,
        'data': {
          'attributes': {
            'dosha_profile': {'astrological_tendency': 'Pitta-Kapha'},
            'elemental_imbalance': {
              'analysis':
                  'A touch of extra Fire adds spark to your day — channel that drive purposefully, while Air invites a meaningful conversation and Earth asks for one concrete step.',
              'balance': {'Fire': 34.0, 'Water': 27.5, 'Earth': 20.0, 'Air': 18.5},
            },
            'lucky_numbers': {
              'lucky': [
                {'number': 2, 'score': 6.94},
                {'number': 11, 'score': 6.94},
                {'number': 20, 'score': 6.94},
                {'number': 9, 'score': 4.43},
              ],
            },
            'lucky_letters': {
              'lucky': [
                {'letter': 'T', 'score': 7.37},
                {'letter': 'H', 'score': 7.21},
                {'letter': 'G', 'score': 6.65},
                {'letter': 'V', 'score': 4.83},
              ],
            },
            'lucky_colors': {
              'element_support': [
                {
                  'element': 'Water',
                  'support_colors': ['Blue', 'White', 'Silver', 'Sea Green'],
                  'aromas': ['Jasmine', 'Sandalwood'],
                },
              ],
            },
            'planet_strength_index': {
              'Jupiter': {'natal_sign': 'Cancer', 'natal_strength': 'exalted', 'score': 82.0},
              'Mars': {'natal_sign': 'Aries', 'natal_strength': 'own_sign', 'score': 76.0},
              'Moon': {'natal_sign': 'Taurus', 'natal_strength': 'exalted', 'score': 88.0},
              'Mercury': {'natal_sign': 'Leo', 'natal_strength': 'neutral', 'score': 62.0},
            },
          },
        },
      };
    }

    if (route.path == '/numerology/check_number') {
      final numStr = (payload['number'] ?? '981108').toString();
      return {
        'success': true,
        'data': {
          'input': {'number': numStr, 'digit_count': numStr.length},
          'system': payload['system'] ?? 'chaldean',
          'verdict': {
            'icon': '✅',
            'label': 'Good Match — Expression aligns',
            'level': 'good_match',
            'matched_labels': ['Expression'],
          },
          'reduction': {
            'root': 9,
            'steps': [27, 9],
            'compound_meaning': {
              'name': 'The Sceptre / Spiritual Authority',
              'number': 27,
              'symbol': 'Royal Sceptre',
              'plain_english':
                  'Compound 27 brings wise authority and quiet influence — strong for leadership, teaching, and advisory roles.',
            },
          },
          'root_profile': {
            'number': 9,
            'planet': 'Mars',
            'meaning': {
              'label': 'The Humanitarian',
              'emoji': '🌍',
              'element': 'Fire',
              'colour_hex': '#ef4444',
              'ruling_planet': 'Mars',
              'strength_rating': 8,
              'keyword_tags': ['compassion', 'completion', 'wisdom', 'service'],
              'plain_english':
                  'Number 9 carries generous leadership, completion energy, and magnetic conviction.',
            },
            'lucky_attributes': {
              'colour_hex': '#dc2626',
              'colour_name': 'Red / Coral',
              'day': 'Tuesday',
              'direction': 'South',
              'metal': 'Copper',
              'stone': 'Red Coral',
              'lucky_numbers': [9, 18, 27, 36],
            },
          },
          'matches': [
            {
              'label': 'Life Path',
              'number': 6,
              'match': false,
              'compatibility': {
                'score': 9.5,
                'harmony_note':
                    'Deeply harmonious combination — generous, creative, and magnetic.',
              },
            },
            {
              'label': 'Expression',
              'number': 9,
              'match': true,
              'compatibility': {
                'score': 7.5,
                'harmony_note':
                    'Exact vibrational match with your Expression number.',
              },
            },
            {
              'label': 'Soul Urge',
              'number': 5,
              'match': false,
              'compatibility': {
                'score': 8.0,
                'harmony_note':
                    'Freedom meets purpose in an expansive combination.',
              },
            },
          ],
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
          'lo_shu': {
            'grid': {'1': 2, '5': 1, '8': 1, '9': 2},
            'present': [1, 5, 8, 9],
            'absent': [2, 3, 4, 6, 7],
            'planes': {
              'will': {'label': 'Will Plane (9-5-1)', 'score': 'Complete', 'strength': 'strong'},
              'practical': {'label': 'Practical Plane (8-1-6)', 'score': '2/3', 'strength': 'partial'},
              'mental': {'label': 'Mental Plane (4-9-2)', 'score': '1/3', 'strength': 'weak'},
              'emotional': {'label': 'Emotional Plane (3-5-7)', 'score': '1/3', 'strength': 'weak'},
            },
          },
        },
      };
    }

    if (route.path == '/bounty_query') {
      final q = (payload['question_text'] ??
              'What career breakthrough awaits me in the next 12 months?')
          .toString();
      return {
        'success': true,
        'count': 1,
        'replies': [
          {
            'question_text': q,
            'engines_used': ['attributes', 'bnn', 'gemstone_rudraksha', 'jaimini', 'lal_kitab', 'mantras'],
            'free_text':
                'A strong **career breakthrough** is building over the next 12 months, propelled by **Jupiter, Sun & Venus in your 11th house of gains** (Career Score: **60**).',
            'paid_text':
                '## Answer\nYour 11th house of income and networks is activated by **Exalted Jupiter**, **Sun**, and **Venus**, opening doors to senior responsibility and new revenue streams.\n\n## Key Findings\n- **Ascendant:** Virgo (Mercury Lord)\n- **Active Dasha:** Jupiter Mahadasha → Venus Antardasha\n- **Raj Yogas:** **14 Yogas** detected — strongest is **Sarala Yoga**\n\n## Recommended Practice\n- **Primary Gemstone:** **Emerald (पन्ना)** in Gold/Silver on Wednesday morning\n- **Mantra:** *Om Budhaya Namah* × 108 on Wednesdays',
          },
        ],
      };
    }

    if (route.path == '/initial/chat') {
      return {
        'success': true,
        'response': {
          'ascendant': [
            {
              'ascendant': 'Virgo',
              'ascendant_degree': 28.71,
              'ascendant_lord': 'Mercury',
              'ascendant_nakshatra': 'Chitra',
              'day_for_fasting': 'Wednesday',
              'flagship_qualities':
                  'Kanya Lagna natives unite Mercury\'s sharp precision with grounded practicality — excelling at strategy, systems, leadership, and craftsmanship.',
              'bad_qualities': 'Overthinking, Perfectionism, Self-criticism',
              'gayatri_mantra':
                  'Om Budhagrahaya Vidmahe Indu Putraya Dheemahi Tanno Budhah Prachodayat',
              'general_prediction':
                  'Ruled by Mercury, you thrive in analytical leadership, technology, medicine, research, and high-trust advisory roles.',
            },
          ],
          'personal_characteristics': [
            {
              'current_house': 1,
              'current_zodiac': 'Virgo',
              'lord_of_zodiac': 'Mercury',
              'lord_strength': 'Strong',
              'personalised_prediction':
                  'Composed presence, observant intellect, and steady growth through disciplined craft.',
            },
            {
              'current_house': 11,
              'current_zodiac': 'Cancer',
              'lord_of_zodiac': 'Moon',
              'lord_strength': 'Exalted',
              'personalised_prediction':
                  'Abundant networks, mentors, and long-term prosperity blessed by Jupiter and Venus.',
            },
          ],
          'planet_details': {
            'lucky_colors': ['Emerald Green', 'White', 'Soft Gold'],
            'lucky_gem': ['Emerald (Panna)', 'Diamond'],
            'lucky_letters': ['P', 'T', 'N', 'V'],
            'current_dasa': 'Jupiter → Venus',
          },
        },
      };
    }

    if (route.path.startsWith('/compatibility')) {
      return {
        'success': true,
        'master_compatibility': {
          'advanced_composite_score': 79.21,
          'compatibility_level': 'Strong Match',
          'recommendation':
              'Deep emotional resonance with complementary strengths and strong shared growth potential.',
          'parameters': {
            'arudha_lagna': {
              'label': 'Arudha Lagna Harmony',
              'compatibility': 72.0,
              'level': 'Supportive Signs',
              'comprehensive_analysis':
                  'Supportive perception and mutual respect minimize ego friction.',
            },
            'emotional_moon': {
              'label': 'Moon & Emotional Sync',
              'compatibility': 86.0,
              'level': 'Highly Auspicious',
              'comprehensive_analysis':
                  'Trine Moon alignment creates natural warmth, trust, and calm understanding.',
            },
          },
        },
        'numerology_compatibility': {
          'overall_score': 73,
          'compatibility_level': 'Excellent',
          'verdict': 'Strong Compatibility',
          'verdict_detail':
              'Shared values and complementary drives foster effortless teamwork and deep affection.',
          'comparisons': [
            {
              'dimension': 'Life Path',
              'number_a': 6,
              'number_b': 9,
              'score': 95.0,
              'harmony_note':
                  'One of the warmest pairings in numerology — generous, romantic, and purpose-driven.',
            },
            {
              'dimension': 'Soul Urge',
              'number_a': 5,
              'number_b': 3,
              'score': 82.0,
              'harmony_note':
                  'Playful communication and creative spontaneity keep the bond vibrant.',
            },
          ],
        },
        'house_compatibility': {
          'interpretation': 'Supportive',
          'overall_score': 74,
          'house_details': [
            {'house': 7, 'average_score': 82.0, 'person1_score': 80.0, 'person2_score': 84.0},
            {'house': 5, 'average_score': 78.0, 'person1_score': 75.0, 'person2_score': 81.0},
            {'house': 11, 'average_score': 85.0, 'person1_score': 88.0, 'person2_score': 82.0},
          ],
        },
      };
    }

    if (route.path == '/transit') {
      return {
        'success': true,
        'current_transit': {
          'ayanamsha': 'Lahiri',
          'planetary_positions': [
            {'name': 'Sun', 'zodiac_sign': 'Sagittarius', 'formatted_position': "9° 38' Sagittarius", 'is_retrograde': false},
            {'name': 'Moon', 'zodiac_sign': 'Cancer', 'formatted_position': "2° 37' Cancer", 'is_retrograde': false},
            {'name': 'Mercury', 'zodiac_sign': 'Sagittarius', 'formatted_position': "5° 37' Sagittarius", 'is_retrograde': false},
            {'name': 'Venus', 'zodiac_sign': 'Libra', 'formatted_position': "23° 05' Libra", 'is_retrograde': false},
            {'name': 'Mars', 'zodiac_sign': 'Leo', 'formatted_position': "14° 42' Leo", 'is_retrograde': false},
            {'name': 'Jupiter', 'zodiac_sign': 'Leo', 'formatted_position': "2° 31' Leo", 'is_retrograde': true},
            {'name': 'Saturn', 'zodiac_sign': 'Pisces', 'formatted_position': "13° 53' Pisces", 'is_retrograde': false},
          ],
        },
        'transit_analysis': {
          'fastest_moving': 'Moon',
          'retrograde_planets': ['Jupiter', 'Uranus', 'Rahu', 'Ketu'],
          'total_planets': 13,
        },
      };
    }

    return {
      'success': true,
      'summary':
          'Connect your free ApiClay public App ID in Settings to fetch real-time Vedic calculations for ${route.title}.',
      'highlights': [
        'Profile: $name ($dob · $tob)',
        'Language: ${lang == 'hi' ? 'हिन्दी' : 'English'}',
        'Powered directly by ApiClay SDK — zero backend server needed',
      ],
    };
  }
}
