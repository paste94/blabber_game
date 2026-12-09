import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/scoreboard.dart';

/// Schermata di passaggio: indica la squadra di turno e avvia il turno.
class ReadyScreen extends ConsumerWidget {
  const ReadyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final team = game.activeTeam;
    final color = AppColors.team(team.id);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.padding),
          child: Column(
            children: [
              Scoreboard(
                teamA: game.teamA,
                teamB: game.teamB,
                highlight: team.id,
              ),
              if (game.isTiebreak) ...[
                const SizedBox(height: AppSizes.gap),
                const Text(
                  'GIRO SUPPLEMENTARE',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.accent,
                    letterSpacing: 2,
                  ),
                ),
              ],
              const Spacer(),
              const Text('Tocca a', style: AppTextStyles.body),
              const SizedBox(height: 8),
              Text(
                team.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(
                  color: color,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: AppSizes.gap),
              const Text(
                'Passa il telefono al Blabber!',
                textAlign: TextAlign.center,
                style: AppTextStyles.heading,
              ),
              // Tempo diverso da 60 s per le correzioni del turno precedente.
              if (team.timeAdjustmentSeconds != 0) ...[
                const SizedBox(height: AppSizes.gap),
                Text(
                  'Questo turno: ${team.nextTurnSeconds} secondi '
                  '(${team.timeAdjustmentSeconds > 0 ? '+' : ''}'
                  '${team.timeAdjustmentSeconds} per le correzioni)',
                  key: const Key('turnTimeAdjustment'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(color: AppColors.accent),
                ),
              ],
              const Spacer(),
              BigButton(
                key: const Key('goButton'),
                label: 'VAI!',
                color: color,
                foreground: Colors.white,
                height: AppSizes.actionButtonHeight,
                onPressed: ref.read(gameControllerProvider.notifier).startTurn,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
