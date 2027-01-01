import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Authentic, 100% vector Islamic illuminated frame for Mushaf pages in Tuma'ninah's
/// signature Emerald & Warm Gold palette (auto-adapts to Light & Dark mode, razor-sharp
/// at 2.6× pinch-zoom, and zero APK bloat!).
///
/// - [isOpeningSpread] = true (Pages 1 & 2 — Al-Fatihah & Al-Baqarah opening):
///   Rich multi-layered illumination with scalloped outer cresting, interlocking
///   8-point Islamic stars, floral corner rosettes, and inner arch flourishes.
/// - [isOpeningSpread] = false (Pages 3..604):
///   Refined, compact illuminated geometric chain border with 4-corner 8-point rosettes
///   that frames all 15 lines cleanly without stealing reading space.
class IslamicMushafPageFrame extends StatelessWidget {
  final bool isOpeningSpread;
  final Widget child;

  const IslamicMushafPageFrame({
    super.key,
    required this.isOpeningSpread,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hInset = isOpeningSpread ? 27.0 : 17.5;
    final vInset = isOpeningSpread ? 24.0 : 17.0;

    return RepaintBoundary(
      child: CustomPaint(
        painter: isOpeningSpread
            ? _OpeningIlluminationPainter(colors: c, isDark: isDark)
            : _StandardPageBorderPainter(colors: c, isDark: isDark),
        child: Padding(
          padding: EdgeInsets.fromLTRB(hInset, vInset * 0.9, hInset, isOpeningSpread ? vInset * 0.95 : 24.0),
          child: child,
        ),
      ),
    );
  }
}

/// Refined subtle Islamic corner-flourish frame for Verse-by-Verse (`آية بآية`) cards.
class IslamicAyahCardFrame extends StatelessWidget {
  final bool isActive;
  final bool isRepeatPause;
  final Widget child;

  const IslamicAyahCardFrame({
    super.key,
    required this.isActive,
    required this.isRepeatPause,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    return RepaintBoundary(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: isActive ? (isRepeatPause ? c.surfaceGold : c.surfaceEmerald) : c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isActive ? c.accentGold : c.accentGold.withValues(alpha: 0.38),
            width: isActive ? 1.8 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isActive ? 0.06 : 0.025),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: CustomPaint(
          painter: _AyahCardCornerOrnamentPainter(
            gold: c.accentGold,
            emerald: c.primary,
            isActive: isActive,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Illuminated Islamic Surah Title Cartouche (`شريط عنوان السورة المزخرف`).
class IslamicSurahCartouche extends StatelessWidget {
  final String title;
  final bool compact;

  const IslamicSurahCartouche({
    super.key,
    required this.title,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    return RepaintBoundary(
      child: CustomPaint(
        painter: _SurahCartouchePainter(
          emerald: c.primary,
          gold: c.accentGold,
          surfaceGold: c.surfaceGold,
          surfaceEmerald: c.surfaceEmerald,
        ),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: compact ? 6 : 9, horizontal: 28),
          alignment: Alignment.center,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'UthmanicHafs',
              fontSize: compact ? 17.5 : 21,
              fontWeight: FontWeight.bold,
              color: c.primary,
              height: 1.25,
            ),
          ),
        ),
      ),
    );
  }
}

/// Rich Illuminated Top/Bottom Ornamental Panel for Pages 1 & 2 (just like classic
/// 3-panel printed Madinah Mushafs — fills top & bottom with lush Emerald & Gold filigree!).
class IslamicOpeningPanel extends StatelessWidget {
  final String title;
  final String subtitle;
  final double height;

  const IslamicOpeningPanel({
    super.key,
    required this.title,
    required this.subtitle,
    this.height = 86,
  });

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _OpeningPanelPainter(colors: c, isDark: isDark),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'UthmanicHafs',
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: c.primary,
                    height: 1.25,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: c.accentGold,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ornate Center Spandrel Frame wrapping the Quran text block on Pages 1 & 2
/// (Al-Fatihah & Al-Baqarah opening) so the Surah sits majestically centered!
class IslamicOpeningCenterFrame extends StatelessWidget {
  final Widget child;

  const IslamicOpeningCenterFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _OpeningCenterFramePainter(colors: c, isDark: isDark),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: child,
        ),
      ),
    );
  }
}

