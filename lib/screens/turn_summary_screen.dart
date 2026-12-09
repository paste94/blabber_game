import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/scoreboard.dart';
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
    final points = game.turn.points;
    return Column(
      children: [
        const SizedBox(height: AppSizes.gap),
        const Text('TEMPO SCADUTO!', style: AppTextStyles.label),
        const SizedBox(height: AppSizes.gap),
        // Pulsanti in alto: lontani da OK!/ERRORE, così un tocco
        // arrivato allo scadere del tempo non fa partire il turno dopo.
        BigButton(
          key: const Key('nextButton'),
          label: game.isDecided ? 'RISULTATI' : 'AVANTI',
          onPressed: controller.nextTurn,
        ),
        if (game.canEndManually) ...[
          const SizedBox(height: AppSizes.gap),
          BigButton(
            key: const Key('endGameButton'),
            label: 'TERMINA PARTITA',
            outlined: true,
            color: AppColors.muted,
            height: 64,
            onPressed: controller.endGame,
          ),
        ],
        const Spacer(),
        Text(
          team.name,
          textAlign: TextAlign.center,
          style: AppTextStyles.heading.copyWith(color: AppColors.team(team.id)),
        ),
        const SizedBox(height: 8),
        Text(
          '+$points',
          key: const Key('turnPointsSummary'),
          style: AppTextStyles.wordLimit,
        ),
        Text(
          points == 1 ? 'punto in questo turno' : 'punti in questo turno',
          style: AppTextStyles.body,
        ),
        if (game.turn.words.isNotEmpty) ...[
          const SizedBox(height: AppSizes.gap),
          OutlinedButton.icon(
            key: const Key('wordsButton'),
            onPressed: () => showTurnWordsSheet(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.onBackground,
              side: const BorderSide(color: AppColors.muted, width: 2),
              minimumSize: const Size(0, 52),
              padding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            icon: const Icon(Icons.list_alt_rounded),
            label: Text(
              'PAROLE (${game.turn.words.length})',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
        const Spacer(),
        Scoreboard(teamA: game.teamA, teamB: game.teamB),
        const SizedBox(height: AppSizes.gap),
        Text(
          _progressText(game),
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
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
