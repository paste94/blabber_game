import 'dart:async';

import 'package:google_fonts/google_fonts.dart';

/// Eseguito da `flutter test` prima di ogni file di test: i font vengono
/// letti dagli asset, mai scaricati.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  await testMain();
}
