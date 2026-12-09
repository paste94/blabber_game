import 'game_settings.dart';
import 'word_card.dart';

/// Esito di una parola nel turno.
enum WordOutcome {
  /// Indovinata ("OK!").
  correct,

  /// Sbagliata o passata ("ERRORE").
  error,

  /// Ancora a schermo quando il tempo è scaduto: non modificabile.
  unfinished,
}

/// Una parola giocata nel turno, con l'esito attuale e quello originale
/// (per sapere se è stata corretta nel riepilogo).
class PlayedWord {
  const PlayedWord({
    required this.card,
    required this.outcome,
    WordOutcome? originalOutcome,
  }) : originalOutcome = originalOutcome ?? outcome;

  final WordCard card;
  final WordOutcome outcome;
  final WordOutcome originalOutcome;

  bool get isEditable => outcome != WordOutcome.unfinished;

  bool get isCorrected => outcome != originalOutcome;

  /// Inverte OK <-> ERRORE. Le parole non concluse restano uguali.
  PlayedWord toggled() => switch (outcome) {
    WordOutcome.correct => _withOutcome(WordOutcome.error),
    WordOutcome.error => _withOutcome(WordOutcome.correct),
    WordOutcome.unfinished => this,
  };

  /// Secondi da aggiungere (o togliere) al prossimo turno della squadra
  /// per effetto della correzione: un ERRORE diventato OK restituisce i
  /// 5 secondi persi, un OK diventato ERRORE li toglie.
  int get timeAdjustmentSeconds {
    if (!isCorrected) return 0;
    return outcome == WordOutcome.correct
        ? GameSettings.errorPenaltySeconds
        : -GameSettings.errorPenaltySeconds;
  }

  PlayedWord _withOutcome(WordOutcome value) =>
      PlayedWord(card: card, outcome: value, originalOutcome: originalOutcome);

  @override
  bool operator ==(Object other) =>
      other is PlayedWord &&
      other.card == card &&
      other.outcome == outcome &&
      other.originalOutcome == originalOutcome;

  @override
  int get hashCode => Object.hash(card, outcome, originalOutcome);
}
