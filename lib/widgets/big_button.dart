import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pulsante grande a tutta larghezza.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.accent,
    this.foreground = AppColors.onAccent,
    this.height = AppSizes.bigButtonHeight,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color foreground;
  final double height;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
    );
    final child = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, style: AppTextStyles.button),
    );
    return SizedBox(
      width: double.infinity,
      height: height,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: color,
                side: BorderSide(color: color, width: 3),
                shape: shape,
              ),
              child: child,
            )
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: foreground,
                shape: shape,
              ),
              child: child,
            ),
    );
  }
}
