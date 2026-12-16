import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'floating_delta.dart';

/// Secondi sotto i quali il timer entra in stato di urgenza.
const urgentSeconds = 10;

/// Timer del turno su una card bianca, con barra di avanzamento nel colore
/// della squadra.
///
/// - Negli ultimi [urgentSeconds] diventa rosso e pulsa a ogni secondo.
/// - A ogni penalità ([penaltyCount] cambia) la card si tinge di rosso
///   per un attimo e compare il badge "−5s" che sale e sfuma.
class TimerDisplay extends StatefulWidget {
  const TimerDisplay({
    super.key,
    required this.seconds,
    required this.penaltyCount,
    required this.isPaused,
    required this.colors,
  });

  final int seconds;
  final int penaltyCount;
  final bool isPaused;
  final TeamColors colors;

  @override
  State<TimerDisplay> createState() => _TimerDisplayState();
}

class _TimerDisplayState extends State<TimerDisplay>
    with TickerProviderStateMixin {
  late final AnimationController _tint = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  /// Durata iniziale del turno, per la barra di avanzamento.
  late int _total = math.max(widget.seconds, 1);

  bool get _isUrgent => widget.seconds > 0 && widget.seconds <= urgentSeconds;

  @override
  void didUpdateWidget(TimerDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _total = math.max(_total, widget.seconds);
    if (widget.penaltyCount != oldWidget.penaltyCount) {
      _tint.forward(from: 0);
    }
    if (widget.seconds != oldWidget.seconds &&
        _isUrgent &&
        !MediaQuery.of(context).disableAnimations) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _tint.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final digitsColor = _isUrgent ? AppColors.errorText : AppColors.ink;
    final progress = (widget.seconds / _total).clamp(0.0, 1.0);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedOpacity(
          opacity: widget.isPaused ? 0.6 : 1,
          duration: AppMotion.medium,
          child: AnimatedBuilder(
            animation: Listenable.merge([_tint, _pulse]),
            builder: (context, child) {
              final tint = _tint.isAnimating
                  ? 1 - AppMotion.ease.transform(_tint.value)
                  : 0.0;
              final pulse = math.sin(
                math.pi * AppMotion.ease.transform(_pulse.value),
              );
              final panel = AppDecorations.panel(
                color: Color.lerp(
                  AppColors.surface,
                  AppColors.error,
                  tint * 0.45,
                )!,
                borderColor: _isUrgent ? AppColors.errorText : AppColors.ink,
              );
              return Transform.scale(
                scale: 1 + 0.06 * pulse,
                child: Container(
                  // Fondo sotto, bordo sopra: la barra di avanzamento viene
                  // ritagliata dentro la sagoma e il bordo la incornicia,
                  // invece di esserne coperto in basso e negli angoli.
                  decoration: BoxDecoration(
                    color: panel.color,
                    borderRadius: panel.borderRadius,
                  ),
                  foregroundDecoration: BoxDecoration(
                    border: panel.border,
                    borderRadius: panel.borderRadius,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        widget.isPaused
                            ? Icons.pause_rounded
                            : Icons.timer_rounded,
                        size: 40,
                        color: digitsColor,
                      ),
                      const SizedBox(width: 10),
                      AnimatedDefaultTextStyle(
                        duration: AppMotion.medium,
                        style: AppTextStyles.timer.copyWith(color: digitsColor),
                        child: Text(
                          '${widget.seconds}',
                          key: const Key('timerValue'),
                        ),
                      ),
                    ],
                  ),
                ),
                _ProgressBar(
                  progress: progress,
                  color: _isUrgent ? AppColors.error : widget.colors.base,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 20,
          child: FloatingDelta(
            trigger: widget.penaltyCount,
            label: '−5s',
            color: AppColors.error,
            rise: 36,
          ),
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 10,
      decoration: const BoxDecoration(
        color: AppColors.surfaceMuted,
        border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
      ),
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress),
        duration: const Duration(milliseconds: 400),
        curve: AppMotion.ease,
        builder: (context, value, _) => FractionallySizedBox(
          widthFactor: value,
          heightFactor: 1,
          child: ColoredBox(color: color),
        ),
      ),
    );
  }
}
