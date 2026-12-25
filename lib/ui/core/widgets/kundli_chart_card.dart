import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Parsed Vedic chart model extracted directly from ApiClay `/charts` JSON.
class VedicChartData {
  const VedicChartData({
    required this.ascendantSign,
    required this.ascendantSignNumber,
    required this.housePlanets,
    required this.signPlanets,
    required this.planetDetails,
  });

  final String ascendantSign;
  final int ascendantSignNumber; // 1 (Aries) .. 12 (Pisces)
  final Map<int, List<String>> housePlanets; // house 1..12 -> planet labels
  final Map<int, List<String>> signPlanets; // sign 1..12 -> planet labels
  final List<Map<String, dynamic>> planetDetails;

  bool get hasPlanets =>
      housePlanets.values.any((list) => list.isNotEmpty) ||
      signPlanets.values.any((list) => list.isNotEmpty);

  static VedicChartData? tryParse(dynamic data) {
    if (data is! Map) return null;
    final rawPlanets = data['planets'] ??
        (data['data'] is Map ? (data['data'] as Map)['planets'] : null);
    if (rawPlanets == null) return null;

    final ascSign = (data['ascendant_sign'] ?? 'Aries').toString();
    final ascNumRaw = data['ascendant_sign_number'];
    final ascNum =
        (ascNumRaw is int ? ascNumRaw : int.tryParse('$ascNumRaw')) ?? 1;
    final clampedAsc = ascNum.clamp(1, 12);

    final houses = <int, List<String>>{
      for (var i = 1; i <= 12; i++) i: <String>[],
    };
    final signs = <int, List<String>>{
      for (var i = 1; i <= 12; i++) i: <String>[],
    };
    final details = <Map<String, dynamic>>[];

    void addPlanet(String name, int? house, int? signNum, bool retro, String deg) {
      final abbr = _abbr(name) + (retro ? '(R)' : '');
      if (house != null && house >= 1 && house <= 12) {
        houses[house]!.add(abbr);
      }
      final resolvedSign = (signNum != null && signNum >= 1 && signNum <= 12)
          ? signNum
          : (house != null ? ((clampedAsc + house - 2) % 12) + 1 : null);
      if (resolvedSign != null) {
        signs[resolvedSign]!.add(abbr);
      }
      details.add({
        'name': name,
        'abbr': abbr,
        'house': house,
        'sign_number': resolvedSign,
        'degree': deg,
        'retro': retro,
      });
    }

    if (rawPlanets is List) {
      for (final item in rawPlanets) {
        if (item is! Map) continue;
        final name = (item['name'] ?? item['planet'] ?? '').toString();
        if (name.isEmpty) continue;
        final house = _parseInt(item['house'] ?? item['house_number']);
        final signNum = _parseInt(item['sign_number']);
        final retro = item['retro'] == true || item['is_retrograde'] == true;
        final deg = (item['degree'] ?? '').toString();
        addPlanet(name, house, signNum, retro, deg);
      }
    } else if (rawPlanets is Map) {
      rawPlanets.forEach((key, value) {
        if (value is Map) {
          final house = _parseInt(value['house'] ?? value['house_number']);
          final signNum = _parseInt(value['sign_number']);
          final retro = value['retro'] == true;
          final deg = (value['degree'] ?? '').toString();
          addPlanet(key.toString(), house, signNum, retro, deg);
        }
      });
    }

    // Ensure Lagna / Asc marker appears in House 1 & Ascendant Sign
    if (!houses[1]!.any((p) => p.startsWith('Asc'))) {
      houses[1]!.insert(0, 'Asc');
    }
    if (!signs[clampedAsc]!.any((p) => p.startsWith('Asc'))) {
      signs[clampedAsc]!.insert(0, 'Asc');
    }

    final parsed = VedicChartData(
      ascendantSign: ascSign,
      ascendantSignNumber: clampedAsc,
      housePlanets: houses,
      signPlanets: signs,
      planetDetails: details,
    );
    return parsed.hasPlanets ? parsed : null;
  }

  static int? _parseInt(dynamic v) => v is int ? v : int.tryParse('$v');

