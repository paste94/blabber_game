import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Timer del turno. A ogni penalità ([penaltyCount] cambia) lampeggia
/// in rosso e mostra "-5".
class TimerDisplay extends StatefulWidget {
  const TimerDisplay({
    super.key,
    required this.seconds,
    required this.penaltyCount,
    required this.isPaused,
  });

  final int seconds;
  final int penaltyCount;
  final bool isPaused;

  @override
  State<TimerDisplay> createState() => _TimerDisplayState();
}

class _TimerDisplayState extends State<TimerDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void didUpdateWidget(TimerDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.penaltyCount != oldWidget.penaltyCount) {
      _flash.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flash,
      builder: (context, _) {
        // 1 all'inizio del flash, 0 alla fine.
        final t = _flash.isAnimating ? 1 - _flash.value : 0.0;
        final color = Color.lerp(AppColors.onBackground, AppColors.error, t)!;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          decoration: BoxDecoration(
            color: Color.lerp(AppColors.surface, AppColors.error, t * 0.35),
            borderRadius: BorderRadius.circular(AppSizes.radius),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isPaused ? Icons.pause_rounded : Icons.timer_outlined,
                size: 40,
                color: color,
              ),
              const SizedBox(width: 12),
              Text(
                '${widget.seconds}',
                style: AppTextStyles.timer.copyWith(color: color),
              ),
              SizedBox(
                width: 64,
                child: Opacity(
                  opacity: t,
                  child: Text(
                    '-5',
                    style: AppTextStyles.heading.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
