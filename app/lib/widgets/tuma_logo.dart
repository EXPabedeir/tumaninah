import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Approved Tuma'ninah Logo — Concept 3 ("القوس والهالة الهادئة")
/// Supports static rendering and calm 3.2s breathing animation (respecting prefers-reduced-motion).
class TumaLogo extends StatefulWidget {
  final double size;
  final bool animate;
  final Color? bookColor;
  final Color? haloColor;

  const TumaLogo({
    super.key,
    this.size = 64,
    this.animate = false,
    this.bookColor,
    this.haloColor,
  });

  @override
  State<TumaLogo> createState() => _TumaLogoState();
}

class _TumaLogoState extends State<TumaLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant TumaLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final book = widget.bookColor ?? c.primary;
    final halo = widget.haloColor ?? c.accentGold;

    if (!widget.animate || reducedMotion) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _TumaLogoPainter(bookColor: book, haloColor: halo, haloOpacity: 1.0, dotScale: 1.0),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final t = Curves.easeInOutSine.transform(_controller.value);
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _TumaLogoPainter(
              bookColor: book,
              haloColor: halo,
              haloOpacity: 0.35 + (0.65 * t),
              dotScale: 0.85 + (0.33 * t),
            ),
          ),
        );
      },
    );
  }
}

class _TumaLogoPainter extends CustomPainter {
  final Color bookColor;
  final Color haloColor;
  final double haloOpacity;
  final double dotScale;

  _TumaLogoPainter({
    required this.bookColor,
    required this.haloColor,
    required this.haloOpacity,
    required this.dotScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;

    // 1. Calm Golden Halo Arc
    final arcPaint = Paint()
      ..color = haloColor.withValues(alpha: haloOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5 * s
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromCircle(center: Offset(32 * s, 32 * s), radius: 16 * s);
    canvas.drawArc(arcRect, 3.14159, 3.14159, false, arcPaint);

    // 2. Central Light Dot (breathes gently)
    final dotPaint = Paint()
      ..color = haloColor.withValues(alpha: haloOpacity)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(32 * s, 29 * s), 4.5 * dotScale * s, dotPaint);

    // 3. Steady Open Book Base
    final bookPaint = Paint()
      ..color = bookColor
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(11 * s, 35 * s)
      ..quadraticBezierTo(11 * s, 32 * s, 14 * s, 32 * s)
      ..lineTo(25 * s, 32 * s)
      ..quadraticBezierTo(30 * s, 32 * s, 32 * s, 36.8 * s)
      ..quadraticBezierTo(34 * s, 32 * s, 39 * s, 32 * s)
      ..lineTo(50 * s, 32 * s)
      ..quadraticBezierTo(53 * s, 32 * s, 53 * s, 35 * s)
      ..lineTo(53 * s, 46 * s)
      ..quadraticBezierTo(53 * s, 49 * s, 50 * s, 49 * s)
      ..lineTo(38 * s, 49 * s)
      ..quadraticBezierTo(34 * s, 49 * s, 32 * s, 52.5 * s)
      ..quadraticBezierTo(30 * s, 49 * s, 26 * s, 49 * s)
      ..lineTo(14 * s, 49 * s)
      ..quadraticBezierTo(11 * s, 49 * s, 11 * s, 46 * s)
      ..close();

    canvas.drawPath(path, bookPaint);
  }

  @override
  bool shouldRepaint(covariant _TumaLogoPainter oldDelegate) =>
      oldDelegate.haloOpacity != haloOpacity ||
      oldDelegate.dotScale != dotScale ||
      oldDelegate.bookColor != bookColor;
}
