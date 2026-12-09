import 'dart:math';

import 'game_settings.dart';

/// Identifica una delle due squadre.
enum TeamId {
  a,
  b;

  TeamId get opponent => this == TeamId.a ? TeamId.b : TeamId.a;
}

/// Squadra con nome, punteggio totale e turni giocati.
class Team {
  const Team({
    required this.id,
    required this.name,
    this.score = 0,
    this.turnsPlayed = 0,
    this.timeAdjustmentSeconds = 0,
  });

  final TeamId id;
  final String name;
  final int score;
  final int turnsPlayed;

  /// Secondi in più (o in meno) per il prossimo turno della squadra,
  /// dovuti alle correzioni fatte nel riepilogo.
  final int timeAdjustmentSeconds;

  /// Durata del prossimo turno della squadra.
  int get nextTurnSeconds => max(
    GameSettings.minTurnSeconds,
    GameSettings.turnDurationSeconds + timeAdjustmentSeconds,
  );

  Team copyWith({
    String? name,
    int? score,
    int? turnsPlayed,
    int? timeAdjustmentSeconds,
  }) {
    return Team(
      id: id,
      name: name ?? this.name,
      score: score ?? this.score,
      turnsPlayed: turnsPlayed ?? this.turnsPlayed,
      timeAdjustmentSeconds:
          timeAdjustmentSeconds ?? this.timeAdjustmentSeconds,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Team &&
      other.id == id &&
      other.name == name &&
      other.score == score &&
      other.turnsPlayed == turnsPlayed &&
      other.timeAdjustmentSeconds == timeAdjustmentSeconds;

  @override
  int get hashCode =>
      Object.hash(id, name, score, turnsPlayed, timeAdjustmentSeconds);
}
