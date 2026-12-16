import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pillola bordata d'inchiostro con icona ed etichetta: stati e avvisi
/// ("TEMPO SCADUTO!", "GIRO SUPPLEMENTARE", correzioni del tempo).
class InfoPill extends StatelessWidget {
  const InfoPill({
    super.key,
    required this.icon,
    required this.label,
    this.color = AppColors.surface,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppDecorations.pill(color: color),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: AppColors.ink),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: AppTextStyles.chip,
            ),
          ),
        ],
      ),
    );
  }
}
