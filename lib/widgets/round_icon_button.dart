import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pulsante tondo bordato d'inchiostro con ombra netta (stepper, info,
/// indietro).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.color = AppColors.accent,
    this.size = 48,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedOpacity(
          duration: AppMotion.medium,
          opacity: enabled ? 1 : 0.35,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: AppSizes.border),
              boxShadow: const [
                BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
              ],
            ),
            child: Icon(icon, size: size * 0.58, color: AppColors.ink),
          ),
        ),
      ),
    );
  }
}
