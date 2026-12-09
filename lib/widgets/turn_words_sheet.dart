import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/played_word.dart';
import '../providers/game_controller.dart';
import '../theme/app_theme.dart';

/// Apre il pannello con le parole del turno appena giocato.
Future<void> showTurnWordsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radius),
      ),
    ),
    builder: (_) => const TurnWordsSheet(),
  );
}

/// Parole del turno con l'esito. Toccando OK/ERRORE si corregge un
/// tocco sbagliato: cambiano i punti e il tempo del prossimo turno.
class TurnWordsSheet extends ConsumerWidget {
  const TurnWordsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameControllerProvider);
    final words = game.turn.words;
    final team = game.activeTeam;
    final controller = ref.read(gameControllerProvider.notifier);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.padding,
              AppSizes.gap,
              AppSizes.padding,
              4,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text('PAROLE DEL TURNO', style: AppTextStyles.label),
                ),
                Text(
                  '${game.turn.points} ${game.turn.points == 1 ? 'punto' : 'punti'}',
                  key: const Key('sheetPoints'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.accent,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSizes.padding),
            child: Text(
              'Tocco sbagliato? Tocca OK o ERRORE per correggerlo.',
              style: TextStyle(fontSize: 16, color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: words.isEmpty
                ? const Center(
                    child: Text(
                      'Nessuna parola in questo turno.',
                      style: AppTextStyles.body,
                    ),
                  )
                : ListView.separated(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.padding,
                      vertical: 8,
                    ),
                    itemCount: words.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _WordRow(
                      key: Key('wordRow$index'),
                      word: words[index],
                      onToggle: () {
                        HapticFeedback.selectionClick();
                        controller.toggleWord(index);
                      },
                    ),
                  ),
          ),
          if (team.timeAdjustmentSeconds != 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.padding),
              child: Text(
                'Prossimo turno di ${team.name}: ${team.nextTurnSeconds} secondi '
                '(${team.timeAdjustmentSeconds > 0 ? '+' : ''}'
                '${team.timeAdjustmentSeconds})',
                key: const Key('sheetTimeAdjustment'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppColors.accent),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.padding),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                key: const Key('closeWordsSheet'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'FATTO',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordRow extends StatelessWidget {
  const _WordRow({super.key, required this.word, required this.onToggle});

  final PlayedWord word;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSizes.radius / 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word.card.word.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onBackground,
                  ),
                ),
                Text(
                  [
                    'max ${word.card.wordLimit} '
                        '${word.card.wordLimit == 1 ? 'parola' : 'parole'}',
                    if (word.isCorrected) 'corretta',
                  ].join(' · '),
                  style: TextStyle(
                    fontSize: 14,
                    color: word.isCorrected
                        ? AppColors.accent
                        : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _OutcomeChip(
            outcome: word.outcome,
            onTap: word.isEditable ? onToggle : null,
          ),
        ],
      ),
    );
  }
}

class _OutcomeChip extends StatelessWidget {
  const _OutcomeChip({required this.outcome, this.onTap});

  final WordOutcome outcome;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (outcome) {
      WordOutcome.correct => ('OK', AppColors.correct, Icons.check_rounded),
      WordOutcome.error => ('ERRORE', AppColors.error, Icons.close_rounded),
      WordOutcome.unfinished => (
        'NON CONCLUSA',
        AppColors.surface,
        Icons.timer_off_outlined,
      ),
    };
    final editable = onTap != null;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppSizes.radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        onTap: onTap,
        child: Container(
          // Larghezza fissa: OK ed ERRORE allineati in colonna.
          width: 150,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: editable ? Colors.white : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      color: editable ? Colors.white : AppColors.muted,
                    ),
                  ),
                ),
              ),
              if (editable) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.swap_horiz_rounded,
                  size: 18,
                  color: Colors.white70,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
