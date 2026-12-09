import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/word_deck.dart';
import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../models/played_word.dart';
import '../models/team.dart';
import '../models/turn_state.dart';
import 'countdown_timer.dart';
import 'sound_service.dart';
import 'words_provider.dart';

/// Logica della partita: turni, timer, punteggi e fine partita.
class GameController extends Notifier<GameState> {
  WordDeck? _deck;
  CountdownTimer? _timer;

  @override
  GameState build() {
    ref.onDispose(_disposeTimer);
    return GameState.initial();
  }

  /// Nuova partita: mazzo rimescolato e squadra iniziale estratta a caso.
  void newGame(GameSettings settings, List<String> words) {
    _disposeTimer();
    final random = ref.read(randomProvider);
    _deck = WordDeck(words, random: random);
    final startingTeam = random.nextBool() ? TeamId.a : TeamId.b;
    state = GameState(
      settings: settings,
      teamA: Team(
        id: TeamId.a,
        name: _nameOrDefault(settings.teamAName, GameSettings.defaultTeamAName),
      ),
      teamB: Team(
        id: TeamId.b,
        name: _nameOrDefault(settings.teamBName, GameSettings.defaultTeamBName),
      ),
      startingTeam: startingTeam,
      currentTeam: startingTeam,
      phase: GamePhase.ready,
      turn: _freshTurn(),
    );
    if (settings.soundEnabled) {
      ref.read(soundServiceProvider).preload();
    }
  }

  /// "VAI!": avvia il turno della squadra corrente.
  void startTurn() {
    final deck = _deck;
    if (state.phase != GamePhase.ready || deck == null) return;
    _disposeTimer();
    // Durata con gli eventuali secondi guadagnati/persi con le correzioni
    // del turno precedente della squadra; poi l'aggiustamento si azzera.
    final team = state.activeTeam;
    final seconds = team.nextTurnSeconds;
    _timer = CountdownTimer(
      seconds: seconds,
      onTick: _onTick,
      onFinished: _endTurn,
    );
    state = state
        .withTeam(team.copyWith(timeAdjustmentSeconds: 0))
        .copyWith(
          phase: GamePhase.playing,
          turn: _freshTurn(seconds).copyWith(card: deck.draw()),
        );
    _timer!.start();
  }

  /// "OK!": +1 punto e parola successiva.
  void markCorrect() {
    if (!_isTurnActive) return;
    final turn = state.turn;
    state = state.copyWith(
      turn: turn.copyWith(
        words: _withPlayed(turn, WordOutcome.correct),
        card: _deck!.draw(),
        feedback: TurnFeedback.correct,
        feedbackCount: turn.feedbackCount + 1,
      ),
    );
    _play(SoundEffect.correct);
  }

  /// "ERRORE": nessun punto, -5 secondi e parola successiva.
  /// Se il tempo residuo è di 5 secondi o meno il turno finisce subito.
  void markError() {
    if (!_isTurnActive) return;
    // Registra la parola prima della penalità, che può chiudere il turno.
    state = state.copyWith(
      turn: state.turn.copyWith(
        words: _withPlayed(state.turn, WordOutcome.error),
        clearCard: true,
      ),
    );
    _play(SoundEffect.error);
    _timer!.applyPenalty(GameSettings.errorPenaltySeconds);
    if (state.phase != GamePhase.playing) return; // turno finito
    final turn = state.turn;
    state = state.copyWith(
      turn: turn.copyWith(
        card: _deck!.draw(),
        feedback: TurnFeedback.penalty,
        feedbackCount: turn.feedbackCount + 1,
      ),
    );
  }

  /// Correzione dal riepilogo: inverte OK <-> ERRORE della parola
  /// [index] del turno appena giocato. Aggiorna i punti e i secondi del
  /// prossimo turno della squadra (+5 se ERRORE -> OK, -5 al contrario).
  void toggleWord(int index) {
    if (state.phase != GamePhase.turnSummary) return;
    final words = state.turn.words;
    if (index < 0 || index >= words.length) return;
    final before = words[index];
    if (!before.isEditable) return;
    final after = before.toggled();
    final team = state.activeTeam;
    final updated = state
        .withTeam(
          team.copyWith(
            score: team.score + (after.outcome == WordOutcome.correct ? 1 : -1),
            timeAdjustmentSeconds:
                team.timeAdjustmentSeconds +
                after.timeAdjustmentSeconds -
                before.timeAdjustmentSeconds,
          ),
        )
        .copyWith(
          turn: state.turn.copyWith(words: [...words]..[index] = after),
        );
    // La correzione può cambiare l'esito: es. punteggio obiettivo raggiunto.
    state = updated.copyWith(isDecided: _isGameDecided(updated));
  }

