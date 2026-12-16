import 'package:flutter/material.dart';

import '../models/turn_state.dart';
import '../theme/app_theme.dart';

/// Flash a tutto schermo, morbido: verde su "OK!", rosso su "ERRORE".
/// Sale in fretta e sfuma con calma. Parte ogni volta che [count] cambia.
class FeedbackFlash extends StatefulWidget {
  const FeedbackFlash({
    super.key,
    required this.feedback,
    required this.count,
    required this.child,
  });

  final TurnFeedback feedback;
  final int count;
  final Widget child;

  @override
  State<FeedbackFlash> createState() => _FeedbackFlashState();
}

class _FeedbackFlashState extends State<FeedbackFlash>
    with SingleTickerProviderStateMixin {
  static const _peakOpacity = 0.3;
  static const _rise = Interval(0, 0.15, curve: Curves.easeOut);
  static const _fall = Interval(0.15, 1, curve: AppMotion.ease);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.flash,
  );

  @override
  void didUpdateWidget(FeedbackFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count &&
        widget.feedback != TurnFeedback.none) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.feedback == TurnFeedback.penalty
        ? AppColors.error
        : AppColors.success;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final intensity = _controller.isAnimating
                  ? _rise.transform(t) * (1 - _fall.transform(t))
                  : 0.0;
              return ColoredBox(
                color: color.withValues(alpha: intensity * _peakOpacity),
              );
            },
          ),
        ),
      ],
    );
  }
}
