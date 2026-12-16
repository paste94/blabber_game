import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Badge flottante ("+1", "−5s") che compare con un piccolo rimbalzo,
/// sale e sfuma. Parte ogni volta che [trigger] cambia.
///
/// Ogni attivazione crea un badge indipendente: tocchi rapidi producono
/// badge che si sovrappongono invece di far ripartire l'animazione.
/// Il widget occupa zero spazio: va messo in uno [Stack] accanto al
/// valore a cui si riferisce.
class FloatingDelta extends StatefulWidget {
  const FloatingDelta({
    super.key,
    required this.trigger,
    required this.label,
    required this.color,
    this.rise = 28,
  });

  final int trigger;
  final String label;
  final Color color;

  /// Di quanti pixel sale il badge prima di sparire.
  final double rise;

  @override
  State<FloatingDelta> createState() => _FloatingDeltaState();
}

class _FloatingDeltaState extends State<FloatingDelta>
    with TickerProviderStateMixin {
  final List<AnimationController> _badges = [];

  @override
  void didUpdateWidget(FloatingDelta oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger) _spawn();
  }

  void _spawn() {
    final controller = AnimationController(
      vsync: this,
      duration: AppMotion.float,
    );
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _badges.remove(controller));
        controller.dispose();
      }
    });
    setState(() => _badges.add(controller));
    controller.forward();
  }

  @override
  void dispose() {
    for (final c in _badges) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          for (final c in _badges)
            _Badge(
              key: ObjectKey(c),
              animation: c,
              label: widget.label,
              color: widget.color,
              rise: reduceMotion ? 0 : widget.rise,
              pop: !reduceMotion,
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    super.key,
    required this.animation,
    required this.label,
    required this.color,
    required this.rise,
    required this.pop,
  });

  final Animation<double> animation;
  final String label;
  final Color color;
  final double rise;
  final bool pop;

  // Fasi: rimbalzo d'entrata, salita continua, dissolvenza finale.
  static const _popIn = Interval(0, 0.35, curve: AppMotion.pop);
  static const _climb = Interval(0.1, 1, curve: AppMotion.ease);
  static const _fadeOut = Interval(0.55, 1, curve: Curves.easeIn);
  static const _fadeIn = Interval(0, 0.12, curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        final scale = pop ? 0.6 + 0.4 * _popIn.transform(t) : 1.0;
        final opacity = (_fadeIn.transform(t) * (1 - _fadeOut.transform(t)))
            .clamp(0.0, 1.0);
        return Transform.translate(
          offset: Offset(0, -rise * _climb.transform(t)),
          child: Transform.scale(
            scale: scale,
            child: Opacity(opacity: opacity, child: child),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: AppDecorations.pill(color: color),
        child: Text(label, style: AppTextStyles.delta),
      ),
    );
  }
}
