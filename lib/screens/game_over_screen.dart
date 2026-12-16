import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/info_pill.dart';
import '../widgets/scoreboard.dart';

/// Fine partita: vincitore o pareggio, con possibile giro supplementare.
class GameOverScreen extends ConsumerWidget {
  const GameOverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    final winner = game.leader;
    final winnerColors = winner == null
        ? null
        : AppColors.teamColors(winner.id);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.padding),
          child: Column(
            children: [
              const InfoPill(icon: Icons.flag_rounded, label: 'FINE PARTITA'),
              const Spacer(),
              // Medaglione come quello del limite sulla carta.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: AppMotion.pop,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
                  width: 148,
                  height: 148,
                  decoration: BoxDecoration(
                    color: winnerColors?.base ?? AppColors.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.ink, width: 4),
                  ),
                  child: Icon(
                    winner == null
                        ? Icons.handshake_rounded
                        : Icons.emoji_events_rounded,
                    size: 80,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.padding),
              if (winner == null)
                Text('PAREGGIO!', style: AppTextStyles.title)
              else ...[
                Text('VINCE', style: AppTextStyles.label),
                const SizedBox(height: 4),
                Text(
                  winner.name,
                  key: const Key('winnerName'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.title.copyWith(
                    color: winnerColors!.strong,
                    letterSpacing: 0,
                    fontSize: 48,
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
                Text(
                  'Volete un giro supplementare per decidere chi vince?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption.copyWith(fontSize: 18),
                ),
                const SizedBox(height: AppSizes.gap),
                BigButton(
                  key: const Key('tiebreakButton'),
                  label: 'GIRO SUPPLEMENTARE',
                  icon: Icons.bolt_rounded,
                  onPressed: controller.startTiebreak,
                ),
                const SizedBox(height: AppSizes.gap),
              ],
              BigButton(
                key: const Key('newGameButton'),
                label: 'NUOVA PARTITA',
                icon: Icons.replay_rounded,
                outlined: winner == null,
                color: winner == null ? AppColors.ink : AppColors.accent,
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
