import 'package:blabber/data/developer_info.dart';
import 'package:blabber/data/game_rules.dart';
import 'package:blabber/main.dart';
import 'package:blabber/models/game_settings.dart';
import 'package:blabber/providers/sound_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Blabber',
      packageName: 'it.blabber.app',
      version: '1.2.3',
      buildNumber: '7',
      buildSignature: '',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          soundServiceProvider.overrideWithValue(const SilentSoundService()),
        ],
        child: const BlabberApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Info: regolamento, About con versione e ritorno alla Home', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('infoButton')));
    await tester.pumpAndSettle();
    expect(find.text('INFO'), findsOneWidget);
    expect(find.text(gameRules.first.title), findsOneWidget);

    await tester.tap(find.byKey(const Key('infoTab_about')));
    await tester.pumpAndSettle();
    expect(find.text('Versione 1.2.3 (build 7)'), findsOneWidget);
    expect(find.text(DeveloperInfo.name), findsOneWidget);
    expect(find.byKey(const Key('licensesButton')), findsOneWidget);

    await tester.tap(find.byKey(const Key('infoBack')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('startButton')), findsOneWidget);
  });

  test('il regolamento cita le durate reali del gioco', () {
    final text = gameRules.expand((s) => s.points).join('\n');
    expect(text, contains('${GameSettings.turnDurationSeconds} secondi'));
    expect(text, contains('−${GameSettings.errorPenaltySeconds} secondi'));
  });
}
