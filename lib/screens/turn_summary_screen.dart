import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/info_pill.dart';
import '../widgets/scoreboard.dart';
import '../widgets/team_dot.dart';
import '../widgets/turn_words_sheet.dart';

/// Riepilogo a fine turno: punti del turno e punteggi totali.
class TurnSummaryScreen extends ConsumerWidget {
  const TurnSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final controller = ref.read(gameControllerProvider.notifier);

    return Scaffold(
      body: SafeArea(
        // Scorre solo se lo schermo è troppo basso per contenere tutto.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSizes.padding * 2,
              ),
              child: IntrinsicHeight(
                child: _content(context, game, controller),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    GameState game,
    GameController controller,
  ) {
    final team = game.activeTeam;
    final colors = AppColors.teamColors(team.id);
    final points = game.turn.points;
    return Column(
      children: [
        const InfoPill(
          icon: Icons.timer_off_rounded,
          label: 'TEMPO SCADUTO!',
          color: AppColors.error,
        ),
        const SizedBox(height: AppSizes.padding),
        // Pulsanti in alto: lontani da OK!/ERRORE, così un tocco
        // arrivato allo scadere del tempo non fa partire il turno dopo.
        BigButton(
          key: const Key('nextButton'),
          label: game.isDecided ? 'RISULTATI' : 'AVANTI',
          icon: game.isDecided
              ? Icons.emoji_events_rounded
              : Icons.arrow_forward_rounded,
          onPressed: controller.nextTurn,
        ),
        if (game.canEndManually) ...[
          const SizedBox(height: AppSizes.gap),
          BigButton(
            key: const Key('endGameButton'),
            label: 'TERMINA PARTITA',
            icon: Icons.flag_rounded,
            outlined: true,
            color: AppColors.ink,
            height: 64,
            onPressed: controller.endGame,
          ),
        ],
        const Spacer(),
        const SizedBox(height: AppSizes.padding),
        // Risultato del turno su una carta nel colore della squadra.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: AppDecorations.panel(color: colors.soft),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TeamDot(color: colors.base, size: 16),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      team.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heading.copyWith(
                        color: colors.strong,
                        fontSize: 26,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '+$points',
                key: const Key('turnPointsSummary'),
                style: AppTextStyles.wordLimit,
              ),
              Text(
                points == 1 ? 'punto in questo turno' : 'punti in questo turno',
                style: AppTextStyles.caption.copyWith(fontSize: 18),
              ),
              if (game.turn.words.isNotEmpty) ...[
                const SizedBox(height: AppSizes.gap),
                SizedBox(
                  width: 240,
                  child: BigButton(
                    key: const Key('wordsButton'),
                    label: 'PAROLE (${game.turn.words.length})',
                    icon: Icons.list_alt_rounded,
                    color: AppColors.surface,
                    height: 56,
                    onPressed: () => showTurnWordsSheet(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSizes.padding),
        Scoreboard(teamA: game.teamA, teamB: game.teamB, highlight: team.id),
        const SizedBox(height: AppSizes.gap),
        Text(
          _progressText(game),
          textAlign: TextAlign.center,
          style: AppTextStyles.caption.copyWith(fontSize: 18),
        ),
        const Spacer(),
      ],
    );
  }

  static String _progressText(GameState game) {
    if (game.isDecided) return 'La partita è finita!';
    if (game.isTiebreak) return 'Giro supplementare';
    final settings = game.settings;
    return switch (settings.endMode) {
      EndMode.manual =>
        game.isRoundComplete
            ? 'Fine giro: potete continuare o terminare.'
            : 'Tocca a ${game.team(game.currentTeam.opponent).name}.',
      EndMode.targetScore => 'Si vince a ${settings.targetScore} punti',
      EndMode.targetTurns =>
        'Turno ${game.activeTeam.turnsPlayed} di ${settings.turnsPerTeam}',
    };
  }
}
