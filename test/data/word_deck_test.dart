import 'dart:math';

import 'package:blabber/data/word_deck.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final words = List.generate(30, (i) => 'parola$i');

  test('nessuna ripetizione finché il mazzo non è esaurito', () {
    final deck = WordDeck(words, random: Random(1));
    final drawn = [for (var i = 0; i < words.length; i++) deck.draw().word];
    expect(drawn.toSet().length, words.length);
    expect(drawn.toSet(), words.toSet());
    expect(deck.remaining, 0);
  });

  test('a mazzo esaurito rimescola e ricomincia senza ripetizioni', () {
    final deck = WordDeck(words, random: Random(2));
    for (var i = 0; i < words.length; i++) {
      deck.draw();
    }
    final second = [for (var i = 0; i < words.length; i++) deck.draw().word];
    expect(second.toSet(), words.toSet());
  });

  test('la prima parola dopo il rimescolamento non è uguale all\'ultima', () {
    for (var seed = 0; seed < 200; seed++) {
      final deck = WordDeck(['uno', 'due', 'tre'], random: Random(seed));
      var last = '';
      for (var i = 0; i < 3; i++) {
        last = deck.draw().word;
      }
      expect(deck.draw().word, isNot(last), reason: 'seed $seed');
    }
  });

  test('il limite di parole è sempre tra 1 e 5 e li copre tutti', () {
    final deck = WordDeck(words, random: Random(3));
    final limits = [for (var i = 0; i < 500; i++) deck.draw().wordLimit];
    expect(limits.every((l) => l >= 1 && l <= 5), isTrue);
    expect(limits.toSet(), {1, 2, 3, 4, 5});
  });

  test('stesso seed, stessa sequenza', () {
    final a = WordDeck(words, random: Random(42));
    final b = WordDeck(words, random: Random(42));
    for (var i = 0; i < 50; i++) {
      expect(a.draw(), b.draw());
    }
  });

  test('mazzo con una sola parola', () {
    final deck = WordDeck(['solo'], random: Random(0));
    expect(deck.draw().word, 'solo');
    expect(deck.draw().word, 'solo');
  });

  test('mazzo vuoto: errore', () {
    expect(() => WordDeck(const []), throwsArgumentError);
  });
}
