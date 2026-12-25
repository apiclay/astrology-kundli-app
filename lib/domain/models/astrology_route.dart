import 'package:flutter/material.dart';

/// Thematic suites organizing all 40 ApiClay Astrology API routes
/// (every route on `apiclay.com/api/astrology` except `/yearly-report`).
enum AstrologySuite {
  chartsAndAi(
    title: 'Charts & AI',
    subtitle: 'Lagna Kundli, divisional charts, AI astrologer chat & birth rectification',
    icon: Icons.auto_awesome_rounded,
    accentColor: Color(0xFFFBBF24),
  ),
  transitsAndReports(
    title: 'Transits & Dasha',
    subtitle: 'Live planetary transits, Rajyog, Sade Sati, Lomanshadi & lucky hours',
    icon: Icons.public_rounded,
    accentColor: Color(0xFF38BDF8),
  ),
  compatibility(
    title: 'Compatibility',
    subtitle: 'Relationship matchmaking, Ashtakoot Guna Milan & daily forecasts',
    icon: Icons.favorite_rounded,
    accentColor: Color(0xFFF472B6),
  ),
  numerology(
    title: 'Numerology',
    subtitle: 'Lo Shu Grid, Chaldean & Pythagorean destiny, lucky numbers & name compare',
    icon: Icons.looks_one_rounded,
    accentColor: Color(0xFFF59E0B),
  ),
  lalKitabAndBnn(
    title: 'Lal Kitab & BNN',
    subtitle: 'Lal Kitab karmic remedies, Traditional Kitab & Bhrigu Nandi Nadi',
    icon: Icons.menu_book_rounded,
    accentColor: Color(0xFFFB7185),
  ),
  karmaAndVastu(
    title: 'Karma & Vastu',
    subtitle: 'Past-life karma lenses, city relocation astrocartography & Vastu Shastra',
    icon: Icons.explore_rounded,
    accentColor: Color(0xFF2DD4BF),
  ),
  wellnessAndRemedies(
    title: 'Yoga & Remedies',
    subtitle: 'Ayurveda Prakriti/Vikriti, personalized Yoga, Meditation, Rudraksh & Gemstones',
    icon: Icons.spa_rounded,
    accentColor: Color(0xFF4ADE80),
  );

