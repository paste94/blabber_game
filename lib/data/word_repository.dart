import 'dart:convert';

import 'package:flutter/services.dart';

/// Carica le parole dal file JSON negli asset.
class WordRepository {
  const WordRepository({AssetBundle? bundle, this.assetPath = defaultAssetPath})
    : _bundle = bundle;

  static const String defaultAssetPath = 'assets/words-ita.json';

  final AssetBundle? _bundle;
  final String assetPath;

  Future<List<String>> load() async {
    final raw = await (_bundle ?? rootBundle).loadString(assetPath);
    return parseWords(raw);
  }
}

/// Legge una lista JSON di stringhe: rimuove spazi, voci vuote e duplicati
/// (senza distinguere maiuscole/minuscole), mantenendo l'ordine.
List<String> parseWords(String rawJson) {
  final decoded = jsonDecode(rawJson);
  if (decoded is! List) {
    throw const FormatException('Il file parole deve contenere una lista.');
  }
  final seen = <String>{};
  final words = <String>[];
  for (final item in decoded) {
    if (item is! String) continue;
    final word = item.trim();
    if (word.isEmpty) continue;
    if (seen.add(word.toLowerCase())) words.add(word);
  }
  return words;
}
