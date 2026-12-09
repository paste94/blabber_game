import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_state.dart';
import '../models/turn_state.dart';
import '../providers/game_controller.dart';
import 'game_over_screen.dart';
import 'game_screen.dart';
import 'ready_screen.dart';
import 'turn_summary_screen.dart';

/// Mostra la schermata giusta per la fase della partita e gestisce il
/// tasto "Indietro": a partita in corso chiede conferma prima di uscire.
class GameFlowScreen extends ConsumerWidget {
  const GameFlowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(gameControllerProvider.select((s) => s.phase));
    final inProgress = phase != GamePhase.gameOver && phase != GamePhase.setup;

    return PopScope(
      canPop: !inProgress,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ref.read(gameControllerProvider.notifier).abandonGame();
        } else {
          confirmExit(context, ref);
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: switch (phase) {
          GamePhase.ready => const ReadyScreen(key: ValueKey('ready')),
          GamePhase.playing => const GameScreen(key: ValueKey('playing')),
          GamePhase.turnSummary => const TurnSummaryScreen(
            key: ValueKey('summary'),
          ),
          GamePhase.gameOver => const GameOverScreen(key: ValueKey('gameOver')),
          // Partita abbandonata: la route si sta chiudendo.
          GamePhase.setup => const Scaffold(key: ValueKey('setup')),
        },
      ),
    );
  }

  /// Chiede conferma per abbandonare la partita. Durante il turno il
  /// timer resta in pausa finché il dialog è aperto.
  static Future<void> confirmExit(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(gameControllerProvider.notifier);
    controller.pause(PauseReason.exitDialog);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abbandonare la partita?'),
        content: const Text('I punteggi di questa partita andranno persi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CONTINUA A GIOCARE'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ABBANDONA'),
          ),
        ],
      ),
    );
    if (leave ?? false) {
      controller.abandonGame();
      if (context.mounted) Navigator.of(context).pop();
    } else {
      controller.resume(PauseReason.exitDialog);
    }
  }
}
