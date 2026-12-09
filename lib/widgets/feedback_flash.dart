import 'package:flutter/material.dart';

import '../models/turn_state.dart';
import '../theme/app_theme.dart';

/// Flash a tutto schermo: verde su "OK!", rosso su "ERRORE".
/// Parte ogni volta che [count] cambia.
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
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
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
        : AppColors.correct;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final opacity = _controller.isAnimating
                  ? (1 - _controller.value) * 0.4
                  : 0.0;
              return ColoredBox(color: color.withValues(alpha: opacity));
            },
          ),
        ),
      ],
    );
  }
}
