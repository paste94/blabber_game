import 'dart:math';

import '../models/word_card.dart';

/// Mazzo di parole senza ripetizioni: una parola non riesce finché
/// non sono uscite tutte. A mazzo esaurito viene rimescolato.
class WordDeck {
  WordDeck(List<String> words, {Random? random})
    : _words = List.unmodifiable(words),
      _random = random ?? Random() {
    if (_words.isEmpty) {
      throw ArgumentError.value(words, 'words', 'Il mazzo è vuoto');
    }
  }

  final List<String> _words;
  final Random _random;
  final List<String> _pile = [];
  String? _lastWord;

  int get size => _words.length;

  /// Parole ancora da estrarre prima del prossimo rimescolamento.
  int get remaining => _pile.length;

  WordCard draw() {
    if (_pile.isEmpty) _refill();
    final word = _pile.removeLast();
    _lastWord = word;
    final limit =
        WordCard.minWordLimit +
        _random.nextInt(WordCard.maxWordLimit - WordCard.minWordLimit + 1);
    return WordCard(word: word, wordLimit: limit);
  }

  void _refill() {
    _pile
      ..addAll(_words)
      ..shuffle(_random);
    // Si estrae dalla fine: evita che la prima parola del nuovo giro
    // sia uguale all'ultima del giro precedente.
    if (_pile.length > 1 && _pile.last == _lastWord) {
      final last = _pile.removeLast();
      _pile.insert(0, last);
    }
  }
}
