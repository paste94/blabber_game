import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_settings.dart';
import '../providers/game_controller.dart';
import '../providers/settings_provider.dart';
import '../providers/words_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import 'game_flow_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.padding),
            children: [
              const SizedBox(height: AppSizes.gap),
              const Center(child: Text('BLABBER', style: AppTextStyles.title)),
              const SizedBox(height: AppSizes.padding * 1.5),
              const Text('SQUADRE', style: AppTextStyles.label),
              const SizedBox(height: 8),
              _TeamNameField(
                controller: _teamA,
                hint: GameSettings.defaultTeamAName,
                color: AppColors.teamA,
              ),
              const SizedBox(height: 12),
              _TeamNameField(
                controller: _teamB,
                hint: GameSettings.defaultTeamBName,
                color: AppColors.teamB,
              ),
              const SizedBox(height: AppSizes.padding),
              const Text('FINE PARTITA', style: AppTextStyles.label),
              const SizedBox(height: 8),
              SegmentedButton<EndMode>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: EndMode.manual, label: Text('Manuale')),
                  ButtonSegment(
                    value: EndMode.targetScore,
                    label: Text('Punti'),
                  ),
                  ButtonSegment(
                    value: EndMode.targetTurns,
                    label: Text('Turni'),
                  ),
                ],
                selected: {_settings.endMode},
                onSelectionChanged: (selection) => setState(
                  () =>
                      _settings = _settings.copyWith(endMode: selection.first),
                ),
              ),
              const SizedBox(height: 12),
              _EndModeDetails(
                settings: _settings,
                onChanged: (s) => setState(() => _settings = s),
              ),
              const SizedBox(height: AppSizes.gap),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Effetti sonori',
                  style: TextStyle(fontSize: 20),
                ),
                value: _settings.soundEnabled,
                onChanged: (value) => setState(
                  () => _settings = _settings.copyWith(soundEnabled: value),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSizes.padding),
          child: BigButton(
            key: const Key('startButton'),
            label: 'INIZIA',
            onPressed: _starting ? null : _start,
          ),
        ),
      ],
    );
  }
}

class _TeamNameField extends StatelessWidget {
  const _TeamNameField({
    required this.controller,
    required this.hint,
    required this.color,
  });

  final TextEditingController controller;
  final String hint;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLength: 20,
      textCapitalization: TextCapitalization.words,
      style: TextStyle(fontSize: 22, color: color, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        prefixIcon: Icon(Icons.groups_rounded, color: color),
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
      EndMode.manual => const Text(
        'Terminate quando volete, a fine giro (stesso numero di turni).',
        style: AppTextStyles.body,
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
        Expanded(child: Text(label, style: AppTextStyles.body)),
        IconButton.filledTonal(
          iconSize: 32,
          onPressed: value > min
              ? () => onChanged((value - step).clamp(min, max))
              : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 72,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTextStyles.heading,
          ),
        ),
        IconButton.filledTonal(
          iconSize: 32,
          onPressed: value < max
              ? () => onChanged((value + step).clamp(min, max))
              : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
