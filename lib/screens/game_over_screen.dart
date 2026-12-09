import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/scoreboard.dart';

/// Fine partita: vincitore o pareggio, con possibile giro supplementare.
class GameOverScreen extends ConsumerWidget {
  const GameOverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final winner = game.leader;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.padding),
          child: Column(
            children: [
              const SizedBox(height: AppSizes.gap),
              const Text('FINE PARTITA', style: AppTextStyles.label),
              const Spacer(),
              Icon(
                winner == null
                    ? Icons.handshake_rounded
                    : Icons.emoji_events_rounded,
                size: 120,
                color: AppColors.accent,
              ),
              const SizedBox(height: AppSizes.gap),
              if (winner == null)
                const Text('PAREGGIO!', style: AppTextStyles.title)
              else ...[
                const Text('Vince', style: AppTextStyles.body),
                Text(
                  winner.name,
                  key: const Key('winnerName'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.team(winner.id),
                    letterSpacing: 0,
                  ),
                ),
              ],
              const Spacer(),
              Scoreboard(
                teamA: game.teamA,
                teamB: game.teamB,
                highlight: winner?.id,
              ),
              const Spacer(),
              if (winner == null) ...[
                const Text(
                  'Volete un giro supplementare per decidere chi vince?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: AppSizes.gap),
                BigButton(
                  key: const Key('tiebreakButton'),
                  label: 'GIRO SUPPLEMENTARE',
                  onPressed: controller.startTiebreak,
                ),
                const SizedBox(height: AppSizes.gap),
              ],
              BigButton(
                key: const Key('newGameButton'),
                label: 'NUOVA PARTITA',
                outlined: winner == null,
                height: winner == null ? 64 : AppSizes.bigButtonHeight,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
