import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/info_pill.dart';
import '../widgets/scoreboard.dart';

/// Schermata di passaggio: indica la squadra di turno e avvia il turno.
class ReadyScreen extends ConsumerWidget {
  const ReadyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final team = game.activeTeam;
    final colors = AppColors.teamColors(team.id);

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
                const InfoPill(
                  icon: Icons.bolt_rounded,
                  label: 'GIRO SUPPLEMENTARE',
                  color: AppColors.accent,
                ),
              ],
              const Spacer(),
              // La squadra di turno su una "carta" nel suo colore.
              Transform.rotate(
                angle: -0.02,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  decoration: AppDecorations.panel(color: colors.soft),
                  child: Column(
                    children: [
                      Text('TOCCA A', style: AppTextStyles.label),
                      const SizedBox(height: 8),
                      Text(
                        team.name,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.title.copyWith(
                          color: colors.strong,
                          letterSpacing: 0,
                          fontSize: 48,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.padding),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.phone_android_rounded,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Passa il telefono al Blabber!',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.rowTitle.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
              // Tempo diverso da 60 s per le correzioni del turno precedente.
              if (team.timeAdjustmentSeconds != 0) ...[
                const SizedBox(height: AppSizes.gap),
                InfoPill(
                  key: const Key('turnTimeAdjustment'),
                  icon: Icons.timer_rounded,
                  label:
                      'Questo turno: ${team.nextTurnSeconds} secondi '
                      '(${team.timeAdjustmentSeconds > 0 ? '+' : ''}'
                      '${team.timeAdjustmentSeconds} per le correzioni)',
                ),
              ],
              const Spacer(),
              BigButton(
                key: const Key('goButton'),
                label: 'VAI!',
                icon: Icons.play_arrow_rounded,
                color: colors.base,
                foreground: colors.on,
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
