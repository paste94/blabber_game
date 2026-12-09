import 'package:flutter/material.dart';

import '../models/team.dart';
import '../theme/app_theme.dart';

/// Punteggi delle due squadre affiancati.
class Scoreboard extends StatelessWidget {
  const Scoreboard({
    super.key,
    required this.teamA,
    required this.teamB,
    this.highlight,
  });

  final Team teamA;
  final Team teamB;

  /// Squadra da evidenziare (es. quella di turno).
  final TeamId? highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _TeamScore(team: teamA, highlighted: highlight == TeamId.a),
        ),
        const SizedBox(width: AppSizes.gap),
        Expanded(
          child: _TeamScore(team: teamB, highlighted: highlight == TeamId.b),
        ),
      ],
    );
  }
}

class _TeamScore extends StatelessWidget {
  const _TeamScore({required this.team, required this.highlighted});

  final Team team;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.team(team.id);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(
          color: highlighted ? color : Colors.transparent,
          width: 4,
        ),
      ),
      child: Column(
        children: [
          Text(
            team.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(color: color, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text('${team.score}', style: AppTextStyles.score),
        ],
      ),
    );
  }
}
