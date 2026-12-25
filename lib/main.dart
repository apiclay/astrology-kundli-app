import 'package:flutter/material.dart';

import 'data/repositories/astrology_repository.dart';
import 'data/services/astrology_api_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/studio/view_models/astrology_view_model.dart';
import 'ui/features/studio/views/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final service = AstrologyApiService();
  final repository = AstrologyRepository(apiService: service);
  final viewModel = AstrologyViewModel(repository: repository)..initialize();
  runApp(AstroVedaApp(viewModel: viewModel));
}

/// Flagship open-source Vedic Astrology Flutter app powered by ApiClay
/// (`pub.dev/packages/apiclay`, 40 Astrology routes, zero backend servers).
class AstroVedaApp extends StatelessWidget {
  const AstroVedaApp({
    super.key,
    required this.viewModel,
  });

  final AstrologyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'AstroVeda · Vedic Astrology App',
          debugShowCheckedModeBanner: false,
          theme: AstroVedaTheme.light(),
          darkTheme: AstroVedaTheme.dark(),
          themeMode: viewModel.themeMode,
          home: AstroVedaHomeShell(viewModel: viewModel),
        );
      },
    );
  }
}
