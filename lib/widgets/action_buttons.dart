import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

/// Pulsanti "OK!" ed "ERRORE": occupano circa un quarto dello schermo,
/// ben distanziati, con effetto pressione e vibrazione.
class ActionButtons extends StatelessWidget {
  const ActionButtons({
    super.key,
    required this.onCorrect,
    required this.onError,
    this.enabled = true,
  });

  final VoidCallback onCorrect;
  final VoidCallback onError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).height * 0.27).clamp(
      AppSizes.actionButtonHeight,
      240.0,
    );
    return Row(
      children: [
        Expanded(
          child: Pressable(
            key: const Key('errorButton'),
            semanticLabel: 'Errore, meno 5 secondi',
            color: AppColors.error,
            height: height,
            onPressed: enabled
                ? () {
                    HapticFeedback.heavyImpact();
                    onError();
                  }
                : null,
            child: const _ButtonContent(
              icon: Icons.close_rounded,
              label: 'ERRORE',
              color: AppColors.onError,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.gap),
        Expanded(
          child: Pressable(
            key: const Key('okButton'),
            semanticLabel: 'Indovinata, più un punto',
            color: AppColors.success,
            height: height,
            onPressed: enabled
                ? () {
                    HapticFeedback.mediumImpact();
                    onCorrect();
                  }
                : null,
            child: const _ButtonContent(
              icon: Icons.check_rounded,
              label: 'OK!',
              color: AppColors.onSuccess,
            ),
          ),
        ),
      ],
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: color),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.button.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