  const AstrologySuite({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
}

/// Optional extra input requirement for specialized Astrology API endpoints.
enum RouteInputKind {
  standardBirth,
  question,
  partnerComparison,
  luckyNumber,
  compareNames,
  kitabEvent,
  relocationTarget,
  vastuGoal,
  vastuAssessment,
  transitEvents,
  reportMetaType,
  ayurvedaAnswers,
  languageOnly,
  rectification,
}

/// Immutable specification for one ApiClay `@astrology` POST endpoint.
class AstrologyRouteSpec {
  const AstrologyRouteSpec({
    required this.path,
    required this.title,
    required this.description,
    required this.suite,
    this.inputKind = RouteInputKind.standardBirth,
    this.featured = false,
  });

  final String path;
  final String title;
  final String description;
  final AstrologySuite suite;
  final RouteInputKind inputKind;
  final bool featured;

  /// Full vendor/route identifier passed to `ApiClay.call(...)`.
  String get vendorRoute => 'astrology$path';
}

/// Authoritative catalog of all 40 supported ApiClay Astrology API routes.
/// Explicitly excludes `/yearly-report` per product specification.
class AstrologyRouteCatalog {
  const AstrologyRouteCatalog._();

  static const List<AstrologyRouteSpec> all = [
    // 1. Birth Chart & AI Astrologer (5)
    AstrologyRouteSpec(
      path: '/charts',
      title: 'Full Vedic Birth Chart',
      description:
          'Complete Lagna Kundli (North & South Indian), 12 planets, Nakshatra, Dasha & Ashtakavarga.',
      suite: AstrologySuite.chartsAndAi,
      featured: true,
    ),
    AstrologyRouteSpec(
      path: '/initial/chat',
      title: 'AI Astrologer Reading',
      description:
          'Conversational Vedic birth chart interpretation covering ascendant, personality & aspects.',
      suite: AstrologySuite.chartsAndAi,
      featured: true,
    ),
    AstrologyRouteSpec(
      path: '/bounty_query',
      title: 'Ask the AI Astrologer',
      description:
          'Ask any career, love, wealth, or life-timing question grounded in your live Vedic chart.',
      suite: AstrologySuite.chartsAndAi,
      inputKind: RouteInputKind.question,
      featured: true,
    ),
    AstrologyRouteSpec(
      path: '/charts/ashtakavarga-extended',
      title: 'Extended Ashtakavarga',
      description:
          'Deep Sarvashtakavarga & Bhinnashtakavarga house strength matrix with Ekadhipatya reductions.',
      suite: AstrologySuite.chartsAndAi,
    ),
    AstrologyRouteSpec(
      path: '/rectify',
      title: 'Birth Time Rectification',
      description:
          'Refine uncertain birth times by aligning major life events with planetary milestones.',
      suite: AstrologySuite.chartsAndAi,
      inputKind: RouteInputKind.rectification,
    ),

    // 2. Transits & Life Reports (5)
    AstrologyRouteSpec(
      path: '/transit',
      title: 'Planetary Transits',
      description:
          'Real-time Gochar transits overlaid against your natal houses and current Moon sign.',
      suite: AstrologySuite.transitsAndReports,
      featured: true,
    ),
    AstrologyRouteSpec(
      path: '/transit-events',
      title: 'Transit Event Predictions',
      description:
          'Scan upcoming windows for major planetary aspects, triggers & 5-level Dasha intersections.',
      suite: AstrologySuite.transitsAndReports,
      inputKind: RouteInputKind.transitEvents,
    ),
    AstrologyRouteSpec(
      path: '/lomanshadi',
      title: 'Lomanshadi Life Timeline',
      description:
          'Classical Vedic milestone timeline mapping key turning points across life phases.',
      suite: AstrologySuite.transitsAndReports,
    ),
    AstrologyRouteSpec(
      path: '/my/report',
      title: 'Rajyog, Sade Sati & Remedies',
      description:
          'Focused deep-dive reports for Rajyog combinations, Saturn Sade Sati & Vedic remedies.',
      suite: AstrologySuite.transitsAndReports,
      inputKind: RouteInputKind.reportMetaType,
    ),
    AstrologyRouteSpec(
      path: '/astrological-attributes',
      title: 'Lucky Attributes & Hours',
      description:
          'Daily favorable colors, directions, numbers, Hora timings & auspicious Muhurta windows.',
      suite: AstrologySuite.transitsAndReports,
    ),

    // 3. Compatibility & Matchmaking (2)
    AstrologyRouteSpec(
      path: '/compatibility',
      title: 'Compatibility & Matchmaking',
      description:
          'Full Vedic partner match across love, communication, marriage & business harmony.',
      suite: AstrologySuite.compatibility,
      inputKind: RouteInputKind.partnerComparison,
      featured: true,
    ),
    AstrologyRouteSpec(
      path: '/compatibility/upcoming',
      title: 'Daily Compatibility Forecast',
      description:
          'Day-by-day relationship energy & emotional alignment forecast for two birth profiles.',
      suite: AstrologySuite.compatibility,
      inputKind: RouteInputKind.partnerComparison,
    ),

    // 4. Numerology Studio (5)
    AstrologyRouteSpec(
      path: '/numerology/quick',
      title: 'Quick Lo Shu Numerology',
      description:
          'Instant Life Path, Destiny, Psychic & Soul Urge numbers with an interactive 3×3 Lo Shu Grid.',
      suite: AstrologySuite.numerology,
      featured: true,
    ),
    AstrologyRouteSpec(
      path: '/numerology',
      title: 'Numerology Analysis',
      description:
          'Full Chaldean & Pythagorean name vibration, karmic lessons & personal year cycles.',
      suite: AstrologySuite.numerology,
    ),
    AstrologyRouteSpec(
      path: '/numerology/comprehensive',
      title: 'Comprehensive Numerology',
      description:
          'In-depth life blueprint combining Lo Shu arrows, planes of expression & pinnacle cycles.',
      suite: AstrologySuite.numerology,
    ),
    AstrologyRouteSpec(
      path: '/numerology/check_number',
      title: 'Check a Lucky Number',
      description:
          'Evaluate any phone number, house number, or vehicle plate against your birth vibration.',
      suite: AstrologySuite.numerology,
      inputKind: RouteInputKind.luckyNumber,
    ),
    AstrologyRouteSpec(
      path: '/numerology/compare_names',
      title: 'Compare Name Spellings',
      description:
          'Compare two name or brand spelling variations for harmony with your birth date.',
      suite: AstrologySuite.numerology,
      inputKind: RouteInputKind.compareNames,
    ),

    // 5. Lal Kitab, Kitab & BNN (8)
    AstrologyRouteSpec(
      path: '/lal-kitab',
      title: 'Lal Kitab Predictions',
      description:
          'Authentic Lal Kitab house placements, karmic debts (Rin) & practical household upay.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),
    AstrologyRouteSpec(
      path: '/lal-kitab/comprehensive',
      title: 'Comprehensive Lal Kitab',
      description:
          'Full Varshaphal chart, planetary friendships & deep Lal Kitab remedy guide.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),
    AstrologyRouteSpec(
      path: '/lal-kitab/transits',
      title: 'Lal Kitab Transits',
      description:
          'Annual Lal Kitab planetary progressions and active house influences.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),
    AstrologyRouteSpec(
      path: '/traditional-kitab',
      title: 'Traditional Kitab Events',
      description:
          'Classical Kitab planetary event detection for any chosen date and time.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),
    AstrologyRouteSpec(
      path: '/traditional-kitab/analyze',
      title: 'Analyze Kitab Event Period',
      description:
          'Inspect a specific Kitab event window across custom days or months.',
      suite: AstrologySuite.lalKitabAndBnn,
      inputKind: RouteInputKind.kitabEvent,
    ),
    AstrologyRouteSpec(
      path: '/bnn',
      title: 'BNN Predictions',
      description:
          'Bhrigu Nandi Nadi directional planetary combinations & life-theme readings.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),
    AstrologyRouteSpec(
      path: '/bnn/comprehensive',
      title: 'Comprehensive BNN Analysis',
      description:
          'Complete Bhrigu Nandi Nadi career, wealth, relationship & planetary progression dossier.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),
    AstrologyRouteSpec(
      path: '/bnn/transit',
      title: 'BNN Transit Activations',
      description:
          'Jupiter & Saturn Nadi degree activations triggering key natal yogas.',
      suite: AstrologySuite.lalKitabAndBnn,
    ),

    // 6. Karma, Relocation & Vastu (6)
    AstrologyRouteSpec(
      path: '/karma',
      title: 'Karma & Past-Life Analysis',
      description:
          'Explore Rahu-Ketu karmic axis, soul lessons & dharma themes across multiple lenses.',
      suite: AstrologySuite.karmaAndVastu,
    ),
    AstrologyRouteSpec(
      path: '/karma/relocation',
      title: 'Relocation Astrocartography',
      description:
          'See how moving to a target city shifts your ascendant, career & prosperity houses.',
      suite: AstrologySuite.karmaAndVastu,
      inputKind: RouteInputKind.relocationTarget,
    ),
    AstrologyRouteSpec(
      path: '/vastu',
      title: 'Vastu Questionnaire',
      description:
          'Personalized home & workspace Vastu diagnostic tailored to your natal chart.',
      suite: AstrologySuite.karmaAndVastu,
    ),
    AstrologyRouteSpec(
      path: '/vastu/assess',
      title: 'Score Vastu Assessment',
      description:
          'Evaluate directional balance across entrance, kitchen, study & bedroom zones.',
      suite: AstrologySuite.karmaAndVastu,
      inputKind: RouteInputKind.vastuAssessment,
    ),
    AstrologyRouteSpec(
      path: '/vastu/goals',
      title: 'Vastu Life Goals',
      description:
          'Discover directional Vastu goal priorities aligned to your planetary periods.',
      suite: AstrologySuite.karmaAndVastu,
    ),
    AstrologyRouteSpec(
      path: '/vastu/goal',
      title: 'Vastu Advice for a Goal',
      description:
          'Targeted spatial adjustments for wealth, career, health, or peace of mind.',
      suite: AstrologySuite.karmaAndVastu,
      inputKind: RouteInputKind.vastuGoal,
    ),

    // 7. Ayurveda, Yoga & Remedies (9)
    AstrologyRouteSpec(
      path: '/yoga/prescription',
      title: 'Personalized Yoga Prescription',
      description:
          'Vedic chart-aligned asanas and pranayama tuned to your planetary energies.',
      suite: AstrologySuite.wellnessAndRemedies,
    ),
    AstrologyRouteSpec(
      path: '/yoga/plan',
      title: '7-Day Cosmic Yoga Plan',
      description:
          'Structured week-long daily yoga sequence matched to active weekday planetary rulers.',
      suite: AstrologySuite.wellnessAndRemedies,
    ),
    AstrologyRouteSpec(
      path: '/meditation/prescription',
      title: 'Meditation Prescription',
      description:
          'Custom dhyana, mantra & breathwork guidance aligned to your Moon Nakshatra.',
      suite: AstrologySuite.wellnessAndRemedies,
    ),
    AstrologyRouteSpec(
      path: '/prakriti-questions',
      title: 'Prakriti Dosha Questions',
      description:
          'Fetch the Ayurvedic Prakriti questionnaire (Vata, Pitta, Kapha constitution).',
      suite: AstrologySuite.wellnessAndRemedies,
      inputKind: RouteInputKind.languageOnly,
    ),
    AstrologyRouteSpec(
      path: '/prakriti-assessment',
      title: 'Prakriti Dosha Assessment',
      description:
          'Score your innate Ayurvedic constitution from Prakriti questionnaire responses.',
      suite: AstrologySuite.wellnessAndRemedies,
      inputKind: RouteInputKind.ayurvedaAnswers,
    ),
    AstrologyRouteSpec(
      path: '/vikriti-questions',
      title: 'Vikriti Balance Questions',
      description:
          'Fetch the current-state Vikriti imbalance questionnaire in English or Hindi.',
      suite: AstrologySuite.wellnessAndRemedies,
      inputKind: RouteInputKind.languageOnly,
    ),
    AstrologyRouteSpec(
      path: '/vikriti-check',
      title: 'Vikriti Imbalance Check',
      description:
          'Identify present Dosha imbalances with restorative Ayurvedic routine tips.',
      suite: AstrologySuite.wellnessAndRemedies,
      inputKind: RouteInputKind.ayurvedaAnswers,
    ),
    AstrologyRouteSpec(
      path: '/rudraksh',
      title: 'Rudraksh Recommendations',
      description:
          'Sacred Mukhi Rudraksh guidance harmonized with your Lagna and current Dasha.',
      suite: AstrologySuite.wellnessAndRemedies,
    ),
    AstrologyRouteSpec(
      path: '/gemstone',
      title: 'Vedic Gemstone Advisor',
      description:
          'Life stone, lucky stone & benefic Ratna guidance with metal, weight & mantra notes.',
      suite: AstrologySuite.wellnessAndRemedies,
    ),
  ];

  static List<AstrologyRouteSpec> bySuite(AstrologySuite suite) =>
      all.where((r) => r.suite == suite).toList(growable: false);

  static List<AstrologyRouteSpec> get featured =>
      all.where((r) => r.featured).toList(growable: false);

  static AstrologyRouteSpec byPath(String path) =>
      all.firstWhere((r) => r.path == path);
}
