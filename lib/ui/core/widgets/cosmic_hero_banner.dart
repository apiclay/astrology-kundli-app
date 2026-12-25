import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/models/astrology_route.dart';
import '../../../domain/models/birth_profile.dart';
import '../theme/app_theme.dart';

/// Luxury cosmic hero banner featuring custom-painted golden astrolabe rings,
/// subtle starlight, birth profile summary, and 1-tap quick-launch featured routes.
class CosmicHeroBanner extends StatelessWidget {
  const CosmicHeroBanner({
    super.key,
    required this.profile,
    required this.isLiveConnected,
    required this.onEditProfile,
    required this.onOpenSetup,
    required this.onLaunchRoute,
  });

  final BirthProfile profile;
  final bool isLiveConnected;
  final VoidCallback onEditProfile;
  final VoidCallback onOpenSetup;
  final ValueChanged<AstrologyRouteSpec> onLaunchRoute;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final featured = AstrologyRouteCatalog.featured;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF17143A),
                          Color(0xFF1E1B52),
                          Color(0xFF0E1634),
                        ]
                      : const [
                          Color(0xFF1E1B4B),
                          Color(0xFF312E81),
                          Color(0xFF1E293B),
                        ],
                ),
              ),
              child: const CustomPaint(painter: _AstrolabeBackdropPainter()),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AstroVedaTheme.celestialGold.withValues(alpha: 0.42),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [
                                AstroVedaTheme.celestialGold,
                                AstroVedaTheme.antiqueAmber,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AstroVedaTheme.celestialGold
                                    .withValues(alpha: 0.35),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.nights_stay_rounded,
                            color: Color(0xFF1A1102),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${profile.dob} · ${profile.tob} · ${profile.cityName}',
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onEditProfile,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFFEF3C7),
                            side: BorderSide(
                              color: AstroVedaTheme.celestialGold
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          icon: const Icon(Icons.edit_calendar_rounded, size: 16),
                          label: const Text('Birth Details'),
                        ),
                        FilledButton.icon(
                          onPressed: onOpenSetup,
                          style: FilledButton.styleFrom(
                            backgroundColor: isLiveConnected
                                ? const Color(0xFF16A34A)
                                : AstroVedaTheme.celestialGold,
                            foregroundColor: isLiveConnected
                                ? Colors.white
                                : const Color(0xFF1C1202),
                          ),
                          icon: Icon(
                            isLiveConnected
                                ? Icons.verified_rounded
                                : Icons.bolt_rounded,
                            size: 16,
                          ),
                          label: Text(
                            isLiveConnected ? 'ApiClay Live' : 'Connect App ID',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'QUICK LAUNCH · 40 LIVE VEDIC ENDPOINTS',
                  style: TextStyle(
                    color: Color(0xFFFDE68A),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final route in featured)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => onLaunchRoute(route),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.09),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: route.suite.accentColor
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    route.suite.icon,
                                    size: 15,
                                    color: route.suite.accentColor,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    route.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AstrolabeBackdropPainter extends CustomPainter {
  const _AstrolabeBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = const Color(0x28FBBF24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    final center = Offset(size.width * 0.90, size.height * 0.16);
    for (final r in [52.0, 94.0, 146.0, 205.0]) {
      canvas.drawCircle(center, r, ringPaint);
    }
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawLine(
        center + Offset(math.cos(a) * 52, math.sin(a) * 52),
        center + Offset(math.cos(a) * 146, math.sin(a) * 146),
        ringPaint,
      );
    }

    final starPaint = Paint()..style = PaintingStyle.fill;
    const starCoords = [
      Offset(0.08, 0.22),
      Offset(0.18, 0.78),
      Offset(0.32, 0.14),
      Offset(0.47, 0.34),
      Offset(0.61, 0.18),
      Offset(0.73, 0.65),
      Offset(0.84, 0.82),
      Offset(0.95, 0.45),
    ];
    for (var i = 0; i < starCoords.length; i++) {
      final pt = Offset(
        starCoords[i].dx * size.width,
        starCoords[i].dy * size.height,
      );
      starPaint.color = i.isEven
          ? const Color(0x88FDE68A)
          : const Color(0x6693C5FD);
      canvas.drawCircle(pt, i.isEven ? 2.1 : 1.5, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
