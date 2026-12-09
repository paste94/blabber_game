import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Effetti sonori. Il file va messo in `assets/sounds/<fileName>.<ext>`
/// con estensione mp3, wav, ogg o m4a.
enum SoundEffect {
  correct('ok'),
  error('error'),
  turnEnd('turn_end');

  const SoundEffect(this.fileName);

  final String fileName;
}

abstract interface class SoundService {
  /// Prepara i suoni in anticipo per evitare ritardi al primo utilizzo.
  Future<void> preload();

  void play(SoundEffect effect);

  void dispose();
}

/// Nessun suono: usato nei test.
class SilentSoundService implements SoundService {
  const SilentSoundService();

  @override
  Future<void> preload() async {}

  @override
  void play(SoundEffect effect) {}

  @override
  void dispose() {}
}

/// Suoni tramite `audioplayers`. Se un file manca, quell'effetto è muto.
class AudioSoundService implements SoundService {
  static const _soundsDir = 'assets/sounds/';
  static const _extensions = ['mp3', 'wav', 'ogg', 'm4a'];

  final Map<SoundEffect, AudioPlayer> _players = {};
  final Map<SoundEffect, String> _sources = {};
  Future<void>? _setup;

  @override
  Future<void> preload() => _setup ??= _resolve();

  @override
  void play(SoundEffect effect) => unawaited(_play(effect));

  @override
  void dispose() {
    for (final player in _players.values) {
      unawaited(player.dispose());
    }
    _players.clear();
  }

  Future<void> _resolve() async {
    try {
      // Non interrompe la musica di altre app.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(
          focus: AudioContextConfigFocus.mixWithOthers,
        ).build(),
      );
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest.listAssets().toSet();
      for (final effect in SoundEffect.values) {
        for (final ext in _extensions) {
          final path = '$_soundsDir${effect.fileName}.$ext';
          if (assets.contains(path)) {
            // AssetSource vuole il percorso senza il prefisso "assets/".
            _sources[effect] = path.substring('assets/'.length);
            break;
          }
        }
      }
    } catch (error) {
      debugPrint('Audio non disponibile: $error');
    }
  }

  Future<void> _play(SoundEffect effect) async {
    try {
      await preload();
      final source = _sources[effect];
      if (source == null) return;
      final player = _players.putIfAbsent(effect, AudioPlayer.new);
      await player.stop();
      await player.play(AssetSource(source), mode: PlayerMode.lowLatency);
    } catch (error) {
      debugPrint('Impossibile riprodurre ${effect.name}: $error');
    }
  }
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = AudioSoundService();
  ref.onDispose(service.dispose);
  return service;
});
