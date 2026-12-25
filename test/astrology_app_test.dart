import 'package:astroveda_app/config/apiclay_config.dart';
import 'package:astroveda_app/data/repositories/astrology_repository.dart';
import 'package:astroveda_app/data/services/astrology_api_service.dart';
import 'package:astroveda_app/domain/models/astrology_route.dart';
import 'package:astroveda_app/domain/models/birth_profile.dart';
import 'package:astroveda_app/main.dart';
import 'package:astroveda_app/ui/core/widgets/kundli_chart_card.dart';
import 'package:astroveda_app/ui/core/widgets/lo_shu_grid_card.dart';
import 'package:astroveda_app/ui/features/studio/view_models/astrology_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Catalog contains exactly 40 Astrology routes and excludes /yearly-report',
      () {
    final paths = AstrologyRouteCatalog.all.map((r) => r.path).toList();
    expect(paths.length, 40);
    expect(paths.toSet().length, 40);
    expect(paths, isNot(contains('/yearly-report')));
    expect(paths, contains('/charts'));
    expect(paths, contains('/numerology/quick'));
    expect(paths, contains('/compatibility'));
    expect(paths, contains('/vastu'));
    expect(paths, contains('/gemstone'));
  });

  test('/initial/chat payload strictly omits undeclared name & gender fields',
      () {
    final repo = AstrologyRepository(apiService: AstrologyApiService());
    final payload = repo.buildPayload(
      route: AstrologyRouteCatalog.byPath('/initial/chat'),
      primary: BirthProfile.samplePrimary,
      partner: BirthProfile.samplePartner,
    );
    expect(payload.keys, containsAll(['dob', 'tob', 'lat', 'lon', 'language']));
    expect(payload.containsKey('name'), isFalse);
    expect(payload.containsKey('gender'), isFalse);
  });

  test('VedicChartData parses real ApiClay /charts JSON structure accurately',
      () {
    final sample = {
      'ascendant_sign': 'Virgo',
      'ascendant_sign_number': 6,
      'planets': [
        {
          'name': 'Sun',
          'house': 11,
          'sign': 'Cancer',
          'sign_number': 4,
          'degree': '28°24′',
          'retro': false,
        },
        {
          'name': 'Saturn',
          'house': 4,
          'sign': 'Sagittarius',
          'sign_number': 9,
          'degree': '25°11′',
          'retro': true,
        },
      ],
    };

    final chart = VedicChartData.tryParse(sample);
    expect(chart, isNotNull);
    expect(chart!.ascendantSign, 'Virgo');
    expect(chart.ascendantSignNumber, 6);
    expect(chart.housePlanets[1], contains('Asc'));
    expect(chart.housePlanets[11], contains('Su'));
    expect(chart.housePlanets[4], contains('Sa(R)'));
    expect(chart.signPlanets[4], contains('Su'));
    expect(chart.signPlanets[9], contains('Sa(R)'));
  });

  test('LoShuGridCard parses real ApiClay /numerology/quick payload', () {
    final payload = {
      'success': true,
      'data': {
        'life_path': 6,
        'destiny_number': 6,
        'lo_shu': {
          'grid': {'1': 2, '5': 1, '8': 1, '9': 2},
        },
      },
    };
    final extracted = LoShuGridCard.tryExtract(payload);
    expect(extracted, isNotNull);
    expect(extracted!['life_path'], 6);
    expect((extracted['lo_shu'] as Map)['grid']['9'], 2);
  });

  test('ApiClayConfig uses synthetic public IDs safely without secrets', () {
    const cfg = ApiClayConfig(webAppId: 'app_example_demo_123456');
    expect(cfg.hasAnyAppId, isTrue);
    final roundTrip = ApiClayConfig.fromJson(cfg.toJson());
    expect(roundTrip.webAppId, 'app_example_demo_123456');
  });

  testWidgets(
      'Consumer AstroVeda auto-loads Today Cosmos, Kundli North/South & Match',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final vm = AstrologyViewModel(
      repository: AstrologyRepository(apiService: AstrologyApiService()),
    );
    await vm.initialize();

    await tester.pumpWidget(AstroVedaApp(viewModel: vm));
    await tester.pumpAndSettle();

    expect(find.text('AstroVeda'), findsOneWidget);
    expect(find.textContaining('Good Cosmic Alignment'), findsOneWidget);
    expect(find.text('Active Vimshottari Dasha'), findsOneWidget);

    // Switch directly to Kundli tab — auto-loaded with North & South Indian charts!
    await tester.tap(find.text('Birth Kundli'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Vedic Lagna Kundli'), findsOneWidget);
    expect(find.text('Planetary Placements'), findsOneWidget);

    await tester.tap(find.text('South Indian'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Fixed Rashi signs'), findsOneWidget);

    // Switch directly to Match tab — auto-loaded Compatibility Showcase!
    await tester.tap(find.text('Kundli Matching'));
    await tester.pumpAndSettle();
    expect(find.text('Numerology & Soul Harmony'), findsOneWidget);
  });
}
