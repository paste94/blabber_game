import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_settings.dart';

/// Salva e legge le impostazioni della partita.
class SettingsRepository {
  const SettingsRepository();

  static const _endModeKey = 'settings.endMode';
  static const _targetScoreKey = 'settings.targetScore';
  static const _turnsPerTeamKey = 'settings.turnsPerTeam';
  static const _teamANameKey = 'settings.teamAName';
  static const _teamBNameKey = 'settings.teamBName';
  static const _soundEnabledKey = 'settings.soundEnabled';

  Future<GameSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    const defaults = GameSettings();
    final endModeName = prefs.getString(_endModeKey);
    return GameSettings(
      endMode: EndMode.values.firstWhere(
        (m) => m.name == endModeName,
        orElse: () => defaults.endMode,
      ),
      targetScore: (prefs.getInt(_targetScoreKey) ?? defaults.targetScore)
          .clamp(GameSettings.minTargetScore, GameSettings.maxTargetScore),
      turnsPerTeam: (prefs.getInt(_turnsPerTeamKey) ?? defaults.turnsPerTeam)
          .clamp(GameSettings.minTurnsPerTeam, GameSettings.maxTurnsPerTeam),
      teamAName: prefs.getString(_teamANameKey) ?? defaults.teamAName,
      teamBName: prefs.getString(_teamBNameKey) ?? defaults.teamBName,
      soundEnabled: prefs.getBool(_soundEnabledKey) ?? defaults.soundEnabled,
    );
  }

  Future<void> save(GameSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_endModeKey, settings.endMode.name);
    await prefs.setInt(_targetScoreKey, settings.targetScore);
    await prefs.setInt(_turnsPerTeamKey, settings.turnsPerTeam);
    await prefs.setString(_teamANameKey, settings.teamAName);
    await prefs.setString(_teamBNameKey, settings.teamBName);
    await prefs.setBool(_soundEnabledKey, settings.soundEnabled);
  }
}
