import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Pulsante grande a tutta larghezza, "tattile" come quelli del turno:
/// bordo d'inchiostro, ombra netta, scende quando lo premi.
///
/// [outlined] lo rende secondario: fondo bianco e testo [color].
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.accent,
    this.foreground = AppColors.onAccent,
    this.height = AppSizes.bigButtonHeight,
    this.outlined = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color foreground;
  final double height;
  final bool outlined;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final textColor = outlined ? color : foreground;
    final textStyle = AppTextStyles.button.copyWith(
      color: textColor,
      fontSize: height < 72 ? 22 : 28,
    );
    return Pressable(
      color: outlined ? AppColors.surface : color,
      height: height,
      depth: height < 72 ? 4 : 6,
      semanticLabel: label,
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: textColor, size: textStyle.fontSize! + 6),
                const SizedBox(width: 10),
              ],
              Text(label, style: textStyle),
            ],
          ),
        ),
      ),
    );
  }
}
