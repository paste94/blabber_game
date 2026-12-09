import 'played_word.dart';
import 'word_card.dart';

/// Ultima azione del turno, usata dalla UI per i flash verde/rosso.
enum TurnFeedback { none, correct, penalty }

/// Motivi per cui il timer è in pausa. Il timer riparte solo quando
/// non ne resta nessuno.
enum PauseReason { background, exitDialog }

/// Stato del turno in corso (o appena concluso).
class TurnState {
  const TurnState({
    required this.remainingSeconds,
    this.card,
    this.words = const [],
    this.pauseReasons = const {},
    this.feedback = TurnFeedback.none,
    this.feedbackCount = 0,
  });

  final int remainingSeconds;

  /// Parola a schermo, non ancora segnata come OK o ERRORE.
  final WordCard? card;

  /// Parole già giocate nel turno, in ordine.
  final List<PlayedWord> words;
  final Set<PauseReason> pauseReasons;

  /// Ultima azione e un contatore che cambia a ogni azione, così la UI
  /// rileva anche due azioni uguali consecutive.
  final TurnFeedback feedback;
  final int feedbackCount;

  bool get isPaused => pauseReasons.isNotEmpty;

  /// Punti del turno: le parole con esito OK (correzioni comprese).
  int get points => words.where((w) => w.outcome == WordOutcome.correct).length;

  TurnState copyWith({
    int? remainingSeconds,
    WordCard? card,
    bool clearCard = false,
    List<PlayedWord>? words,
    Set<PauseReason>? pauseReasons,
    TurnFeedback? feedback,
    int? feedbackCount,
  }) {
    return TurnState(
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      card: clearCard ? null : (card ?? this.card),
      words: words ?? this.words,
      pauseReasons: pauseReasons ?? this.pauseReasons,
      feedback: feedback ?? this.feedback,
      feedbackCount: feedbackCount ?? this.feedbackCount,
    );
  }
}
