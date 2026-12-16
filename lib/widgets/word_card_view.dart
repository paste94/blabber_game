import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/word_card.dart';
import '../theme/app_theme.dart';

/// La parola del turno come una carta da gioco: cornice nel colore della
/// squadra, indici d'angolo con il limite e medaglione senape al centro.
class WordCardView extends StatelessWidget {
  const WordCardView({super.key, required this.card, required this.colors});

  final WordCard card;
  final TeamColors colors;

  @override
  Widget build(BuildContext context) {
    // Due carte storte sotto: un mazzo sul tavolo, non un pulsante.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (angle, dx) in const [(0.03, 6.0), (-0.02, -4.0)])
          Positioned.fill(
            child: Transform.translate(
              offset: Offset(dx, 6),
              child: Transform.rotate(
                angle: angle,
                child: DecoratedBox(
                  decoration: AppDecorations.panel(
                    color: AppColors.surfaceMuted,
                  ),
                ),
              ),
            ),
          ),
        _face(),
      ],
    );
  }

  Widget _face() {
    return Container(
      width: double.infinity,
      decoration: AppDecorations.panel(borderWidth: AppSizes.border),
      padding: const EdgeInsets.all(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radius - 8),
          border: Border.all(color: colors.base, width: AppSizes.border),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final medallion = math.min(150.0, constraints.maxHeight * 0.42);
            return Stack(
              children: [
                Positioned(
                  top: 12,
                  left: 14,
                  child: _CornerIndex(limit: card.wordLimit, colors: colors),
                ),
                Positioned(
                  bottom: 12,
                  right: 14,
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: _CornerIndex(limit: card.wordLimit, colors: colors),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 44,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            card.word.toUpperCase(),
                            key: const Key('word'),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: AppTextStyles.word,
                          ),
                        ),
                        SizedBox(height: medallion * 0.18),
                        _LimitMedallion(limit: card.wordLimit, size: medallion),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Il "valore" della carta negli angoli, come su un mazzo vero.
class _CornerIndex extends StatelessWidget {
  const _CornerIndex({required this.limit, required this.colors});

  final int limit;
  final TeamColors colors;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$limit',
            style: AppTextStyles.cardIndex.copyWith(color: colors.strong),
          ),
          const SizedBox(height: 2),
          Icon(Icons.chat_bubble_rounded, size: 14, color: colors.base),
        ],
      ),
    );
  }
}

/// Medaglione del limite: grande, senape, impossibile da non notare.
class _LimitMedallion extends StatelessWidget {
  const _LimitMedallion({required this.limit, required this.size});

  final int limit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final caption = AppTextStyles.limitCaption;
    return Semantics(
      label: 'Massimo $limit ${limit == 1 ? 'parola' : 'parole'}',
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(color: AppColors.ink, width: 4),
          ),
        ),
        padding: EdgeInsets.all(size * 0.12),
        child: FittedBox(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('MAX', style: caption),
              Text(
                '$limit',
                key: const Key('wordLimit'),
                style: AppTextStyles.limitNumber,
              ),
              Text(limit == 1 ? 'PAROLA' : 'PAROLE', style: caption),
            ],
          ),
        ),
      ),
    );
  }
}