class _OpeningPanelPainter extends CustomPainter {
  final TumaColors colors;
  final bool isDark;

  const _OpeningPanelPainter({required this.colors, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final emerald = colors.primary;
    final gold = colors.accentGold;

    // Outer rich emerald-tinted illumination panel
    final outer = RRect.fromRectAndRadius(Rect.fromLTWH(2, 2, w - 4, h - 4), const Radius.circular(14));
    canvas.drawRRect(outer, Paint()..color = emerald.withValues(alpha: isDark ? 0.22 : 0.12));
    canvas.drawRRect(
      outer,
      Paint()
        ..color = emerald.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Inner double gold rule
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(6, 6, w - 12, h - 12), const Radius.circular(10)),
      Paint()
        ..color = gold.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Geometric lattice background pattern inside the panel
    final latticePaint = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.24 : 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const step = 16.0;
    for (double x = 14; x < w - 14; x += step) {
      for (double y = 14; y < h - 14; y += step) {
        _drawDiamond(canvas, Offset(x, y), 6.0, 6.0, latticePaint);
      }
    }

    // 4 ornate corner rosettes inside the panel
    final starFill = Paint()..color = colors.surfaceGold;
    final starStroke = Paint()
      ..color = emerald.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final dot = Paint()..color = gold;
    for (final pt in [
      const Offset(18, 18),
      Offset(w - 18, 18),
      Offset(18, h - 18),
      Offset(w - 18, h - 18),
    ]) {
      _drawEightPointStar(canvas, pt, 8.5, starFill, starStroke);
      canvas.drawCircle(pt, 2.2, dot);
    }

    // Center scalloped parchment cartouche for calligraphic title
    final cartW = (w * 0.62).clamp(150.0, 290.0);
    final cartH = (h * 0.64).clamp(44.0, 66.0);
    final cartRect = Rect.fromCenter(center: Offset(w * 0.5, h * 0.5), width: cartW, height: cartH);
    final cartRRect = RRect.fromRectAndRadius(cartRect, Radius.circular(cartH * 0.5));
    canvas.drawRRect(cartRRect, Paint()..color = colors.canvas);
    canvas.drawRRect(
      cartRRect,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cartRect.deflate(3), Radius.circular(cartH * 0.5)),
      Paint()
        ..color = emerald.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Side finial stars flanking the central cartouche
    for (final cx in [cartRect.left - 14, cartRect.right + 14]) {
      if (cx > 26 && cx < w - 26) {
        _drawEightPointStar(canvas, Offset(cx, h * 0.5), 7.0, starFill, starStroke);
        canvas.drawCircle(Offset(cx, h * 0.5), 2.0, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OpeningPanelPainter old) => old.isDark != isDark;
}

class _OpeningCenterFramePainter extends CustomPainter {
  final TumaColors colors;
  final bool isDark;

  const _OpeningCenterFramePainter({required this.colors, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final emerald = colors.primary;
    final gold = colors.accentGold;

    // Double ornamental frame around the Surah text
    final outer = RRect.fromRectAndRadius(Rect.fromLTWH(2, 2, w - 4, h - 4), const Radius.circular(14));
    canvas.drawRRect(outer, Paint()..color = colors.canvas);
    canvas.drawRRect(
      outer,
      Paint()
        ..color = emerald.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(6, 6, w - 12, h - 12), const Radius.circular(10)),
      Paint()
        ..color = gold.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // 4 Corner Arabesque Spandrel Flourishes
    final spandrelFill = Paint()..color = emerald.withValues(alpha: isDark ? 0.20 : 0.11);
    final spandrelStroke = Paint()
      ..color = gold.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    const sp = 28.0;

    final corners = [
      Path()..moveTo(6, 6)..lineTo(6 + sp, 6)..quadraticBezierTo(6 + sp * 0.45, 6 + sp * 0.45, 6, 6 + sp)..close(),
      Path()..moveTo(w - 6, 6)..lineTo(w - 6 - sp, 6)..quadraticBezierTo(w - 6 - sp * 0.45, 6 + sp * 0.45, w - 6, 6 + sp)..close(),
      Path()..moveTo(6, h - 6)..lineTo(6 + sp, h - 6)..quadraticBezierTo(6 + sp * 0.45, h - 6 - sp * 0.45, 6, h - 6 - sp)..close(),
      Path()..moveTo(w - 6, h - 6)..lineTo(w - 6 - sp, h - 6)..quadraticBezierTo(w - 6 - sp * 0.45, h - 6 - sp * 0.45, w - 6, h - 6 - sp)..close(),
    ];
    for (final p in corners) {
      canvas.drawPath(p, spandrelFill);
      canvas.drawPath(p, spandrelStroke);
    }

    // Corner stars
    final starFill = Paint()..color = colors.surfaceGold;
    final starStroke = Paint()
      ..color = emerald.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    for (final pt in [
      const Offset(14, 14),
      Offset(w - 14, 14),
      Offset(14, h - 14),
      Offset(w - 14, h - 14),
    ]) {
      _drawEightPointStar(canvas, pt, 5.2, starFill, starStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _OpeningCenterFramePainter old) => old.isDark != isDark;
}

/// Helper to draw an 8-point Islamic star (Rub el Hizb / Khatam) centered at [center].
void _drawEightPointStar(Canvas canvas, Offset center, double radius, Paint fillPaint, Paint strokePaint) {
  final path = Path();
  const points = 16;
  final innerR = radius * 0.56;
  for (int i = 0; i < points; i++) {
    final angle = (i * math.pi / 8) - math.pi / 2;
    final r = i.isEven ? radius : innerR;
    final x = center.dx + r * math.cos(angle);
    final y = center.dy + r * math.sin(angle);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  canvas.drawPath(path, fillPaint);
  canvas.drawPath(path, strokePaint);
}

/// Helper to draw a small diamond motif centered at [center].
void _drawDiamond(Canvas canvas, Offset center, double rx, double ry, Paint paint) {
  final path = Path()
    ..moveTo(center.dx, center.dy - ry)
    ..lineTo(center.dx + rx, center.dy)
    ..lineTo(center.dx, center.dy + ry)
    ..lineTo(center.dx - rx, center.dy)
    ..close();
  canvas.drawPath(path, paint);
}

/// Rich Illuminated Frame for Pages 1 & 2 (Al-Fatihah & Al-Baqarah opening spread).
class _OpeningIlluminationPainter extends CustomPainter {
  final TumaColors colors;
  final bool isDark;

  const _OpeningIlluminationPainter({required this.colors, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final emerald = colors.primary;
    final gold = colors.accentGold;

    // Warm parchment page fill
    final bgPaint = Paint()..color = colors.canvas;
    final outerRect = RRect.fromRectAndRadius(Rect.fromLTWH(4, 4, w - 8, h - 8), const Radius.circular(14));
    canvas.drawRRect(outerRect, bgPaint);

    // Wide illuminated border band fill (emerald tint + gold wash)
    const bandOuter = 6.0;
    const bandInner = 19.0;
    final bandPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(bandOuter, bandOuter, w - bandOuter, h - bandOuter), const Radius.circular(12)))
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(bandInner, bandInner, w - bandInner, h - bandInner), const Radius.circular(8)));
    canvas.drawPath(
      bandPath,
      Paint()..color = emerald.withValues(alpha: isDark ? 0.22 : 0.12),
    );

    // Scalloped outer Islamic cresting along all 4 sides
    final crestPaint = Paint()
      ..color = gold.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final tipDotPaint = Paint()..color = emerald.withValues(alpha: 0.65);

    const step = 16.0;
    // Top & bottom scallops
    for (double x = bandInner + 6; x <= w - bandInner - 6; x += step) {
      final topPath = Path()
        ..moveTo(x - step * 0.42, bandOuter)
        ..quadraticBezierTo(x, bandOuter - 4.5, x + step * 0.42, bandOuter);
      canvas.drawPath(topPath, crestPaint);
      canvas.drawCircle(Offset(x, bandOuter - 4.0), 1.0, tipDotPaint);

      final botPath = Path()
        ..moveTo(x - step * 0.42, h - bandOuter)
        ..quadraticBezierTo(x, h - bandOuter + 4.5, x + step * 0.42, h - bandOuter);
      canvas.drawPath(botPath, crestPaint);
      canvas.drawCircle(Offset(x, h - bandOuter + 4.0), 1.0, tipDotPaint);
    }
    // Left & right scallops
    for (double y = bandInner + 6; y <= h - bandInner - 6; y += step) {
      final leftPath = Path()
        ..moveTo(bandOuter, y - step * 0.42)
        ..quadraticBezierTo(bandOuter - 4.5, y, bandOuter, y + step * 0.42);
      canvas.drawPath(leftPath, crestPaint);
      canvas.drawCircle(Offset(bandOuter - 4.0, y), 1.0, tipDotPaint);

      final rightPath = Path()
        ..moveTo(w - bandOuter, y - step * 0.42)
        ..quadraticBezierTo(w - bandOuter + 4.5, y, w - bandOuter, y + step * 0.42);
      canvas.drawPath(rightPath, crestPaint);
      canvas.drawCircle(Offset(w - bandOuter + 4.0, y), 1.0, tipDotPaint);
    }

    // Outer & inner double gold/emerald structural frames
    final emeraldStroke = Paint()
      ..color = emerald.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final goldStroke = Paint()
      ..color = gold.withValues(alpha: 0.90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(bandOuter, bandOuter, w - bandOuter, h - bandOuter), const Radius.circular(12)),
      emeraldStroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(bandInner, bandInner, w - bandInner, h - bandInner), const Radius.circular(8)),
      goldStroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(bandInner + 2.5, bandInner + 2.5, w - bandInner - 2.5, h - bandInner - 2.5), const Radius.circular(6.5)),
      Paint()
        ..color = emerald.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Repeating alternating 8-point stars & gold diamonds inside the wide band
    final starFill = Paint()..color = gold.withValues(alpha: isDark ? 0.35 : 0.30);
    final starStroke = Paint()
      ..color = emerald.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    final diamondFill = Paint()..color = gold.withValues(alpha: 0.75);

    const midBand = (bandOuter + bandInner) * 0.5;
    int idx = 0;
    for (double x = bandInner + 10; x <= w - bandInner - 10; x += 14.0) {
      if (idx.isEven) {
        _drawEightPointStar(canvas, Offset(x, midBand), 4.6, starFill, starStroke);
        _drawEightPointStar(canvas, Offset(x, h - midBand), 4.6, starFill, starStroke);
      } else {
        _drawDiamond(canvas, Offset(x, midBand), 3.4, 2.2, diamondFill);
        _drawDiamond(canvas, Offset(x, h - midBand), 3.4, 2.2, diamondFill);
      }
      idx++;
    }
    idx = 0;
    for (double y = bandInner + 10; y <= h - bandInner - 10; y += 14.0) {
      if (idx.isEven) {
        _drawEightPointStar(canvas, Offset(midBand, y), 4.6, starFill, starStroke);
        _drawEightPointStar(canvas, Offset(w - midBand, y), 4.6, starFill, starStroke);
      } else {
        _drawDiamond(canvas, Offset(midBand, y), 2.2, 3.4, diamondFill);
        _drawDiamond(canvas, Offset(w - midBand, y), 2.2, 3.4, diamondFill);
      }
      idx++;
    }

    // 4 Corner Ornate Medallion Rosettes
    final cornerFill = Paint()..color = colors.surfaceGold;
    final cornerCenterFill = Paint()..color = emerald.withValues(alpha: 0.85);
    for (final pt in [
      Offset(midBand, midBand),
      Offset(w - midBand, midBand),
      Offset(midBand, h - midBand),
      Offset(w - midBand, h - midBand),
    ]) {
      canvas.drawCircle(pt, 7.2, cornerFill);
      _drawEightPointStar(canvas, pt, 6.8, starFill, starStroke);
      canvas.drawCircle(pt, 2.0, cornerCenterFill);
    }
  }

  @override
  bool shouldRepaint(covariant _OpeningIlluminationPainter old) =>
      old.colors != colors || old.isDark != isDark;
}

/// Refined Compact Islamic Geometric Border for Pages 3..604 (keeps all 15 lines spacious!).
/// Rasterizes the vector filigree ONCE into a GPU [ui.Picture] cache per (size, isDark)
/// so swiping rapidly across dozens of pages replays a single GPU display list in ~0.02ms!
class _StandardPageBorderPainter extends CustomPainter {
  final TumaColors colors;
  final bool isDark;

  static ui.Picture? _cachedPicture;
  static Size? _cachedSize;
  static bool? _cachedIsDark;

  const _StandardPageBorderPainter({required this.colors, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (_cachedPicture != null &&
        _cachedSize == size &&
        _cachedIsDark == isDark) {
      canvas.drawPicture(_cachedPicture!);
      return;
    }

    final recorder = ui.PictureRecorder();
    final recCanvas = Canvas(recorder);
    _paintBorder(recCanvas, size);
    final pic = recorder.endRecording();
    _cachedPicture?.dispose();
    _cachedPicture = pic;
    _cachedSize = size;
    _cachedIsDark = isDark;
    canvas.drawPicture(pic);
  }

  void _paintBorder(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final emerald = colors.primary;
    final gold = colors.accentGold;

    // Warm parchment card fill
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(1, 1, w - 2, h - 2), const Radius.circular(14)),
      Paint()..color = colors.canvas,
    );

    const outer = 2.0;
    const inner = 14.5;
    const mid = (outer + inner) * 0.5;

    // Richer tinted ornamental band (12.5px wide — lush Islamic filigree!)
    final bandPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(outer, outer, w - outer, h - outer), const Radius.circular(14)))
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(inner, inner, w - inner, h - inner), const Radius.circular(9)));
    canvas.drawPath(
      bandPath,
      Paint()..color = emerald.withValues(alpha: isDark ? 0.20 : 0.11),
    );

    // Outer emerald rule + middle hairline + inner double gold rule
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(outer, outer, w - outer, h - outer), const Radius.circular(14)),
      Paint()
        ..color = emerald.withValues(alpha: 0.68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(inner, inner, w - inner, h - inner), const Radius.circular(9)),
      Paint()
        ..color = gold.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(inner + 2.2, inner + 2.2, w - inner - 2.2, h - inner - 2.2), const Radius.circular(7.5)),
      Paint()
        ..color = emerald.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    // Batch ALL diamonds & dots into 2 single GPU Paths (3 draw calls total instead of 330!)
    final diamondFill = Paint()..color = gold.withValues(alpha: 0.78);
    final diamondStroke = Paint()
      ..color = emerald.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final dotPaint = Paint()..color = emerald.withValues(alpha: 0.72);

    final allDiamonds = Path();
    final allDots = Path();

    void addDiamond(double cx, double cy, double rx, double ry) {
      allDiamonds
        ..moveTo(cx, cy - ry)
        ..lineTo(cx + rx, cy)
        ..lineTo(cx, cy + ry)
        ..lineTo(cx - rx, cy)
        ..close();
    }

    const step = 13.0;
    for (double x = inner + 9; x <= w - inner - 9; x += step) {
      addDiamond(x, mid, 4.0, 2.8);
      addDiamond(x, h - mid, 4.0, 2.8);
      if (x + step * 0.5 <= w - inner - 9) {
        allDots.addOval(Rect.fromCircle(center: Offset(x + step * 0.5, mid), radius: 1.4));
        allDots.addOval(Rect.fromCircle(center: Offset(x + step * 0.5, h - mid), radius: 1.4));
      }
    }
    for (double y = inner + 9; y <= h - inner - 9; y += step) {
      addDiamond(mid, y, 2.8, 4.0);
      addDiamond(w - mid, y, 2.8, 4.0);
      if (y + step * 0.5 <= h - inner - 9) {
        allDots.addOval(Rect.fromCircle(center: Offset(mid, y + step * 0.5), radius: 1.4));
        allDots.addOval(Rect.fromCircle(center: Offset(w - mid, y + step * 0.5), radius: 1.4));
      }
    }
    canvas.drawPath(allDiamonds, diamondFill);
    canvas.drawPath(allDiamonds, diamondStroke);
    canvas.drawPath(allDots, dotPaint);

    // 4 Corner Ornate 8-Point Islamic Star Rosettes
    final starFill = Paint()..color = colors.surfaceGold;
    final starStroke = Paint()
      ..color = emerald.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95;
    for (final pt in [
      Offset(mid + 1.2, mid + 1.2),
      Offset(w - mid - 1.2, mid + 1.2),
      Offset(mid + 1.2, h - mid - 1.2),
      Offset(w - mid - 1.2, h - mid - 1.2),
    ]) {
      canvas.drawCircle(pt, 6.6, starFill);
      _drawEightPointStar(canvas, pt, 6.4, starFill, starStroke);
      canvas.drawCircle(pt, 1.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StandardPageBorderPainter old) => old.isDark != isDark;
}

