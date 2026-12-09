import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/turn_state.dart';
import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/action_buttons.dart';
import '../widgets/feedback_flash.dart';
import '../widgets/timer_display.dart';
import '../widgets/word_card_view.dart';

/// Turno attivo: timer, parola con limite e pulsanti OK!/ERRORE.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  late final GameController _controller;
  int _penaltyCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(gameControllerProvider.notifier);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// In background il timer si ferma; riparte al ritorno.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller.resume(PauseReason.background);
    } else {
      _controller.pause(PauseReason.background);
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameControllerProvider);
    final turn = game.turn;
    final card = turn.card;
    final team = game.activeTeam;

    ref.listen(gameControllerProvider.select((s) => s.turn.feedbackCount), (
      _,
      _,
    ) {
      if (ref.read(gameControllerProvider).turn.feedback ==
          TurnFeedback.penalty) {
        setState(() => _penaltyCount++);
      }
    });

    return Scaffold(
      body: FeedbackFlash(
        feedback: turn.feedback,
        count: turn.feedbackCount,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.padding),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.team(team.id),
                          fontSize: 20,
                        ),
                      ),
                    ),
                    Text(
                      'PUNTI ${turn.points}',
                      key: const Key('turnPoints'),
                      style: AppTextStyles.label.copyWith(fontSize: 20),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.gap),
                TimerDisplay(
                  seconds: turn.remainingSeconds,
                  penaltyCount: _penaltyCount,
                  isPaused: turn.isPaused,
                ),
                const SizedBox(height: AppSizes.gap),
                Expanded(
                  child: card == null
                      ? const SizedBox.shrink()
                      : WordCardView(card: card),
                ),
                const SizedBox(height: AppSizes.padding * 2),
                ActionButtons(
                  enabled: !turn.isPaused,
                  onCorrect: _controller.markCorrect,
                  onError: _controller.markError,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
