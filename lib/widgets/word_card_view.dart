import 'package:flutter/material.dart';

import '../models/word_card.dart';
import '../theme/app_theme.dart';

/// Card centrale con la parola e il limite di parole (1-5).
class WordCardView extends StatelessWidget {
  const WordCardView({super.key, required this.card});

  final WordCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              card.word.toUpperCase(),
              key: const Key('word'),
              textAlign: TextAlign.center,
              style: AppTextStyles.word,
            ),
          ),
          const SizedBox(height: AppSizes.padding),
          const Text('MAX PAROLE', style: AppTextStyles.label),
          Text(
            '${card.wordLimit}',
            key: const Key('wordLimit'),
            style: AppTextStyles.wordLimit,
          ),
        ],
      ),
    );
  }
}
