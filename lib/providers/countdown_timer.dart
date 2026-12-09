import 'dart:async';
import 'dart:math';

/// Conto alla rovescia a secondi interi, con pausa e penalità.
///
/// Non scende mai sotto zero: quando arriva a 0 (per lo scorrere del
/// tempo o per una penalità) si ferma e chiama [onFinished] una sola volta.
class CountdownTimer {
  CountdownTimer({
    required int seconds,
    required this.onTick,
    required this.onFinished,
  }) : assert(seconds > 0),
       _remaining = seconds;

  /// Chiamato a ogni variazione del tempo residuo (tick o penalità).
  final void Function(int remainingSeconds) onTick;

  /// Chiamato una volta quando il tempo arriva a 0.
  final void Function() onFinished;

  int _remaining;
  Timer? _ticker;
  bool _finished = false;

  int get remainingSeconds => _remaining;
  bool get isRunning => _ticker != null;
  bool get isFinished => _finished;

  /// Avvia (o riprende) il conto alla rovescia.
  void start() {
    if (_finished || _ticker != null) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
  }

  void resume() => start();

  /// Toglie [seconds] dal tempo residuo; se arriva a 0 il turno finisce.
  void applyPenalty(int seconds) {
    if (_finished) return;
    _remaining = max(0, _remaining - seconds);
    onTick(_remaining);
    if (_remaining == 0) _finish();
  }

  void dispose() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    if (_finished) return;
    _remaining = max(0, _remaining - 1);
    onTick(_remaining);
    if (_remaining == 0) _finish();
  }

  void _finish() {
    dispose();
    _finished = true;
    onFinished();
  }
}
