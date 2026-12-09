import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'big_button.dart';

/// Pulsanti "OK!" ed "ERRORE": grandi, ben distanziati, con vibrazione.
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
    return Row(
      children: [
        Expanded(
          child: BigButton(
            key: const Key('errorButton'),
            label: 'ERRORE',
            color: AppColors.error,
            foreground: Colors.white,
            height: AppSizes.actionButtonHeight,
            onPressed: enabled
                ? () {
                    HapticFeedback.heavyImpact();
                    onError();
                  }
                : null,
          ),
        ),
        const SizedBox(width: AppSizes.padding * 1.5),
        Expanded(
          child: BigButton(
            key: const Key('okButton'),
            label: 'OK!',
            color: AppColors.correct,
            foreground: Colors.white,
            height: AppSizes.actionButtonHeight,
            onPressed: enabled
                ? () {
                    HapticFeedback.mediumImpact();
                    onCorrect();
                  }
                : null,
          ),
        ),
      ],
    );
  }
}
