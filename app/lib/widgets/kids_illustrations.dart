import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Playful, crisp, vector-illustrated Kids Mode companion character (boy with kufi cap
/// or girl with soft hijab & golden star pin) holding an open glowing Mushaf surrounded
/// by twinkling stars & crescent moon. Zero asset bloat and razor-sharp at any DPI!
class KidsHeroIllustration extends StatelessWidget {
  final bool isBoy;
  final double size;

  const KidsHeroIllustration({
    super.key,
    required this.isBoy,
    this.size = 104,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _KidsHeroPainter(isBoy: isBoy),
      ),
    );
  }
}

class _KidsHeroPainter extends CustomPainter {
  final bool isBoy;
  _KidsHeroPainter({required this.isBoy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // 1. Soft glowing circular halo backdrop
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFE599).withValues(alpha: 0.45),
          const Color(0xFF1F5642).withValues(alpha: 0.08),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.5), radius: w * 0.48));
    canvas.drawCircle(Offset(cx, h * 0.5), w * 0.47, haloPaint);

    // 2. Decorative golden crescent moon (top-left) & twinkling stars
    _drawCrescent(canvas, Offset(w * 0.17, h * 0.21), w * 0.085, const Color(0xFFE0B454));
    _drawStar(canvas, Offset(w * 0.84, h * 0.22), w * 0.065, const Color(0xFFE8B948));
    _drawStar(canvas, Offset(w * 0.88, h * 0.44), w * 0.04, const Color(0xFFF3CF74));
    _drawStar(canvas, Offset(w * 0.14, h * 0.45), w * 0.042, const Color(0xFFF3CF74));

    // 3. Shoulders / Tunic (Warm cream / soft sage)
    final tunicPaint = Paint()..color = isBoy ? const Color(0xFF2B6B53) : const Color(0xFF3E8368);
    final tunicRect = RRect.fromRectAndCorners(
      Rect.fromCenter(center: Offset(cx, h * 0.78), width: w * 0.54, height: h * 0.30),
      topLeft: Radius.circular(w * 0.22),
      topRight: Radius.circular(w * 0.22),
      bottomLeft: Radius.circular(w * 0.10),
      bottomRight: Radius.circular(w * 0.10),
    );
    canvas.drawRRect(tunicRect, tunicPaint);

    // 4. Girl's outer hijab wrap behind head
    if (!isBoy) {
      final hijabBack = Paint()..color = const Color(0xFF28664F);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.48), width: w * 0.52, height: h * 0.52),
        hijabBack,
      );
    }

    // 5. Face (Warm friendly skin tone)
    final skinPaint = Paint()..color = const Color(0xFFF7D1B2);
    canvas.drawCircle(Offset(cx, h * 0.46), w * 0.19, skinPaint);

    // Cute rosy cheeks
    final cheekPaint = Paint()..color = const Color(0xFFF29C9C).withValues(alpha: 0.42);
    canvas.drawCircle(Offset(cx - w * 0.10, h * 0.50), w * 0.036, cheekPaint);
    canvas.drawCircle(Offset(cx + w * 0.10, h * 0.50), w * 0.036, cheekPaint);

    // Happy sparkling eyes
    final eyePaint = Paint()..color = const Color(0xFF23322C);
    canvas.drawCircle(Offset(cx - w * 0.065, h * 0.45), w * 0.023, eyePaint);
    canvas.drawCircle(Offset(cx + w * 0.065, h * 0.45), w * 0.023, eyePaint);
    final glint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx - w * 0.058, h * 0.442), w * 0.009, glint);
    canvas.drawCircle(Offset(cx + w * 0.072, h * 0.442), w * 0.009, glint);

    // Cheerful smile
    final smilePaint = Paint()
      ..color = const Color(0xFF8C4A32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.024
      ..strokeCap = StrokeCap.round;
    final smileRect = Rect.fromCenter(center: Offset(cx, h * 0.505), width: w * 0.13, height: h * 0.08);
    canvas.drawArc(smileRect, 0.2, math.pi - 0.4, false, smilePaint);

    // 6. Headwear: Boy's Kufi cap OR Girl's Hijab frame + golden star pin
    if (isBoy) {
      // Hair peek
      final hairPaint = Paint()..color = const Color(0xFF3A2A20);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, h * 0.45), radius: w * 0.195),
        math.pi * 1.05,
        math.pi * 0.90,
        true,
        hairPaint,
      );
      // Cute Emerald Kufi Cap with Gold trim
      final kufiPaint = Paint()..color = const Color(0xFF1F5642);
      final kufiRect = RRect.fromRectAndCorners(
        Rect.fromCenter(center: Offset(cx, h * 0.31), width: w * 0.35, height: h * 0.14),
        topLeft: Radius.circular(w * 0.14),
        topRight: Radius.circular(w * 0.14),
        bottomLeft: Radius.circular(w * 0.04),
        bottomRight: Radius.circular(w * 0.04),
      );
      canvas.drawRRect(kufiRect, kufiPaint);
      final trimPaint = Paint()
        ..color = const Color(0xFFE2BE6B)
        ..strokeWidth = w * 0.024
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(cx - w * 0.155, h * 0.365), Offset(cx + w * 0.155, h * 0.365), trimPaint);
    } else {
      // Hijab top arc + little golden star pin
      final hijabTop = Paint()..color = const Color(0xFF1F5642);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, h * 0.46), radius: w * 0.22),
        math.pi * 1.02,
        math.pi * 0.96,
        false,
        hijabTop..style = PaintingStyle.stroke..strokeWidth = w * 0.075,
      );
      _drawStar(canvas, Offset(cx + w * 0.16, h * 0.37), w * 0.045, const Color(0xFFE8C164));
    }

    // 7. Open Glowing Mushaf held in front!
    final bookCenterY = h * 0.76;
    final leftPage = Path()
      ..moveTo(cx, bookCenterY - h * 0.07)
      ..quadraticBezierTo(cx - w * 0.14, bookCenterY - h * 0.11, cx - w * 0.24, bookCenterY - h * 0.05)
      ..lineTo(cx - w * 0.22, bookCenterY + h * 0.11)
      ..quadraticBezierTo(cx - w * 0.11, bookCenterY + h * 0.07, cx, bookCenterY + h * 0.11)
      ..close();
    final rightPage = Path()
      ..moveTo(cx, bookCenterY - h * 0.07)
      ..quadraticBezierTo(cx + w * 0.14, bookCenterY - h * 0.11, cx + w * 0.24, bookCenterY - h * 0.05)
      ..lineTo(cx + w * 0.22, bookCenterY + h * 0.11)
      ..quadraticBezierTo(cx + w * 0.11, bookCenterY + h * 0.07, cx, bookCenterY + h * 0.11)
      ..close();

    final coverPaint = Paint()
      ..color = const Color(0xFFC4A46B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeJoin = StrokeJoin.round;
    final pageFill = Paint()..color = const Color(0xFFFFFDF8);

    canvas.drawPath(leftPage, pageFill);
    canvas.drawPath(rightPage, pageFill);
    canvas.drawPath(leftPage, coverPaint);
    canvas.drawPath(rightPage, coverPaint);

    // Subtle lines on pages
    final linePaint = Paint()
      ..color = const Color(0xFF1F5642).withValues(alpha: 0.35)
      ..strokeWidth = w * 0.015
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 3; i++) {
      final ly = bookCenterY - h * 0.02 + i * h * 0.036;
      canvas.drawLine(Offset(cx - w * 0.17, ly), Offset(cx - w * 0.05, ly), linePaint);
      canvas.drawLine(Offset(cx + w * 0.05, ly), Offset(cx + w * 0.17, ly), linePaint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final r = i.isEven ? radius : radius * 0.42;
      final angle = (i * math.pi / 4) - math.pi / 2;
      final pt = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawCrescent(Canvas canvas, Offset center, double r, Color color) {
    final outer = Path()..addOval(Rect.fromCircle(center: center, radius: r));
    final inner = Path()..addOval(Rect.fromCircle(center: Offset(center.dx + r * 0.42, center.dy - r * 0.15), radius: r * 0.85));
    final crescent = Path.combine(PathOperation.difference, outer, inner);
    canvas.drawPath(crescent, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _KidsHeroPainter old) => old.isBoy != isBoy;
}

/// Cute golden Islamic lantern + sparkles badge for Kids Daily Wird & Adhkar cards.
class KidsLanternBadge extends StatelessWidget {
  final double size;
  const KidsLanternBadge({super.key, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LanternPainter()),
    );
  }
}

class _LanternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final bg = Paint()..color = const Color(0xFFFFF3D1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(w * 0.3)),
      bg,
    );

    final gold = Paint()..color = const Color(0xFFC4943D);
    final glow = Paint()..color = const Color(0xFFFFD86B);

    // Top ring & dome
    canvas.drawCircle(Offset(cx, h * 0.19), w * 0.06, gold..style = PaintingStyle.stroke..strokeWidth = 2);
    gold.style = PaintingStyle.fill;
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, h * 0.34), width: w * 0.34, height: h * 0.18), math.pi, math.pi, true, gold);

    // Glowing lantern body
    final body = Path()
      ..moveTo(cx - w * 0.16, h * 0.34)
      ..lineTo(cx + w * 0.16, h * 0.34)
      ..lineTo(cx + w * 0.21, h * 0.68)
      ..lineTo(cx - w * 0.21, h * 0.68)
      ..close();
    canvas.drawPath(body, glow);
    canvas.drawPath(body, Paint()..color = const Color(0xFF1F5642)..style = PaintingStyle.stroke..strokeWidth = 2);

    // Base
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, h * 0.75), width: w * 0.36, height: h * 0.09), const Radius.circular(4)),
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
