import 'dart:math';

import 'package:blabber/models/game_settings.dart';
import 'package:blabber/models/game_state.dart';
import 'package:blabber/models/played_word.dart';
import 'package:blabber/models/team.dart';
import 'package:blabber/models/turn_state.dart';
import 'package:blabber/providers/game_controller.dart';
import 'package:blabber/providers/sound_service.dart';
import 'package:blabber/providers/words_provider.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingSoundService implements SoundService {
  final played = <SoundEffect>[];

  @override
  Future<void> preload() async {}

  @override
  void play(SoundEffect effect) => played.add(effect);

  @override
  void dispose() {}
}

void main() {
  final words = List.generate(50, (i) => 'parola$i');
  late ProviderContainer container;
  late RecordingSoundService sounds;

  GameController controller() =>
      container.read(gameControllerProvider.notifier);
  GameState state() => container.read(gameControllerProvider);

  setUp(() {
    sounds = RecordingSoundService();
    container = ProviderContainer(
      overrides: [
        soundServiceProvider.overrideWithValue(sounds),
        randomProvider.overrideWithValue(Random(7)),
      ],
    );
  });

  tearDown(() => container.dispose());

  /// Gioca un turno intero con [correct] risposte giuste.
  void playTurn(FakeAsync async, {int correct = 0}) {
    controller().startTurn();
    for (var i = 0; i < correct; i++) {
      controller().markCorrect();
    }
    async.elapse(const Duration(seconds: 60));
    expect(state().phase, GamePhase.turnSummary);
  }

  test('nuova partita: squadra iniziale casuale, punteggi a zero', () {
    final starters = <TeamId>{};
    for (var seed = 0; seed < 20; seed++) {
      final c = ProviderContainer(
        overrides: [
          soundServiceProvider.overrideWithValue(sounds),
          randomProvider.overrideWithValue(Random(seed)),
        ],
      );
      c
          .read(gameControllerProvider.notifier)
          .newGame(const GameSettings(), words);
      final s = c.read(gameControllerProvider);
      expect(s.phase, GamePhase.ready);
      expect(s.currentTeam, s.startingTeam);
      expect(s.teamA.score + s.teamB.score, 0);
      starters.add(s.startingTeam);
      c.dispose();
    }
    expect(starters, {TeamId.a, TeamId.b});
  });

  test('nomi vuoti diventano quelli predefiniti', () {
    controller().newGame(
      const GameSettings(teamAName: '  ', teamBName: 'Leoni '),
      words,
    );
    expect(state().teamA.name, 'Squadra A');
    expect(state().teamB.name, 'Leoni');
  });

  test('OK: +1 punto, nuova parola, feedback verde', () {
    fakeAsync((async) {
      controller()
        ..newGame(const GameSettings(), words)
        ..startTurn();
      final first = state().turn.card;
      controller().markCorrect();
      expect(state().turn.points, 1);
      expect(state().turn.card, isNot(first));
      expect(state().turn.feedback, TurnFeedback.correct);
      expect(state().turn.remainingSeconds, 60);
      expect(sounds.played, [SoundEffect.correct]);
    });
  });

  test('ERRORE: 0 punti, -5 secondi, nuova parola', () {
    fakeAsync((async) {
      controller()
        ..newGame(const GameSettings(), words)
        ..startTurn();
      async.elapse(const Duration(seconds: 10));
      final first = state().turn.card;
      controller().markError();
      expect(state().turn.points, 0);
      expect(state().turn.remainingSeconds, 45);
      expect(state().turn.card, isNot(first));
      expect(state().turn.feedback, TurnFeedback.penalty);
      expect(sounds.played, [SoundEffect.error]);
    });
  });

  test('ERRORE con 5 secondi o meno chiude subito il turno', () {
    fakeAsync((async) {
      controller()
        ..newGame(const GameSettings(), words)
        ..startTurn()
        ..markCorrect();
      async.elapse(const Duration(seconds: 56));
      controller().markError();
      final s = state();
      expect(s.phase, GamePhase.turnSummary);
      expect(s.turn.remainingSeconds, 0);
      expect(s.activeTeam.score, 1);
      expect(s.activeTeam.turnsPlayed, 1);
      expect(sounds.played.last, SoundEffect.turnEnd);
    });
  });

  test('a fine turno i punti vanno alla squadra di turno', () {
    fakeAsync((async) {
      controller().newGame(const GameSettings(), words);
      final starter = state().startingTeam;
      playTurn(async, correct: 3);
      expect(state().team(starter).score, 3);
      expect(state().team(starter.opponent).score, 0);
      expect(state().turn.points, 3);
    });
  });

  test('le squadre si alternano A -> B -> A', () {
    fakeAsync((async) {
      controller().newGame(const GameSettings(), words);
      final starter = state().startingTeam;
      playTurn(async);
      controller().nextTurn();
      expect(state().currentTeam, starter.opponent);
      expect(state().phase, GamePhase.ready);
      playTurn(async);
      controller().nextTurn();
      expect(state().currentTeam, starter);
    });
  });

  test(
    'nessuna parola si ripete in una partita finché il mazzo non finisce',
    () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn();
        final seen = {state().turn.card!.word};
        for (var i = 0; i < words.length - 1; i++) {
          controller().markCorrect();
          expect(seen.add(state().turn.card!.word), isTrue);
        }
      });
    },
  );

  test(
    'pausa: OK/ERRORE ignorati e tempo fermo; ripresa con tutti i motivi rimossi',
    () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn();
        async.elapse(const Duration(seconds: 5));
        controller()
          ..pause(PauseReason.exitDialog)
          ..pause(PauseReason.background);
        async.elapse(const Duration(seconds: 20));
        controller()
          ..markCorrect()
          ..markError();
        expect(state().turn.remainingSeconds, 55);
        expect(state().turn.points, 0);

        controller().resume(PauseReason.background);
        async.elapse(const Duration(seconds: 3));
        expect(state().turn.remainingSeconds, 55);

        controller().resume(PauseReason.exitDialog);
        async.elapse(const Duration(seconds: 3));
        expect(state().turn.remainingSeconds, 52);
      });
    },
  );

  group('fine partita manuale', () {
    test('TERMINA solo a fine giro', () {
      fakeAsync((async) {
        controller().newGame(const GameSettings(), words);
        playTurn(async, correct: 2);
        expect(state().canEndManually, isFalse);
        controller().endGame();
        expect(state().phase, GamePhase.turnSummary);

        controller().nextTurn();
        playTurn(async, correct: 1);
        expect(state().canEndManually, isTrue);
        expect(state().isDecided, isFalse);
        controller().endGame();
        expect(state().phase, GamePhase.gameOver);
        expect(state().leader!.id, state().startingTeam);
      });
    });

    test('in modalità manuale la partita non finisce mai da sola', () {
      fakeAsync((async) {
        controller().newGame(const GameSettings(), words);
        for (var i = 0; i < 10; i++) {
          playTurn(async, correct: 5);
          expect(state().isDecided, isFalse);
          controller().nextTurn();
        }
      });
    });
  });

  group('punteggio obiettivo', () {
    const settings = GameSettings(endMode: EndMode.targetScore, targetScore: 5);

    test(
      'raggiunto dalla prima squadra: l\'altra gioca comunque il suo turno',
      () {
        fakeAsync((async) {
          controller().newGame(settings, words);
          playTurn(async, correct: 5);
          expect(state().isDecided, isFalse);
          controller().nextTurn();
          expect(state().phase, GamePhase.ready);

          playTurn(async, correct: 2);
          expect(state().isDecided, isTrue);
          expect(state().canEndManually, isFalse);
          controller().nextTurn();
          expect(state().phase, GamePhase.gameOver);
          expect(state().leader!.id, state().startingTeam);
        });
      },
    );

    test('non raggiunto: si continua', () {
      fakeAsync((async) {
        controller().newGame(settings, words);
        playTurn(async, correct: 2);
        controller().nextTurn();
        playTurn(async, correct: 4);
        expect(state().isDecided, isFalse);
      });
    });
  });

  group('numero di turni', () {
    const settings = GameSettings(
      endMode: EndMode.targetTurns,
      turnsPerTeam: 2,
    );

    test('finisce dopo N turni per squadra', () {
      fakeAsync((async) {
        controller().newGame(settings, words);
        for (var i = 0; i < 3; i++) {
          playTurn(async, correct: 1);
          expect(state().isDecided, isFalse);
          controller().nextTurn();
        }
        playTurn(async, correct: 2);
        expect(state().isDecided, isTrue);
        expect(state().teamA.turnsPlayed, 2);
        expect(state().teamB.turnsPlayed, 2);
      });
    });
  });

  group('pareggio', () {
    const settings = GameSettings(
      endMode: EndMode.targetTurns,
      turnsPerTeam: 1,
    );

    test('giri supplementari ripetuti finché c\'è parità', () {
      fakeAsync((async) {
        controller().newGame(settings, words);
        final starter = state().startingTeam;
        playTurn(async, correct: 2);
        controller().nextTurn();
        playTurn(async, correct: 2);
        controller().nextTurn();
        expect(state().phase, GamePhase.gameOver);
        expect(state().isTie, isTrue);

        // Primo giro supplementare: ancora pari.
        controller().startTiebreak();
        expect(state().phase, GamePhase.ready);
        expect(state().isTiebreak, isTrue);
        expect(state().currentTeam, starter);
        playTurn(async, correct: 1);
        expect(state().isDecided, isFalse);
        controller().nextTurn();
        playTurn(async, correct: 1);
        expect(state().isDecided, isTrue);
        controller().nextTurn();
        expect(state().isTie, isTrue);

        // Secondo giro supplementare: vince la seconda squadra.
        controller().startTiebreak();
        playTurn(async, correct: 0);
        controller().nextTurn();
        playTurn(async, correct: 3);
        controller().nextTurn();
        expect(state().phase, GamePhase.gameOver);
        expect(state().leader!.id, starter.opponent);
      });
    });

    test('pareggio anche in modalità manuale', () {
      fakeAsync((async) {
        controller().newGame(const GameSettings(), words);
        playTurn(async, correct: 1);
        controller().nextTurn();
        playTurn(async, correct: 1);
        controller().endGame();
        expect(state().isTie, isTrue);
        controller().startTiebreak();
        expect(state().phase, GamePhase.ready);
      });
    });

    test('giro supplementare non disponibile se c\'è un vincitore', () {
      fakeAsync((async) {
        controller().newGame(settings, words);
        playTurn(async, correct: 2);
        controller().nextTurn();
        playTurn(async, correct: 1);
        controller().nextTurn();
        controller().startTiebreak();
        expect(state().phase, GamePhase.gameOver);
      });
    });
  });

  test('audio disattivato: nessun suono', () {
    fakeAsync((async) {
      controller()
        ..newGame(const GameSettings(soundEnabled: false), words)
        ..startTurn()
        ..markCorrect()
        ..markError();
      async.elapse(const Duration(seconds: 60));
      expect(sounds.played, isEmpty);
    });
  });

  test('abbandono: timer fermo e stato iniziale', () {
    fakeAsync((async) {
      controller()
        ..newGame(const GameSettings(), words)
        ..startTurn();
      controller().abandonGame();
      async.elapse(const Duration(seconds: 60));
      expect(state().phase, GamePhase.setup);
      expect(sounds.played, isEmpty);
    });
  });

  group('parole del turno', () {
    List<WordOutcome> outcomes() =>
        state().turn.words.map((w) => w.outcome).toList();

    test('registra OK, ERRORE e la parola non conclusa allo scadere', () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn();
        final first = state().turn.card!;
        controller().markCorrect();
        final second = state().turn.card!;
        controller().markError();
        final third = state().turn.card!;
        async.elapse(const Duration(seconds: 60));

        expect(state().phase, GamePhase.turnSummary);
        expect(outcomes(), [
          WordOutcome.correct,
          WordOutcome.error,
          WordOutcome.unfinished,
        ]);
        expect(state().turn.words.map((w) => w.card).toList(), [
          first,
          second,
          third,
        ]);
        expect(state().turn.card, isNull);
      });
    });

    test('ERRORE che chiude il turno: nessuna parola non conclusa', () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn();
        async.elapse(const Duration(seconds: 57));
        controller().markError();
        expect(state().phase, GamePhase.turnSummary);
        expect(outcomes(), [WordOutcome.error]);
      });
    });

    test('ERRORE -> OK: +1 punto e +5 s al prossimo turno della squadra', () {
      fakeAsync((async) {
        controller().newGame(const GameSettings(), words);
        final team = state().currentTeam;
        controller()
          ..startTurn()
          ..markCorrect()
          ..markError();
        async.elapse(const Duration(seconds: 60));
        expect(state().activeTeam.score, 1);

        controller().toggleWord(1);
        expect(outcomes()[1], WordOutcome.correct);
        expect(state().turn.words[1].isCorrected, isTrue);
        expect(state().turn.points, 2);
        expect(state().team(team).score, 2);
        expect(state().team(team).timeAdjustmentSeconds, 5);
        expect(state().team(team).nextTurnSeconds, 65);

        // Il turno dell'avversario resta di 60 s.
        controller().nextTurn();
        expect(state().activeTeam.nextTurnSeconds, 60);
        controller().startTurn();
        expect(state().turn.remainingSeconds, 60);
        async.elapse(const Duration(seconds: 60));
        controller().nextTurn();

        // Il turno successivo della squadra dura 65 s, poi si torna a 60.
        expect(state().currentTeam, team);
        controller().startTurn();
        expect(state().turn.remainingSeconds, 65);
        expect(state().activeTeam.timeAdjustmentSeconds, 0);
        async.elapse(const Duration(seconds: 64));
        expect(state().phase, GamePhase.playing);
        async.elapse(const Duration(seconds: 1));
        expect(state().phase, GamePhase.turnSummary);
        expect(state().activeTeam.nextTurnSeconds, 60);
      });
    });

    test('OK -> ERRORE: -1 punto e -5 s; ripristinare annulla tutto', () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn()
          ..markCorrect()
          ..markCorrect();
        async.elapse(const Duration(seconds: 60));
        final team = state().activeTeam.id;

        controller().toggleWord(0);
        expect(state().team(team).score, 1);
        expect(state().team(team).nextTurnSeconds, 55);

        controller().toggleWord(0);
        expect(state().turn.words[0].isCorrected, isFalse);
        expect(state().team(team).score, 2);
        expect(state().team(team).timeAdjustmentSeconds, 0);
      });
    });

    test('correzioni multiple si sommano, con un minimo di 5 s', () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn();
        for (var i = 0; i < 12; i++) {
          controller().markCorrect();
        }
        async.elapse(const Duration(seconds: 60));
        for (var i = 0; i < 12; i++) {
          controller().toggleWord(i);
        }
        expect(state().activeTeam.timeAdjustmentSeconds, -60);
        expect(state().activeTeam.nextTurnSeconds, 5);
        expect(state().activeTeam.score, 0);
      });
    });

    test('parola non conclusa e indici non validi: nessuna modifica', () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn()
          ..markCorrect();
        async.elapse(const Duration(seconds: 60));
        final before = state();
        controller()
          ..toggleWord(1) // non conclusa
          ..toggleWord(-1)
          ..toggleWord(99);
        expect(state().turn.words, before.turn.words);
        expect(state().activeTeam, before.activeTeam);
      });
    });

    test('correzioni consentite solo nel riepilogo', () {
      fakeAsync((async) {
        controller()
          ..newGame(const GameSettings(), words)
          ..startTurn()
          ..markCorrect();
        controller().toggleWord(0); // turno in corso
        expect(outcomes(), [WordOutcome.correct]);
        async.elapse(const Duration(seconds: 60));
        controller()
          ..nextTurn()
          ..toggleWord(0); // già passati al turno dopo
        expect(state().phase, GamePhase.ready);
        expect(state().teamA.score + state().teamB.score, 1);
      });
    });

    test('la correzione ricalcola la fine partita a punteggio', () {
      fakeAsync((async) {
        const settings = GameSettings(
          endMode: EndMode.targetScore,
          targetScore: 5,
        );
        controller().newGame(settings, words);
        playTurn(async, correct: 2);
        controller().nextTurn();
        controller().startTurn();
        for (var i = 0; i < 5; i++) {
          controller().markCorrect();
        }
        async.elapse(const Duration(seconds: 60));
        expect(state().isDecided, isTrue);

        // Un OK era sbagliato: 4 punti, obiettivo non più raggiunto.
        controller().toggleWord(0);
        expect(state().isDecided, isFalse);
        controller().toggleWord(0);
        expect(state().isDecided, isTrue);
      });
    });
  });
}
