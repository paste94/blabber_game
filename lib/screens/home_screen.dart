import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_settings.dart';
import '../providers/game_controller.dart';
import '../providers/settings_provider.dart';
import '../providers/words_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/pill_selector.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/team_dot.dart';
import 'game_flow_screen.dart';
import 'info_screen.dart';

/// Configurazione della partita: nomi squadre, fine partita, audio.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return Scaffold(
      body: SafeArea(
        child: switch (settings) {
          AsyncData(:final value) => _SettingsForm(initial: value),
          AsyncError() => const _SettingsForm(initial: GameSettings()),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _SettingsForm extends ConsumerStatefulWidget {
  const _SettingsForm({required this.initial});

  final GameSettings initial;

  @override
  ConsumerState<_SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends ConsumerState<_SettingsForm> {
  late GameSettings _settings = widget.initial;
  late final _teamA = TextEditingController(text: widget.initial.teamAName);
  late final _teamB = TextEditingController(text: widget.initial.teamBName);
  bool _starting = false;

  @override
  void dispose() {
    _teamA.dispose();
    _teamB.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() => _starting = true);
    final settings = _settings.copyWith(
      teamAName: _teamA.text.trim(),
      teamBName: _teamB.text.trim(),
    );
    try {
      await ref.read(settingsProvider.notifier).save(settings);
      final words = await ref.read(wordsProvider.future);
      ref.read(gameControllerProvider.notifier).newGame(settings, words);
      if (!mounted) return;
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const GameFlowScreen()));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossibile avviare la partita: $error')),
      );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  void _update(GameSettings settings) => setState(() => _settings = settings);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          // Contenuto centrato nello spazio libero; scorre solo se non entra
          // (schermi bassi o tastiera aperta).
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.padding,
                AppSizes.padding,
                AppSizes.padding,
                0,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSizes.padding,
                ),
                child: IntrinsicHeight(child: _form()),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSizes.padding),
          child: BigButton(
            key: const Key('startButton'),
            label: 'INIZIA',
            icon: Icons.play_arrow_rounded,
            onPressed: _starting ? null : _start,
          ),
        ),
      ],
    );
  }

  Widget _form() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: RoundIconButton(
            key: const Key('infoButton'),
            icon: Icons.info_outline_rounded,
            semanticLabel: 'Regolamento e informazioni',
            color: AppColors.surface,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const InfoScreen())),
          ),
        ),
        // Distanza fissa: i pallini del logo sporgono sopra il fumetto.
        const SizedBox(height: AppSizes.gap),
        const Spacer(),
        const Center(child: _Logo()),
        const Spacer(),
        // Respiro tra intestazione e contenuto.
        const SizedBox(height: AppSizes.padding + 16),
        Text('SQUADRE', style: AppTextStyles.label),
        const SizedBox(height: 8),
        _TeamNameField(
          key: const Key('teamAField'),
          controller: _teamA,
          hint: GameSettings.defaultTeamAName,
          badge: 'A',
          colors: AppColors.teamAColors,
        ),
        const SizedBox(height: 12),
        _TeamNameField(
          key: const Key('teamBField'),
          controller: _teamB,
          hint: GameSettings.defaultTeamBName,
          badge: 'B',
          colors: AppColors.teamBColors,
        ),
        const SizedBox(height: AppSizes.padding),
        Text('FINE PARTITA', style: AppTextStyles.label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(AppSizes.gap),
          decoration: AppDecorations.panel(radius: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PillSelector<EndMode>(
                keyPrefix: 'endMode',
                options: const [
                  (EndMode.manual, 'Manuale'),
                  (EndMode.targetScore, 'Punti'),
                  (EndMode.targetTurns, 'Turni'),
                ],
                selected: _settings.endMode,
                onChanged: (mode) => _update(_settings.copyWith(endMode: mode)),
              ),
              const SizedBox(height: AppSizes.gap),
              AnimatedSize(
                duration: AppMotion.medium,
                curve: AppMotion.ease,
                alignment: Alignment.topCenter,
                child: _EndModeDetails(settings: _settings, onChanged: _update),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.gap),
        _SoundToggle(
          value: _settings.soundEnabled,
          onChanged: (value) =>
              _update(_settings.copyWith(soundEnabled: value)),
        ),
        const Spacer(),
      ],
    );
  }
}