  /// Mette in pausa il timer. Le pause si sommano: il timer riparte
  /// solo quando tutti i motivi sono stati rimossi con [resume].
  void pause(PauseReason reason) {
    if (state.phase != GamePhase.playing) return;
    _timer?.pause();
    final reasons = {...state.turn.pauseReasons, reason};
    state = state.copyWith(turn: state.turn.copyWith(pauseReasons: reasons));
  }

  void resume(PauseReason reason) {
    if (state.phase != GamePhase.playing) return;
    final reasons = {...state.turn.pauseReasons}..remove(reason);
    state = state.copyWith(turn: state.turn.copyWith(pauseReasons: reasons));
    if (reasons.isEmpty) _timer?.resume();
  }

  /// "AVANTI" dal riepilogo: turno dell'altra squadra, oppure risultati
  /// se la partita si è conclusa in automatico.
  void nextTurn() {
    if (state.phase != GamePhase.turnSummary) return;
    if (state.isDecided) {
      state = state.copyWith(phase: GamePhase.gameOver);
      return;
    }
    final nextTeam = state.currentTeam.opponent;
    state = state.copyWith(
      phase: GamePhase.ready,
      currentTeam: nextTeam,
      turn: _freshTurn(state.team(nextTeam).nextTurnSeconds),
    );
  }

  /// "TERMINA PARTITA": consentito solo a fine giro.
  void endGame() {
    if (!state.canEndManually) return;
    state = state.copyWith(phase: GamePhase.gameOver);
  }

  /// Giro supplementare (un turno per squadra) per rompere un pareggio.
  void startTiebreak() {
    if (state.phase != GamePhase.gameOver || !state.isTie) return;
    state = state.copyWith(
      phase: GamePhase.ready,
      currentTeam: state.startingTeam,
      isTiebreak: true,
      isDecided: false,
      turn: _freshTurn(state.team(state.startingTeam).nextTurnSeconds),
    );
  }

  /// Abbandona la partita in corso e torna alla configurazione.
  void abandonGame() {
    _disposeTimer();
    _deck = null;
    state = GameState.initial();
  }

  bool get _isTurnActive =>
      state.phase == GamePhase.playing &&
      !state.turn.isPaused &&
      _timer != null &&
      !_timer!.isFinished;

  void _onTick(int remainingSeconds) {
    state = state.copyWith(
      turn: state.turn.copyWith(remainingSeconds: remainingSeconds),
    );
  }

  void _endTurn() {
    _disposeTimer();
    // La parola rimasta a schermo finisce nella lista come "non conclusa".
    if (state.turn.card != null) {
      state = state.copyWith(
        turn: state.turn.copyWith(
          words: _withPlayed(state.turn, WordOutcome.unfinished),
          clearCard: true,
        ),
      );
    }
    final team = state.activeTeam;
    final updated = state
        .withTeam(
          team.copyWith(
            score: team.score + state.turn.points,
            turnsPlayed: team.turnsPlayed + 1,
          ),
        )
        .copyWith(phase: GamePhase.turnSummary);
    state = updated.copyWith(isDecided: _isGameDecided(updated));
    _play(SoundEffect.turnEnd);
  }

  /// La fine automatica si valuta solo a fine giro, così le squadre
  /// giocano sempre lo stesso numero di turni.
  bool _isGameDecided(GameState s) {
    if (!s.isRoundComplete) return false;
    if (s.isTiebreak) return true;
    return switch (s.settings.endMode) {
      EndMode.manual => false,
      EndMode.targetScore =>
        s.teamA.score >= s.settings.targetScore ||
            s.teamB.score >= s.settings.targetScore,
      EndMode.targetTurns => s.teamA.turnsPlayed >= s.settings.turnsPerTeam,
    };
  }

  void _play(SoundEffect effect) {
    if (!state.settings.soundEnabled) return;
    ref.read(soundServiceProvider).play(effect);
  }

  void _disposeTimer() {
    _timer?.dispose();
    _timer = null;
  }

  static TurnState _freshTurn([
    int seconds = GameSettings.turnDurationSeconds,
  ]) => TurnState(remainingSeconds: seconds);

  /// Lista delle parole del turno con quella a schermo aggiunta.
  static List<PlayedWord> _withPlayed(TurnState turn, WordOutcome outcome) => [
    ...turn.words,
    PlayedWord(card: turn.card!, outcome: outcome),
  ];

  static String _nameOrDefault(String name, String fallback) {
    final trimmed = name.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }
}

final gameControllerProvider = NotifierProvider<GameController, GameState>(
  GameController.new,
);
