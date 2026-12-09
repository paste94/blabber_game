import 'package:flutter/material.dart';

import '../models/team.dart';

/// Colori dell'app: sfondo scuro e colori pieni per un contrasto elevato.
abstract final class AppColors {
  static const background = Color(0xFF101418);
  static const surface = Color(0xFF1E252D);
  static const onBackground = Colors.white;
  static const muted = Color(0xFFB0BAC5);

  static const correct = Color(0xFF2EB85C);
  static const error = Color(0xFFE53935);
  static const accent = Color(0xFFFFC928);
  static const onAccent = Color(0xFF101418);

  static const teamA = Color(0xFF3D8BFF);
  static const teamB = Color(0xFFFF8A3D);

  static Color team(TeamId id) => id == TeamId.a ? teamA : teamB;
}

/// Dimensioni ricorrenti.
abstract final class AppSizes {
  static const double padding = 24;
  static const double gap = 16;
  static const double radius = 24;
  static const double bigButtonHeight = 88;
  static const double actionButtonHeight = 120;
}

/// Stili di testo: molto grandi per la parola, il limite e il timer.
abstract final class AppTextStyles {
  static const title = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w900,
    letterSpacing: 4,
    color: AppColors.accent,
  );
  static const heading = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w800,
    color: AppColors.onBackground,
    height: 1.15,
  );
  static const body = TextStyle(fontSize: 20, color: AppColors.muted);
  static const label = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: AppColors.muted,
  );
  static const word = TextStyle(
    fontSize: 64,
    fontWeight: FontWeight.w900,
    color: AppColors.onBackground,
    height: 1.1,
  );
  static const wordLimit = TextStyle(
    fontSize: 112,
    fontWeight: FontWeight.w900,
    color: AppColors.accent,
    height: 1,
  );
  static const timer = TextStyle(
    fontSize: 80,
    fontWeight: FontWeight.w900,
    color: AppColors.onBackground,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static const score = TextStyle(
    fontSize: 56,
    fontWeight: FontWeight.w900,
    color: AppColors.onBackground,
    height: 1,
  );
  static const button = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w900,
    letterSpacing: 2,
  );
}

abstract final class AppTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
      surface: AppColors.surface,
      primary: AppColors.accent,
      onPrimary: AppColors.onAccent,
      error: AppColors.error,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius / 2),
          borderSide: BorderSide.none,
        ),
      ),
      dialogTheme: const DialogThemeData(backgroundColor: AppColors.surface),
    );
  }
}
