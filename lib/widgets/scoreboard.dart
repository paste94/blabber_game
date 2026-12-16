import 'package:flutter/material.dart';

import '../models/team.dart';
import '../theme/app_theme.dart';
import 'team_dot.dart';

/// Punteggi delle due squadre su due carte affiancate.
class Scoreboard extends StatelessWidget {
  const Scoreboard({
    super.key,
    required this.teamA,
    required this.teamB,
    this.highlight,
  });

  final Team teamA;
  final Team teamB;

  /// Squadra da evidenziare (es. quella di turno o la vincitrice).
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
    final colors = AppColors.teamColors(team.id);
    return AnimatedContainer(
      duration: AppMotion.medium,
      curve: AppMotion.ease,
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
      decoration: AppDecorations.panel(
        color: highlighted ? colors.soft : AppColors.surface,
        borderWidth: highlighted ? AppSizes.border : 2,
        radius: 20,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TeamDot(color: colors.base),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  team.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: colors.strong,
                    fontSize: 17,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${team.score}', style: AppTextStyles.score),
        ],
      ),
    );
  }
}