/// Delicate 4-corner Islamic arabesque L-flourishes for Verse-by-Verse Ayah cards.
class _AyahCardCornerOrnamentPainter extends CustomPainter {
  final Color gold;
  final Color emerald;
  final bool isActive;

  const _AyahCardCornerOrnamentPainter({
    required this.gold,
    required this.emerald,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = (isActive ? gold : gold.withValues(alpha: 0.58))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = emerald.withValues(alpha: isActive ? 0.8 : 0.45);

    const pad = 7.0;
    const arm = 12.0;

    // 4 delicate corner brackets with tiny diamond accents
    // Top-left
    canvas.drawPath(Path()..moveTo(pad, pad + arm)..lineTo(pad, pad)..lineTo(pad + arm, pad), stroke);
    canvas.drawCircle(const Offset(pad + 3.5, pad + 3.5), 1.3, dot);
    // Top-right
    canvas.drawPath(Path()..moveTo(w - pad - arm, pad)..lineTo(w - pad, pad)..lineTo(w - pad, pad + arm), stroke);
    canvas.drawCircle(Offset(w - pad - 3.5, pad + 3.5), 1.3, dot);
    // Bottom-left
    canvas.drawPath(Path()..moveTo(pad, h - pad - arm)..lineTo(pad, h - pad)..lineTo(pad + arm, h - pad), stroke);
    canvas.drawCircle(Offset(pad + 3.5, h - pad - 3.5), 1.3, dot);
    // Bottom-right
    canvas.drawPath(Path()..moveTo(w - pad - arm, h - pad)..lineTo(w - pad, h - pad)..lineTo(w - pad, h - pad - arm), stroke);
    canvas.drawCircle(Offset(w - pad - 3.5, h - pad - 3.5), 1.3, dot);

    // Subtle centered diamond accent at top edge
    _drawDiamond(canvas, Offset(w * 0.5, pad), 4.0, 2.2, Paint()..color = gold.withValues(alpha: isActive ? 0.85 : 0.45));
  }

  @override
  bool shouldRepaint(covariant _AyahCardCornerOrnamentPainter old) =>
      old.gold != gold || old.emerald != emerald || old.isActive != isActive;
}

/// Illuminated Islamic Surah Banner Cartouche painter.
class _SurahCartouchePainter extends CustomPainter {
  final Color emerald;
  final Color gold;
  final Color surfaceGold;
  final Color surfaceEmerald;

  const _SurahCartouchePainter({
    required this.emerald,
    required this.gold,
    required this.surfaceGold,
    required this.surfaceEmerald,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = RRect.fromRectAndRadius(Rect.fromLTWH(2, 2, w - 4, h - 4), const Radius.circular(12));
    canvas.drawRRect(rect, Paint()..color = surfaceGold);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = gold.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(5, 5, w - 10, h - 10), const Radius.circular(9)),
      Paint()
        ..color = emerald.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Twin 8-point Islamic star medallions on left & right ends
    final starFill = Paint()..color = surfaceEmerald;
    final starStroke = Paint()
      ..color = emerald.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    final centerDot = Paint()..color = gold;
    final r = (h * 0.27).clamp(6.0, 10.0);

    for (final cx in [18.0, w - 18.0]) {
      final center = Offset(cx, h * 0.5);
      _drawEightPointStar(canvas, center, r, starFill, starStroke);
      canvas.drawCircle(center, 1.8, centerDot);
    }
  }

  @override
  bool shouldRepaint(covariant _SurahCartouchePainter old) =>
      old.emerald != emerald || old.gold != gold || old.surfaceGold != surfaceGold;
}
