import 'package:material_ui/material_ui.dart';

import '../../core/theme/motion_cubit.dart';
import 'cotsworth_logo.dart';

/// Animated cosmic App Launcher emblem (`assets/images/logo_badge.png`)
/// displayed prominently on Welcome/Introduction and Authentication screens.
///
/// Isolates its continuous breathing glow inside a [RepaintBoundary] and
/// respects [MotionCubit] reduced-motion preferences.
class LauncherBrandLogo extends StatefulWidget {
  const LauncherBrandLogo({super.key, this.size = 88, this.animate = true});

  final double size;
  final bool animate;

  @override
  State<LauncherBrandLogo> createState() => _LauncherBrandLogoState();
}

class _LauncherBrandLogoState extends State<LauncherBrandLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
      value: 0.4,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation(listen: true);
  }

  @override
  void didUpdateWidget(covariant LauncherBrandLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation(listen: false);
    }
  }

  void _syncAnimation({required bool listen}) {
    final reduce = MotionCubit.shouldReduceMotion(context, listen: listen);
    if (!widget.animate || reduce) {
      _controller.stop();
      _controller.value = 0.4;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final reduce = MotionCubit.shouldReduceMotion(context);
    final radius = BorderRadius.circular(widget.size * 0.24);
    const goldAura = Color(0xFFFBBF24);

    final core = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final scale = (!widget.animate || reduce) ? 1.0 : 0.97 + 0.05 * t;
          final glowAlpha = (!widget.animate || reduce)
              ? 64
              : (46 + 44 * t).round();
          return Transform.scale(
            scale: scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: goldAura.withAlpha(glowAlpha),
                  width: 1.4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withAlpha(glowAlpha),
                    blurRadius: 22,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: goldAura.withAlpha((glowAlpha * 0.65).round()),
                    blurRadius: 16,
                    offset: Offset.zero,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: ClipRRect(
          borderRadius: radius,
          child: Image.asset(
            'assets/images/logo_badge.png',
            width: widget.size,
            height: widget.size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                CotsworthLogo(size: widget.size, animate: widget.animate),
          ),
        ),
      ),
    );

    if (reduce) return core;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.9, end: 1.0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      builder: (context, enterScale, child) =>
          Transform.scale(scale: enterScale, child: child),
      child: core,
    );
  }
}
