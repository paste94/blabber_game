import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pallino con il colore della squadra, bordato d'inchiostro.
class TeamDot extends StatelessWidget {
  const TeamDot({super.key, required this.color, this.size = 12});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
    );
  }
}
