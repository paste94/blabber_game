import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/played_word.dart';
import '../providers/game_controller.dart';
import '../theme/app_theme.dart';
import 'big_button.dart';

/// Apre il pannello con le parole del turno appena giocato.
Future<void> showTurnWordsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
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
              color: AppColors.ink,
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
                Expanded(
                  child: Text('PAROLE DEL TURNO', style: AppTextStyles.label),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: AppDecorations.pill(color: AppColors.accent),
                  child: Text(
                    '${game.turn.points} ${game.turn.points == 1 ? 'punto' : 'punti'}',
                    key: const Key('sheetPoints'),
                    style: AppTextStyles.chip.copyWith(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.padding,
              4,
              AppSizes.padding,
              0,
            ),
            child: Text(
              'Tocco sbagliato? Tocca OK o ERRORE per correggerlo.',
              style: AppTextStyles.caption,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: words.isEmpty
                ? Center(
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
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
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
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.accentText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.padding),
            child: BigButton(
              key: const Key('closeWordsSheet'),
              label: 'FATTO',
              height: 64,
              onPressed: () => Navigator.of(context).pop(),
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
      decoration: AppDecorations.panel(
        color: AppColors.background,
        borderWidth: 2,
        radius: 16,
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
                  style: AppTextStyles.rowTitle,
                ),
                Text(
                  [
                    'max ${word.card.wordLimit} '
                        '${word.card.wordLimit == 1 ? 'parola' : 'parole'}',
                    if (word.isCorrected) 'corretta',
                  ].join(' · '),
                  style: AppTextStyles.small.copyWith(
                    color: word.isCorrected
                        ? AppColors.accentText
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
      WordOutcome.correct => ('OK', AppColors.success, Icons.check_rounded),
      WordOutcome.error => ('ERRORE', AppColors.error, Icons.close_rounded),
      WordOutcome.unfinished => (
        'NON CONCLUSA',
        AppColors.surfaceMuted,
        Icons.timer_off_outlined,
      ),
    };
    final editable = onTap != null;
    final foreground = editable ? AppColors.ink : AppColors.muted;
    return Semantics(
      button: editable,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.ease,
          // Larghezza fissa: OK ed ERRORE allineati in colonna.
          width: 150,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration:
              AppDecorations.pill(
                color: color,
                borderColor: editable ? AppColors.ink : AppColors.muted,
              ).copyWith(
                boxShadow: [
                  if (editable)
                    const BoxShadow(color: AppColors.ink, offset: Offset(0, 3)),
                ],
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: AppTextStyles.chip.copyWith(color: foreground),
                  ),
                ),
              ),
              if (editable) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 18,
                  color: AppColors.ink.withValues(alpha: 0.6),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
