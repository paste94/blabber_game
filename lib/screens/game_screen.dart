import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/turn_state.dart';
import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/action_buttons.dart';
import '../widgets/feedback_flash.dart';
import '../widgets/floating_delta.dart';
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
  int _correctCount = 0;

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
    final colors = AppColors.teamColors(team.id);

    // Contatori separati: ognuno fa partire il proprio badge.
    ref.listen(gameControllerProvider.select((s) => s.turn.feedbackCount), (
      _,
      _,
    ) {
      switch (ref.read(gameControllerProvider).turn.feedback) {
        case TurnFeedback.penalty:
          setState(() => _penaltyCount++);
        case TurnFeedback.correct:
          setState(() => _correctCount++);
        case TurnFeedback.none:
          break;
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: _TeamPill(name: team.name, colors: colors),
                    ),
                    const SizedBox(width: AppSizes.gap),
                    _PointsCard(points: turn.points, trigger: _correctCount),
                  ],
                ),
                const SizedBox(height: AppSizes.gap),
                TimerDisplay(
                  seconds: turn.remainingSeconds,
                  penaltyCount: _penaltyCount,
                  isPaused: turn.isPaused,
                  colors: colors,
                ),
                const SizedBox(height: AppSizes.gap + 4),
                Expanded(
                  child: _CardDealer(
                    // Cambia a ogni parola giocata: anche una parola ripetuta
                    // dopo il rimescolamento arriva come carta nuova.
                    dealKey: ValueKey(turn.words.length),
                    child: card == null
                        ? const SizedBox.shrink()
                        : WordCardView(card: card, colors: colors),
                  ),
                ),
                const SizedBox(height: AppSizes.padding),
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

/// Nome della squadra di turno su una pillola nel suo colore.
class _TeamPill extends StatelessWidget {
  const _TeamPill({required this.name, required this.colors});

  final String name;
  final TeamColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: AppDecorations.pill(color: colors.soft),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: colors.base,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 1.5),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(
                color: colors.strong,
                fontSize: 20,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Punti del turno: il numero sale dal basso a ogni OK! e sopra la card
/// compare il badge "+1".
class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.points, required this.trigger});

  final int points;
  final int trigger;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          key: const Key('turnPoints'),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          decoration: AppDecorations.panel(radius: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('PUNTI', style: AppTextStyles.label),
              const SizedBox(width: 10),
              ClipRect(
                child: AnimatedSwitcher(
                  duration: AppMotion.medium,
                  switchInCurve: AppMotion.ease,
                  switchOutCurve: AppMotion.ease,
                  transitionBuilder: (child, animation) {
                    final incoming = child.key == ValueKey(points);
                    final offset = Tween(
                      begin: Offset(0, incoming ? 1 : -1),
                      end: Offset.zero,
                    ).animate(animation);
                    return SlideTransition(
                      position: offset,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Text(
                    '$points',
                    key: ValueKey(points),
                    style: AppTextStyles.heading.copyWith(
                      color: AppColors.successText,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: -12,
          right: 6,
          child: FloatingDelta(
            trigger: trigger,
            label: '+1',
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

/// Distribuisce le carte: la nuova arriva da destra con una leggera
/// rotazione, quella giocata esce a sinistra.
class _CardDealer extends StatelessWidget {
  const _CardDealer({required this.dealKey, required this.child});

  final Key dealKey;
  final Widget child;

  static const _tilt = 0.035; // circa 2 gradi

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return KeyedSubtree(key: dealKey, child: child);
    }
    return AnimatedSwitcher(
      duration: AppMotion.medium,
      switchInCurve: AppMotion.ease,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.center, children: [...previous, ?current]),
      // Closure nuova a ogni build: AnimatedSwitcher ricostruisce le
      // transizioni e la carta uscente sa di essere quella vecchia.
      transitionBuilder: (child, animation) {
        final incoming = child.key == dealKey;
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final hidden = 1 - animation.value;
            final direction = incoming ? 1.0 : -1.0;
            final width = MediaQuery.sizeOf(context).width;
            return Opacity(
              opacity: animation.value.clamp(0.0, 1.0),
              child: Transform.translate(
                offset: Offset(direction * hidden * width * 0.35, 0),
                child: Transform.rotate(
                  angle: direction * hidden * _tilt,
                  child: Transform.scale(
                    scale: 0.95 + 0.05 * animation.value,
                    child: child,
                  ),
                ),
              ),
            );
          },
        );
      },
      child: KeyedSubtree(key: dealKey, child: child),
    );
  }
}
