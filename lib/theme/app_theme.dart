import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/team.dart';

/// Colori di una squadra.
class TeamColors {
  const TeamColors({
    required this.base,
    required this.strong,
    required this.soft,
    required this.on,
  });

  /// Colore pieno della squadra: riempimenti, cornici, barre.
  final Color base;

  /// Variante scura per testo e pulsanti con testo bianco (contrasto alto).
  final Color strong;

  /// Tinta tenue per sfondi (pillole, evidenziazioni).
  final Color soft;

  /// Testo sopra [base].
  final Color on;
}

/// Palette "Warm Tabletop" pastello: crema caldo, carte bianche, inchiostro
/// scuro. I riempimenti sono tenui e portano testo [ink] sopra: contrasto
/// alto senza colori sparati.
abstract final class AppColors {
  static const background = Color(0xFFFDF6EC);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFF3EADF);

  /// Inchiostro: testo principale, bordi e ombre nette.
  static const ink = Color(0xFF2A2320);
  static const onBackground = ink;
  static const muted = Color(0xFF75685F);

  /// Giallo burro: azione principale e medaglione del limite.
  static const accent = Color(0xFFFFD36E);
  static const onAccent = ink;

  /// Senape scuro per testo su crema/bianco.
  static const accentText = Color(0xFF946200);

  /// Verde menta (riempimenti) e variante scura per il testo.
  static const success = Color(0xFF8EDBAE);
  static const successText = Color(0xFF1F7A4D);
  static const onSuccess = ink;

  /// Rosso corallo pastello (riempimenti) e variante scura per il testo.
  static const error = Color(0xFFFF9B95);
  static const errorText = Color(0xFFC0333D);
  static const onError = ink;

  static const teamAColors = TeamColors(
    base: Color(0xFFFFA8A3), // corallo pastello
    strong: Color(0xFFC2414A),
    soft: Color(0xFFFFE9E6),
    on: ink,
  );
  static const teamBColors = TeamColors(
    base: Color(0xFF8ED0F0), // azzurro pastello
    strong: Color(0xFF2B78A3),
    soft: Color(0xFFE3F3FB),
    on: ink,
  );

  static TeamColors teamColors(TeamId id) =>
      id == TeamId.a ? teamAColors : teamBColors;

  /// Colore leggibile della squadra, per il testo.
  static Color team(TeamId id) => teamColors(id).strong;
}

/// Dimensioni ricorrenti.
abstract final class AppSizes {
  static const double padding = 24;
  static const double gap = 16;
  static const double radius = 24;
  static const double border = 3;
  static const double shadow = 4;
  static const double bigButtonHeight = 88;
  static const double actionButtonHeight = 120;
}

/// Grammatica visiva:
/// - [raised]: bordo spesso e ombra netta in basso → **si può premere**.
/// - [panel]: bordo sottile, nessuna ombra → contenitore o informazione.
/// - [pill]: etichette e stati.
abstract final class AppDecorations {
  /// Superficie premibile (pulsanti). L'ombra sta sempre sotto.
  static BoxDecoration raised({
    Color color = AppColors.surface,
    double depth = 6,
    double radius = AppSizes.radius,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.ink, width: AppSizes.border),
      boxShadow: [
        if (depth > 0)
          BoxShadow(color: AppColors.ink, offset: Offset(0, depth)),
      ],
    );
  }

  /// Pannello piatto per contenuti e informazioni.
  static BoxDecoration panel({
    Color color = AppColors.surface,
    Color borderColor = AppColors.ink,
    double borderWidth = 2,
    double radius = AppSizes.radius,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
    );
  }

  static BoxDecoration pill({
    required Color color,
    Color borderColor = AppColors.ink,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: borderColor, width: 2),
    );
  }
}

