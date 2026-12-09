import 'package:blabber/providers/countdown_timer.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<int> ticks;
  late int finishedCount;

  CountdownTimer makeTimer([int seconds = 60]) => CountdownTimer(
    seconds: seconds,
    onTick: ticks.add,
    onFinished: () => finishedCount++,
  );

  setUp(() {
    ticks = [];
    finishedCount = 0;
  });

  test('scala di un secondo alla volta', () {
    fakeAsync((async) {
      final timer = makeTimer()..start();
      async.elapse(const Duration(seconds: 3));
      expect(ticks, [59, 58, 57]);
      expect(timer.remainingSeconds, 57);
      expect(finishedCount, 0);
    });
  });

  test('finisce a 0 dopo 60 secondi e non va oltre', () {
    fakeAsync((async) {
      final timer = makeTimer()..start();
      async.elapse(const Duration(seconds: 60));
      expect(timer.remainingSeconds, 0);
      expect(timer.isFinished, isTrue);
      expect(timer.isRunning, isFalse);
      expect(finishedCount, 1);

      async.elapse(const Duration(seconds: 10));
      expect(ticks.length, 60);
      expect(ticks.last, 0);
      expect(finishedCount, 1);
    });
  });

  test('la penalità toglie 5 secondi', () {
    fakeAsync((async) {
      final timer = makeTimer()..start();
      async.elapse(const Duration(seconds: 10));
      timer.applyPenalty(5);
      expect(timer.remainingSeconds, 45);
      expect(ticks.last, 45);
      expect(finishedCount, 0);

      async.elapse(const Duration(seconds: 1));
      expect(timer.remainingSeconds, 44);
    });
  });

  for (final remaining in [5, 3, 1]) {
    test('penalità con $remaining s residui: 0 e fine immediata', () {
      fakeAsync((async) {
        final timer = makeTimer()..start();
        async.elapse(Duration(seconds: 60 - remaining));
        expect(timer.remainingSeconds, remaining);

        timer.applyPenalty(5);
        expect(timer.remainingSeconds, 0);
        expect(ticks.last, 0);
        expect(ticks.every((t) => t >= 0), isTrue);
        expect(timer.isFinished, isTrue);
        expect(finishedCount, 1);

        async.elapse(const Duration(seconds: 5));
        expect(finishedCount, 1);
        expect(ticks.last, 0);
      });
    });
  }

  test('penalità a timer finito: nessun effetto', () {
    fakeAsync((async) {
      final timer = makeTimer(2)..start();
      async.elapse(const Duration(seconds: 2));
      timer.applyPenalty(5);
      expect(timer.remainingSeconds, 0);
      expect(finishedCount, 1);
    });
  });

  test('pausa e ripresa congelano il tempo', () {
    fakeAsync((async) {
      final timer = makeTimer()..start();
      async.elapse(const Duration(seconds: 5));
      timer.pause();
      async.elapse(const Duration(seconds: 30));
      expect(timer.remainingSeconds, 55);
      expect(timer.isRunning, isFalse);

      timer.resume();
      async.elapse(const Duration(seconds: 5));
      expect(timer.remainingSeconds, 50);
    });
  });

  test('start ripetuto non accelera il timer', () {
    fakeAsync((async) {
      final timer = makeTimer()
        ..start()
        ..start();
      async.elapse(const Duration(seconds: 3));
      expect(timer.remainingSeconds, 57);
    });
  });

  test('dispose ferma i tick', () {
    fakeAsync((async) {
      final timer = makeTimer()..start();
      async.elapse(const Duration(seconds: 2));
      timer.dispose();
      async.elapse(const Duration(seconds: 10));
      expect(timer.remainingSeconds, 58);
      expect(finishedCount, 0);
    });
  });
}
