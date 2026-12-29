import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Calm staggered fade + subtle upward slide entrance.
/// Automatically skips motion when the user enables `prefers-reduced-motion`.
class TumaFadeSlide extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;

  const TumaFadeSlide({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 14,
  });

  @override
  State<TumaFadeSlide> createState() => _TumaFadeSlideState();
}

class _TumaFadeSlideState extends State<TumaFadeSlide> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: Offset(0, widget.offsetY / 100), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    if (widget.delayMs == 0) {
      _ctrl.forward();
    } else {
      Future.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Tactile luxury pressable wrapper with gentle spring scale-down and optional haptic.
class TumaPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const TumaPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.haptic = true,
  });

  @override
  State<TumaPressable> createState() => _TumaPressableState();
}

class _TumaPressableState extends State<TumaPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              setState(() => _pressed = false);
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: (_pressed && !reduced) ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Calm breathing aura ring for active recitation / Dhikr counter.
class TumaBreathingRing extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final bool active;
  final double padding;

  const TumaBreathingRing({
    super.key,
    required this.child,
    required this.glowColor,
    this.active = true,
    this.padding = 14,
  });

  @override
  State<TumaBreathingRing> createState() => _TumaBreathingRingState();
}

class _TumaBreathingRingState extends State<TumaBreathingRing> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
    if (widget.active) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant TumaBreathingRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.active && _ctrl.isAnimating) {
      _ctrl.stop();
      _ctrl.value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.active || reduced) {
      return Container(
        padding: EdgeInsets.all(widget.padding),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.glowColor.withValues(alpha: 0.14),
        ),
        child: widget.child,
      );
    }
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final t = Curves.easeInOutSine.transform(_ctrl.value);
        return Container(
          padding: EdgeInsets.all(widget.padding),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.glowColor.withValues(alpha: 0.10 + (0.14 * t)),
            boxShadow: [
              BoxShadow(
                color: widget.glowColor.withValues(alpha: 0.12 + (0.18 * t)),
                blurRadius: 18 + (16 * t),
                spreadRadius: 2 + (5 * t),
              ),
            ],
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Smooth rolling number display for Adhkar counter and Kids stars.
class TumaAnimatedCounter extends StatelessWidget {
  final String text;
  final TextStyle style;

  const TumaAnimatedCounter({super.key, required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Text(text, style: style);
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.86, end: 1.0).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutBack)),
            child: child,
          ),
        );
      },
      child: Text(text, key: ValueKey(text), style: style),
    );
  }
}

/// Subtle celebratory golden star burst overlay for Kids & Adhkar completion.
class TumaStarBurst extends StatefulWidget {
  final bool trigger;
  final Color color;

  const TumaStarBurst({super.key, required this.trigger, required this.color});

  @override
  State<TumaStarBurst> createState() => _TumaStarBurstState();
}

class _TumaStarBurstState extends State<TumaStarBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  }

  @override
  void didUpdateWidget(covariant TumaStarBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) {
          if (_ctrl.value == 0 || _ctrl.value == 1) return const SizedBox.shrink();
          return CustomPaint(
            size: const Size(260, 260),
            painter: _StarBurstPainter(progress: _ctrl.value, color: widget.color),
          );
        },
      ),
    );
  }
}

class _StarBurstPainter extends CustomPainter {
  final double progress;
  final Color color;

  _StarBurstPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ease = Curves.easeOutCubic.transform(progress);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    final paint = Paint()..color = color.withValues(alpha: alpha);

    const count = 12;
    for (int i = 0; i < count; i++) {
      final angle = (i * 2 * math.pi) / count;
      final dist = 60 + (65 * ease);
      final pos = Offset(center.dx + math.cos(angle) * dist, center.dy + math.sin(angle) * dist);
      final r = (i.isEven ? 5.0 : 3.2) * (1.0 - progress * 0.5);
      canvas.drawCircle(pos, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarBurstPainter old) => old.progress != progress;
}
