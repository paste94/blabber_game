/// Come termina la partita.
enum EndMode {
  /// Si termina a mano con "TERMINA PARTITA", solo a fine giro (turni pari).
  manual,

  /// Termina a fine giro quando almeno una squadra raggiunge il punteggio.
  targetScore,

  /// Termina a fine giro quando ogni squadra ha giocato N turni.
  targetTurns,
}

/// Impostazioni scelte prima della partita.
class GameSettings {
  const GameSettings({
    this.endMode = EndMode.manual,
    this.targetScore = defaultTargetScore,
    this.turnsPerTeam = defaultTurnsPerTeam,
    this.teamAName = defaultTeamAName,
    this.teamBName = defaultTeamBName,
    this.soundEnabled = true,
  });

  static const int turnDurationSeconds = 60;
  static const int errorPenaltySeconds = 5;

  /// Durata minima di un turno, anche con molte correzioni OK -> ERRORE.
  static const int minTurnSeconds = 5;

  static const int defaultTargetScore = 30;
  static const int defaultTurnsPerTeam = 5;
  static const String defaultTeamAName = 'Squadra A';
  static const String defaultTeamBName = 'Squadra B';

  static const int minTargetScore = 5;
  static const int maxTargetScore = 100;
  static const int minTurnsPerTeam = 1;
  static const int maxTurnsPerTeam = 20;

  final EndMode endMode;
  final int targetScore;
  final int turnsPerTeam;
  final String teamAName;
  final String teamBName;
  final bool soundEnabled;

  GameSettings copyWith({
    EndMode? endMode,
    int? targetScore,
    int? turnsPerTeam,
    String? teamAName,
    String? teamBName,
    bool? soundEnabled,
  }) {
    return GameSettings(
      endMode: endMode ?? this.endMode,
      targetScore: targetScore ?? this.targetScore,
      turnsPerTeam: turnsPerTeam ?? this.turnsPerTeam,
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GameSettings &&
      other.endMode == endMode &&
      other.targetScore == targetScore &&
      other.turnsPerTeam == turnsPerTeam &&
      other.teamAName == teamAName &&
      other.teamBName == teamBName &&
      other.soundEnabled == soundEnabled;

  @override
  int get hashCode => Object.hash(
    endMode,
    targetScore,
    turnsPerTeam,
    teamAName,
    teamBName,
    soundEnabled,
  );
}
