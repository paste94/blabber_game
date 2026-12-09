/// Carta da indovinare: la parola e il numero massimo di parole (1-5)
/// che il Blabber può pronunciare.
class WordCard {
  const WordCard({required this.word, required this.wordLimit})
    : assert(wordLimit >= minWordLimit && wordLimit <= maxWordLimit);

  static const int minWordLimit = 1;
  static const int maxWordLimit = 5;

  final String word;
  final int wordLimit;

  @override
  bool operator ==(Object other) =>
      other is WordCard && other.word == word && other.wordLimit == wordLimit;

  @override
  int get hashCode => Object.hash(word, wordLimit);

  @override
  String toString() => 'WordCard($word, $wordLimit)';
}