/// Durate e curve comuni, per animazioni coerenti e morbide.
abstract final class AppMotion {
  static const fast = Duration(milliseconds: 120);
  static const medium = Duration(milliseconds: 300);
  static const flash = Duration(milliseconds: 450);
  static const float = Duration(milliseconds: 900);
  static const ease = Curves.easeOutCubic;
  static const pop = Curves.easeOutBack;
}

/// Stili di testo in Fredoka (incluso negli asset).
abstract final class AppTextStyles {
  static TextStyle _fredoka(
    double size,
    FontWeight weight, {
    Color color = AppColors.ink,
    double? letterSpacing,
    double? height,
    List<FontFeature>? features,
  }) => GoogleFonts.fredoka(
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: features,
  );

  static final title = _fredoka(56, FontWeight.w700, letterSpacing: 2);
  static final heading = _fredoka(32, FontWeight.w700, height: 1.15);
  static final body = _fredoka(20, FontWeight.w500, color: AppColors.muted);
  static final label = _fredoka(
    16,
    FontWeight.w600,
    color: AppColors.muted,
    letterSpacing: 1.5,
  );

  /// La parola da indovinare: l'elemento dominante.
  static final word = _fredoka(
    48,
    FontWeight.w700,
    letterSpacing: -1,
    height: 1.05,
  );

  /// Numero grande del riepilogo ("+3").
  static final wordLimit = _fredoka(96, FontWeight.w700, height: 1);

  /// Numero dentro il medaglione del limite.
  static final limitNumber = _fredoka(88, FontWeight.w700, height: 0.95);
  static final limitCaption = _fredoka(
    15,
    FontWeight.w700,
    letterSpacing: 2,
    height: 1,
  );

  /// Indici d'angolo della carta.
  static final cardIndex = _fredoka(28, FontWeight.w700, height: 1);

  static final timer = _fredoka(
    64,
    FontWeight.w700,
    height: 1,
    features: const [FontFeature.tabularFigures()],
  );
  static final score = _fredoka(52, FontWeight.w700, height: 1);
  static final button = _fredoka(28, FontWeight.w700, letterSpacing: 1.5);

  /// Badge flottanti "+1" e "-5s".
  static final delta = _fredoka(26, FontWeight.w700, height: 1);

  /// Testo secondario piccolo (descrizioni, note).
  static final caption = _fredoka(16, FontWeight.w500, color: AppColors.muted);
  static final small = _fredoka(14, FontWeight.w500, color: AppColors.muted);

  /// Testo dei campi e delle righe in evidenza.
  static final field = _fredoka(22, FontWeight.w700);
  static final rowTitle = _fredoka(20, FontWeight.w700);

  /// Etichette di chip e segmenti.
  static final chip = _fredoka(15, FontWeight.w700, letterSpacing: 1);
  static final segment = _fredoka(17, FontWeight.w700);
}

abstract final class AppTheme {
  /// Barre di sistema nel colore dello sfondo, icone scure.
  static const systemOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.background,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: AppColors.background,
  );

  static ThemeData get light {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.ink,
          onPrimary: AppColors.surface,
          secondaryContainer: AppColors.accent,
          onSecondaryContainer: AppColors.ink,
          surface: AppColors.surface,
          onSurface: AppColors.ink,
          error: AppColors.errorText,
          onError: AppColors.surface,
          outline: AppColors.ink,
        );
    const inkBorder = BorderSide(color: AppColors.ink, width: AppSizes.border);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.fredokaTextTheme(
        base.textTheme,
      ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.ink,
        selectionColor: AppColors.accent,
        selectionHandleColor: AppColors.ink,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.surfaceMuted,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(AppColors.ink),
        trackOutlineWidth: const WidgetStatePropertyAll(2),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.ink,
          textStyle: AppTextStyles.chip,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        titleTextStyle: AppTextStyles.heading.copyWith(fontSize: 24),
        contentTextStyle: AppTextStyles.caption.copyWith(fontSize: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
          side: inkBorder,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radius),
          ),
          side: inkBorder,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
