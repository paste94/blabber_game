import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/settings_repository.dart';
import '../models/game_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => const SettingsRepository(),
);

/// Impostazioni salvate tra un avvio e l'altro.
class SettingsNotifier extends AsyncNotifier<GameSettings> {
  @override
  Future<GameSettings> build() => ref.read(settingsRepositoryProvider).load();

  Future<void> save(GameSettings settings) async {
    state = AsyncData(settings);
    await ref.read(settingsRepositoryProvider).save(settings);
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, GameSettings>(
  SettingsNotifier.new,
);
