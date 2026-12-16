import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Selettore a pillola con segmenti: il scelto è in inchiostro con testo
/// bianco (il giallo resta riservato all'azione principale).
///
/// Ogni segmento ha la chiave `'${keyPrefix}_${value}'` (per gli enum, il
/// nome del valore).
class PillSelector<T> extends StatelessWidget {
  const PillSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.keyPrefix,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String keyPrefix;

  String _keyName(T value) => value is Enum ? value.name : '$value';

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: value == selected,
                child: GestureDetector(
                  key: Key('${keyPrefix}_${_keyName(value)}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(value),
                  child: AnimatedContainer(
                    duration: AppMotion.medium,
                    curve: AppMotion.ease,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: value == selected
                          ? AppColors.ink
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.medium,
                      style: AppTextStyles.segment.copyWith(
                        color: value == selected
                            ? AppColors.surface
                            : AppColors.ink,
                      ),
                      child: Text(label),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
