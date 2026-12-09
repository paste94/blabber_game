import 'game_settings.dart';
import 'team.dart';
import 'turn_state.dart';

enum GamePhase {
  /// Nessuna partita in corso.
  setup,

  /// Schermata di passaggio prima del turno.
  ready,

  /// Turno attivo.
  playing,

  /// Riepilogo a fine turno.
  turnSummary,

  /// Partita finita (vittoria o pareggio).
  gameOver,
}

class GameState {
  const GameState({
    required this.settings,
    required this.teamA,
    required this.teamB,
    required this.startingTeam,
    required this.currentTeam,
    required this.phase,
    required this.turn,
    this.isTiebreak = false,
    this.isDecided = false,
  });

  factory GameState.initial() {
    const settings = GameSettings();
    return GameState(
      settings: settings,
      teamA: Team(id: TeamId.a, name: settings.teamAName),
      teamB: Team(id: TeamId.b, name: settings.teamBName),
      startingTeam: TeamId.a,
      currentTeam: TeamId.a,
      phase: GamePhase.setup,
      turn: const TurnState(remainingSeconds: GameSettings.turnDurationSeconds),
    );
  }

  final GameSettings settings;
  final Team teamA;
  final Team teamB;
  final TeamId startingTeam;

  /// La squadra che sta giocando (o che ha appena giocato, nel riepilogo).
  final TeamId currentTeam;
  final GamePhase phase;
  final TurnState turn;

  /// Si sta giocando un giro supplementare per rompere un pareggio.
  final bool isTiebreak;

  /// La partita è finita in automatico al termine di questo turno:
  /// il riepilogo porta ai risultati invece che al turno successivo.
  final bool isDecided;

  Team team(TeamId id) => id == TeamId.a ? teamA : teamB;

  Team get activeTeam => team(currentTeam);

  /// Entrambe le squadre hanno giocato lo stesso numero di turni.
  bool get isRoundComplete => teamA.turnsPlayed == teamB.turnsPlayed;

  bool get isTie => teamA.score == teamB.score;

  /// La squadra in vantaggio, o `null` in caso di pareggio.
  Team? get leader {
    if (isTie) return null;
    return teamA.score > teamB.score ? teamA : teamB;
  }

  /// "TERMINA PARTITA" è disponibile solo a fine giro.
  bool get canEndManually =>
      phase == GamePhase.turnSummary && isRoundComplete && !isDecided;

  GameState copyWith({
    GameSettings? settings,
    Team? teamA,
    Team? teamB,
    TeamId? startingTeam,
    TeamId? currentTeam,
    GamePhase? phase,
    TurnState? turn,
    bool? isTiebreak,
    bool? isDecided,
  }) {
    return GameState(
      settings: settings ?? this.settings,
      teamA: teamA ?? this.teamA,
      teamB: teamB ?? this.teamB,
      startingTeam: startingTeam ?? this.startingTeam,
      currentTeam: currentTeam ?? this.currentTeam,
      phase: phase ?? this.phase,
      turn: turn ?? this.turn,
      isTiebreak: isTiebreak ?? this.isTiebreak,
      isDecided: isDecided ?? this.isDecided,
    );
  }

  /// Restituisce una copia con la squadra indicata aggiornata.
  GameState withTeam(Team updated) => updated.id == TeamId.a
      ? copyWith(teamA: updated)
      : copyWith(teamB: updated);
}
