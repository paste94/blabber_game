import 'dart:io';

import 'package:blabber/data/word_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parseWords', () {
    test('rimuove spazi, voci vuote, non stringhe e duplicati', () {
      final words = parseWords('[" Pizza ", "pizza", "", "  ", 3, "Gelato"]');
      expect(words, ['Pizza', 'Gelato']);
    });

    test('rifiuta un JSON che non è una lista', () {
      expect(() => parseWords('{"a": 1}'), throwsFormatException);
    });
  });

  test('il file asset si carica e ha almeno 150 parole valide', () async {
    final words = await const WordRepository().load();
    // Nessun massimo: la lista si può estendere con parole custom.
    expect(words.length, greaterThanOrEqualTo(150));
  });

  test('il file asset non contiene duplicati né voci vuote', () {
    final raw = File('assets/words-ita.json').readAsStringSync();
    final parsed = parseWords(raw);
    final rawCount = RegExp(r'"[^"]*"').allMatches(raw).length;
    expect(parsed.length, rawCount);
  });

  test('il percorso dell\'asset è quello registrato', () async {
    final raw = await rootBundle.loadString(WordRepository.defaultAssetPath);
    expect(raw, isNotEmpty);
  });
}