  static String _abbr(String planet) {
    final lower = planet.toLowerCase();
    if (lower.startsWith('asc') || lower.contains('lagna')) return 'Asc';
    if (lower.startsWith('sun') || lower.contains('surya')) return 'Su';
    if (lower.startsWith('moo') || lower.contains('chandra')) return 'Mo';
    if (lower.startsWith('mar') || lower.contains('mangal')) return 'Ma';
    if (lower.startsWith('mer') || lower.contains('budh')) return 'Me';
    if (lower.startsWith('jup') || lower.contains('guru')) return 'Ju';
    if (lower.startsWith('ven') || lower.contains('shukra')) return 'Ve';
    if (lower.startsWith('sat') || lower.contains('shani')) return 'Sa';
    if (lower.startsWith('rah')) return 'Ra';
    if (lower.startsWith('ket')) return 'Ke';
    if (lower.startsWith('ura')) return 'Ur';
    if (lower.startsWith('nep')) return 'Ne';
    if (lower.startsWith('plu')) return 'Pl';
    return planet.length > 3 ? planet.substring(0, 3) : planet;
  }
}

/// Interactive North Indian Diamond & South Indian Square Vedic Kundli Card.
class KundliChartCard extends StatefulWidget {
  const KundliChartCard({
    super.key,
    required this.chart,
  });

  final VedicChartData chart;

  @override
  State<KundliChartCard> createState() => _KundliChartCardState();
}

