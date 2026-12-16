import 'package:blabber/main.dart';
import 'package:blabber/models/game_settings.dart';
import 'package:blabber/providers/game_controller.dart';
import 'package:blabber/providers/sound_service.dart';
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

  String stepperValue(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('stepperValue'))).data!;

  testWidgets('modalità Punti: lo stepper rispetta minimo e passo', (
    tester,
  ) async {
    await pumpApp(tester);

    // Manuale di default: niente stepper.
    expect(find.byKey(const Key('stepperValue')), findsNothing);

    await tester.tap(find.byKey(const Key('endMode_targetScore')));
    await tester.pumpAndSettle();
    expect(stepperValue(tester), '${GameSettings.defaultTargetScore}');

    await tester.tap(find.byKey(const Key('stepperPlus')));
    await tester.pumpAndSettle();
    expect(stepperValue(tester), '${GameSettings.defaultTargetScore + 5}');

    for (var i = 0; i < 20; i++) {
      await tester.tap(find.byKey(const Key('stepperMinus')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(stepperValue(tester), '${GameSettings.minTargetScore}');

    await tester.tap(find.byKey(const Key('endMode_targetTurns')));
    await tester.pumpAndSettle();
    expect(stepperValue(tester), '${GameSettings.defaultTurnsPerTeam}');
  });

  testWidgets('i nomi delle squadre arrivano alla partita', (tester) async {
    await pumpApp(tester);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('teamAField')),
        matching: find.byType(TextField),
      ),
      '  Gatti ',
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('teamBField')),
        matching: find.byType(TextField),
      ),
      'Cani',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('startButton')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    final game = container.read(gameControllerProvider);
    expect(game.teamA.name, 'Gatti');
    expect(game.teamB.name, 'Cani');

    container.read(gameControllerProvider.notifier).abandonGame();
    await tester.pumpAndSettle();
  });
}
