import 'package:blabber/main.dart';
import 'package:blabber/models/game_state.dart';
import 'package:blabber/providers/game_controller.dart';
import 'package:blabber/providers/sound_service.dart';
import 'package:blabber/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    container = ProviderContainer(
      overrides: [
        soundServiceProvider.overrideWithValue(const SilentSoundService()),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BlabberApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  GameState game() => container.read(gameControllerProvider);

  Finder turnPoints(int points) => find.descendant(
    of: find.byKey(const Key('turnPoints')),
    matching: find.text('$points'),
  );

  Text timerWidget(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('timerValue')));

  String? timerText(WidgetTester tester) => timerWidget(tester).data;

  Future<void> startTurn(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('startButton')));
      // Caricamento asset e salvataggio impostazioni.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text('Passa il telefono al Blabber!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('goButton')));
    await tester.pumpAndSettle();
  }

  testWidgets('OK ed ERRORE aggiornano punti, parola e timer', (tester) async {
    await pumpApp(tester);
    await startTurn(tester);

    expect(game().phase, GamePhase.playing);
    final firstWord = game().turn.card!.word;
    expect(find.text(firstWord.toUpperCase()), findsOneWidget);
    expect(find.text('60'), findsOneWidget);

    // OK!: badge "+1" vicino ai punti, che poi sparisce.
    await tester.tap(find.byKey(const Key('okButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('+1'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('+1'), findsNothing);
    expect(turnPoints(1), findsOneWidget);
    expect(game().turn.card!.word, isNot(firstWord));
    expect(find.byKey(const Key('word')), findsOneWidget);

    // ERRORE: badge "−5s" vicino al timer, che poi sparisce.
    final before = game().turn.remainingSeconds;
    await tester.tap(find.byKey(const Key('errorButton')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('−5s'), findsOneWidget);
    expect(timerText(tester), '${before - 5}');
    await tester.pumpAndSettle();
    expect(find.text('−5s'), findsNothing);
    expect(turnPoints(1), findsOneWidget);

    // Fine turno.
    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    expect(game().phase, GamePhase.turnSummary);
    expect(find.text('+1'), findsOneWidget);
    expect(find.byKey(const Key('endGameButton')), findsNothing);

    // I pulsanti del riepilogo stanno nella metà alta, lontani da OK!/ERRORE.
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    double centerY(String key) => tester.getCenter(find.byKey(Key(key))).dy;
    expect(centerY('nextButton'), lessThan(screenHeight / 2));

    // Secondo turno: a fine giro compare anche TERMINA PARTITA, sempre in alto.
    await tester.tap(find.byKey(const Key('nextButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goButton')));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    expect(game().canEndManually, isTrue);
    expect(centerY('nextButton'), lessThan(screenHeight / 2));
    expect(centerY('endGameButton'), lessThan(screenHeight / 2));
  });

  testWidgets('ultimi 10 secondi: timer rosso', (tester) async {
    await pumpApp(tester);
    await startTurn(tester);

    Color? timerColor() {
      final style = tester.widget<AnimatedDefaultTextStyle>(
        find
            .ancestor(
              of: find.byKey(const Key('timerValue')),
              matching: find.byType(AnimatedDefaultTextStyle),
            )
            .first,
      );
      return style.style.color;
    }

    Future<void> runUntil(int seconds) async {
      while (game().turn.remainingSeconds > seconds) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump();
    }

    expect(timerColor(), AppColors.ink);
    await runUntil(11);
    expect(timerText(tester), '11');
    expect(timerColor(), AppColors.ink);

    await runUntil(10);
    expect(timerText(tester), '10');
    expect(timerColor(), AppColors.errorText);

    container.read(gameControllerProvider.notifier).abandonGame();
    await tester.pumpAndSettle();
  });

  testWidgets('Indietro durante il turno: conferma e timer in pausa', (
    tester,
  ) async {
    await pumpApp(tester);
    await startTurn(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Abbandonare la partita?'), findsOneWidget);
    expect(game().turn.isPaused, isTrue);

    await tester.pump(const Duration(seconds: 10));
    expect(game().turn.remainingSeconds, 60);

    await tester.tap(find.text('CONTINUA A GIOCARE'));
    await tester.pumpAndSettle();
    expect(game().turn.isPaused, isFalse);
    expect(game().phase, GamePhase.playing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('ABBANDONA'));
    await tester.pumpAndSettle();
    expect(game().phase, GamePhase.setup);
    expect(find.byKey(const Key('startButton')), findsOneWidget);
  });

  testWidgets('app in background: timer in pausa e ripresa automatica', (
    tester,
  ) async {
    await pumpApp(tester);
    await startTurn(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 10));
    expect(game().turn.remainingSeconds, 60);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 3));
    expect(game().turn.remainingSeconds, 57);

    container.read(gameControllerProvider.notifier).abandonGame();
    await tester.pumpAndSettle();
  });

  testWidgets('riepilogo: lista parole nel pannello e correzione', (
    tester,
  ) async {
    await pumpApp(tester);
    await startTurn(tester);

    final okWord = game().turn.card!.word;
    await tester.tap(find.byKey(const Key('okButton')));
    await tester.pumpAndSettle();
    final errorWord = game().turn.card!.word;
    await tester.tap(find.byKey(const Key('errorButton')));
    await tester.pumpAndSettle();
    final unfinishedWord = game().turn.card!.word;
    await tester.pump(const Duration(seconds: 60));
    await tester.pumpAndSettle();
    expect(find.text('+1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('wordsButton')));
    await tester.pumpAndSettle();
    expect(find.text('PAROLE DEL TURNO'), findsOneWidget);
    expect(find.text(okWord.toUpperCase()), findsOneWidget);
    expect(find.text(errorWord.toUpperCase()), findsOneWidget);
    expect(find.text(unfinishedWord.toUpperCase()), findsOneWidget);
    expect(find.text('NON CONCLUSA'), findsOneWidget);

    // La parola non conclusa non si modifica.
    await tester.tap(find.text('NON CONCLUSA'));
    await tester.pumpAndSettle();
    expect(find.text('NON CONCLUSA'), findsOneWidget);

    // ERRORE -> OK: 2 punti e +5 s al prossimo turno della squadra.
    await tester.tap(find.text('ERRORE'));
    await tester.pumpAndSettle();
    expect(find.text('2 punti'), findsOneWidget);
    expect(find.byKey(const Key('sheetTimeAdjustment')), findsOneWidget);
    expect(find.textContaining('65 secondi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('closeWordsSheet')));
    await tester.pumpAndSettle();
    expect(find.text('PAROLE DEL TURNO'), findsNothing);
    expect(find.text('+2'), findsOneWidget);
  });
}