/// Logo: "BLABBER" in un fumetto giallo, come l'icona dell'app.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.035,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 10),
            decoration: AppDecorations.panel(
              color: AppColors.accent,
              borderWidth: AppSizes.border,
              radius: 28,
            ),
            child: Text(
              'BLABBER',
              style: AppTextStyles.title.copyWith(fontSize: 42),
            ),
          ),
          // Punta del fumetto.
          Positioned(
            left: 36,
            bottom: -14,
            child: CustomPaint(
              size: const Size(26, 18),
              painter: _BubbleTailPainter(),
            ),
          ),
          Positioned(
            right: -8,
            top: -8,
            child: Row(
              children: [
                TeamDot(color: AppColors.teamAColors.base, size: 18),
                const SizedBox(width: 4),
                TeamDot(color: AppColors.teamBColors.base, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Triangolo giallo bordato d'inchiostro sotto il fumetto del logo.
class _BubbleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.15, size.height)
      ..lineTo(size.width, 0);
    canvas
      ..drawPath(path, Paint()..color = AppColors.accent)
      ..drawPath(
        path,
        Paint()
          ..color = AppColors.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.border
          ..strokeJoin = StrokeJoin.round,
      );
    // Copre il bordo del fumetto dove si attacca la punta.
    canvas.drawRect(
      Rect.fromLTWH(
        AppSizes.border / 2,
        -AppSizes.border - 1,
        size.width - AppSizes.border * 1.5,
        AppSizes.border + 1.5,
      ),
      Paint()..color = AppColors.accent,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// "Tessera" della squadra: fondo tenue, badge con la lettera, nome.
class _TeamNameField extends StatelessWidget {
  const _TeamNameField({
    super.key,
    required this.controller,
    required this.hint,
    required this.badge,
    required this.colors,
  });

  final TextEditingController controller;
  final String hint;
  final String badge;
  final TeamColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: 12, right: 16),
      decoration: AppDecorations.panel(color: colors.soft, radius: 20),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.base,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.ink, width: 2),
            ),
            child: Text(badge, style: AppTextStyles.rowTitle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              style: AppTextStyles.field.copyWith(color: colors.strong),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.field.copyWith(
                  color: colors.strong.withValues(alpha: 0.4),
                ),
                counterText: '',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
          ),
          Icon(Icons.edit_rounded, size: 20, color: colors.strong),
        ],
      ),
    );
  }
}

class _EndModeDetails extends StatelessWidget {
  const _EndModeDetails({required this.settings, required this.onChanged});

  final GameSettings settings;
  final ValueChanged<GameSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    return switch (settings.endMode) {
      EndMode.manual => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_outline_rounded,
              size: 20,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Terminate quando volete, a fine giro (stesso numero di turni).',
              style: AppTextStyles.caption,
            ),
          ),
        ],
      ),
      EndMode.targetScore => _Stepper(
        label: 'Punti per vincere',
        value: settings.targetScore,
        min: GameSettings.minTargetScore,
        max: GameSettings.maxTargetScore,
        step: 5,
        onChanged: (v) => onChanged(settings.copyWith(targetScore: v)),
      ),
      EndMode.targetTurns => _Stepper(
        label: 'Turni per squadra',
        value: settings.turnsPerTeam,
        min: GameSettings.minTurnsPerTeam,
        max: GameSettings.maxTurnsPerTeam,
        onChanged: (v) => onChanged(settings.copyWith(turnsPerTeam: v)),
      ),
    };
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.rowTitle.copyWith(fontSize: 18),
          ),
        ),
        RoundIconButton(
          key: const Key('stepperMinus'),
          icon: Icons.remove_rounded,
          semanticLabel: 'Diminuisci',
          onPressed: value > min
              ? () => onChanged((value - step).clamp(min, max))
              : null,
        ),
        SizedBox(
          width: 64,
          child: Text(
            '$value',
            key: const Key('stepperValue'),
            textAlign: TextAlign.center,
            style: AppTextStyles.heading,
          ),
        ),
        RoundIconButton(
          key: const Key('stepperPlus'),
          icon: Icons.add_rounded,
          semanticLabel: 'Aumenta',
          onPressed: value < max
              ? () => onChanged((value + step).clamp(min, max))
              : null,
        ),
      ],
    );
  }
}

/// Riga compatta per gli effetti sonori.
class _SoundToggle extends StatelessWidget {
  const _SoundToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        children: [
          Icon(
            value ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            color: AppColors.ink,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Effetti sonori',
              style: AppTextStyles.rowTitle.copyWith(fontSize: 18),
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
