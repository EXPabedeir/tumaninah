import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Modern floating pill toast (top-center, soft emerald/gold border, smooth slide + fade).
/// Never covers bottom navigation or buttons.
class TumaToast {
  static OverlayEntry? _current;

  static void show(
    BuildContext context,
    String message, {
    IconData icon = Icons.auto_awesome_rounded,
    bool isWarning = false,
    Duration duration = const Duration(milliseconds: 1800),
  }) {
    _current?.remove();
    _current = null;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) => _TumaToastWidget(
        message: message,
        icon: icon,
        isWarning: isWarning,
        duration: duration,
        onDismiss: () {
          if (_current == entry) _current = null;
          entry.remove();
        },
      ),
    );

    _current = entry;
    overlay.insert(entry);
  }
}

class _TumaToastWidget extends StatefulWidget {
  final String message;
  final IconData icon;
  final bool isWarning;
  final Duration duration;
  final VoidCallback onDismiss;

  const _TumaToastWidget({
    required this.message,
    required this.icon,
    required this.isWarning,
    required this.duration,
    required this.onDismiss,
  });

  @override
  State<_TumaToastWidget> createState() => _TumaToastWidgetState();
}

class _TumaToastWidgetState extends State<_TumaToastWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 260));
    _opacity = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, -0.45), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _ctrl.forward();

    Future.delayed(widget.duration, () async {
      if (!mounted) return;
      await _ctrl.reverse();
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final accent = widget.isWarning ? c.warning : c.accentGold;
    final bg = widget.isWarning ? c.surfaceGold : c.surface;

    return Positioned(
      top: MediaQuery.of(context).padding.top + 14,
      left: 20,
      right: 20,
      child: IgnorePointer(
        child: Center(
          child: FadeTransition(
            opacity: _opacity,
            child: SlideTransition(
              position: _slide,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 420),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  decoration: BoxDecoration(
                    color: bg.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withValues(alpha: 0.65), width: 1.4),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.42 : 0.12),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(widget.icon, size: 16, color: accent),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          widget.message,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