class _KundliChartCardState extends State<KundliChartCard> {
  bool _southIndian = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lineColor = isDark
        ? AstroVedaTheme.celestialGold.withValues(alpha: 0.85)
        : scheme.primary.withValues(alpha: 0.82);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.diamond_rounded,
                      color: isDark
                          ? AstroVedaTheme.celestialGold
                          : scheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Vedic Lagna Kundli · ${widget.chart.ascendantSign}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('North Indian')),
                    ButtonSegment(value: true, label: Text('South Indian')),
                  ],
                  selected: {_southIndian},
                  onSelectionChanged: (v) =>
                      setState(() => _southIndian = v.first),
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: 360, maxHeight: 360),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: CustomPaint(
                    painter: _southIndian
                        ? _SouthIndianKundliPainter(
                            signPlanets: widget.chart.signPlanets,
                            ascendantSign: widget.chart.ascendantSign,
                            lineColor: lineColor,
                            fillColor: isDark
                                ? const Color(0xFF0B0F26)
                                : const Color(0xFFFFFBEB),
                            textColor: scheme.onSurface,
                            labelColor: lineColor,
                          )
                        : _NorthIndianKundliPainter(
                            housePlanets: widget.chart.housePlanets,
                            ascSignNum: widget.chart.ascendantSignNumber,
                            lineColor: lineColor,
                            fillColor: isDark
                                ? const Color(0xFF0B0F26)
                                : const Color(0xFFFFFBEB),
                            textColor: scheme.onSurface,
                            signNumColor: lineColor,
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _southIndian
                    ? 'Fixed Rashi signs (Aries top-second → clockwise) · (R) = Retrograde'
                    : 'House 1 top diamond shows Sign #${widget.chart.ascendantSignNumber} (${widget.chart.ascendantSign}) · (R) = Retrograde',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NorthIndianKundliPainter extends CustomPainter {
  _NorthIndianKundliPainter({
    required this.housePlanets,
    required this.ascSignNum,
    required this.lineColor,
    required this.fillColor,
    required this.textColor,
    required this.signNumColor,
  });

  final Map<int, List<String>> housePlanets;
  final int ascSignNum;
  final Color lineColor;
  final Color fillColor;
  final Color textColor;
  final Color signNumColor;

  static const Map<int, Offset> _centers = {
    1: Offset(0.50, 0.25),
    2: Offset(0.25, 0.11),
    3: Offset(0.11, 0.25),
    4: Offset(0.25, 0.50),
    5: Offset(0.11, 0.75),
    6: Offset(0.25, 0.89),
    7: Offset(0.50, 0.75),
    8: Offset(0.75, 0.89),
    9: Offset(0.89, 0.75),
    10: Offset(0.75, 0.50),
    11: Offset(0.89, 0.25),
    12: Offset(0.75, 0.11),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()..color = fillColor;
    final stroke = Paint()
      ..color = lineColor
      ..strokeWidth = 1.9
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      bgPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      stroke,
    );

    final w = size.width;
    final h = size.height;
    canvas.drawLine(Offset.zero, Offset(w, h), stroke);
    canvas.drawLine(Offset(w, 0), Offset(0, h), stroke);

    final diamond = Path()
      ..moveTo(w * 0.5, 0)
      ..lineTo(w, h * 0.5)
      ..lineTo(w * 0.5, h)
      ..lineTo(0, h * 0.5)
      ..close();
    canvas.drawPath(diamond, stroke);

    for (var house = 1; house <= 12; house++) {
      final norm = _centers[house]!;
      final center = Offset(norm.dx * w, norm.dy * h);
      final signNo = ((ascSignNum + house - 2) % 12) + 1;
      final planets = housePlanets[house] ?? const [];

      final numPainter = TextPainter(
        text: TextSpan(
          text: '$signNo',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: signNumColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      numPainter.paint(
        canvas,
        Offset(center.dx - numPainter.width / 2, center.dy - 17),
      );

      if (planets.isNotEmpty) {
        final pPainter = TextPainter(
          text: TextSpan(
            text: planets.join(' '),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
              height: 1.2,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLines: 3,
        )..layout(maxWidth: w * 0.22);
        pPainter.paint(
          canvas,
          Offset(center.dx - pPainter.width / 2, center.dy - 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NorthIndianKundliPainter old) =>
      old.housePlanets != housePlanets ||
      old.ascSignNum != ascSignNum ||
      old.lineColor != lineColor;
}

class _SouthIndianKundliPainter extends CustomPainter {
  _SouthIndianKundliPainter({
    required this.signPlanets,
    required this.ascendantSign,
    required this.lineColor,
    required this.fillColor,
    required this.textColor,
    required this.labelColor,
  });

  final Map<int, List<String>> signPlanets;
  final String ascendantSign;
  final Color lineColor;
  final Color fillColor;
  final Color textColor;
  final Color labelColor;

  /// Fixed South Indian Rashi grid cell `(col, row)` for signs 1..12.
  static const Map<int, (int, int, String)> _cells = {
    12: (0, 0, 'Pi'),
    1: (1, 0, 'Ar'),
    2: (2, 0, 'Ta'),
    3: (3, 0, 'Ge'),
    4: (3, 1, 'Ca'),
    5: (3, 2, 'Le'),
    6: (3, 3, 'Vi'),
    7: (2, 3, 'Li'),
    8: (1, 3, 'Sc'),
    9: (0, 3, 'Sg'),
    10: (0, 2, 'Cp'),
    11: (0, 1, 'Aq'),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()..color = fillColor;
    final stroke = Paint()
      ..color = lineColor
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      bgPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      stroke,
    );

    final cw = size.width / 4;
    final ch = size.height / 4;

    for (final entry in _cells.entries) {
      final (col, row, abbr) = entry.value;
      final cellRect = Rect.fromLTWH(col * cw, row * ch, cw, ch);
      canvas.drawRect(cellRect, stroke);

      final signPainter = TextPainter(
        text: TextSpan(
          text: abbr,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: labelColor.withValues(alpha: 0.8),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      signPainter.paint(canvas, Offset(cellRect.left + 6, cellRect.top + 5));

      final planets = signPlanets[entry.key] ?? const [];
      if (planets.isNotEmpty) {
        final pPainter = TextPainter(
          text: TextSpan(
            text: planets.join(' '),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: textColor,
              height: 1.25,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLines: 3,
        )..layout(maxWidth: cw - 10);
        pPainter.paint(
          canvas,
          Offset(
            cellRect.center.dx - pPainter.width / 2,
            cellRect.center.dy - pPainter.height / 2 + 5,
          ),
        );
      }
    }

    // Center sacred title box
    final centerTitle = TextPainter(
      text: TextSpan(
        text: 'Rashi Kundli\nLagna: $ascendantSign',
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          color: labelColor,
          height: 1.4,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: cw * 1.85);
    centerTitle.paint(
      canvas,
      Offset(
        size.width * 0.5 - centerTitle.width / 2,
        size.height * 0.5 - centerTitle.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _SouthIndianKundliPainter old) =>
      old.signPlanets != signPlanets || old.lineColor != lineColor;
}
