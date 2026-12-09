import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/word_repository.dart';

/// Generatore casuale condiviso; nei test si sostituisce con uno con seed.
final randomProvider = Provider<Random>((ref) => Random());

/// Lista delle parole caricata dagli asset.
final wordsProvider = FutureProvider<List<String>>(
  (ref) => const WordRepository().load(),
);
