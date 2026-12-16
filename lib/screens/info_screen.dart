import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/developer_info.dart';
import '../data/game_rules.dart';
import '../providers/package_info_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/pill_selector.dart';
import '../widgets/round_icon_button.dart';

enum InfoTab { rules, about }

/// Info: regolamento del gioco e About (versione, sviluppatore, licenze).
class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  InfoTab _tab = InfoTab.rules;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.padding,
                AppSizes.gap,
                AppSizes.padding,
                0,
              ),
              child: Row(
                children: [
                  RoundIconButton(
                    key: const Key('infoBack'),
                    icon: Icons.arrow_back_rounded,
                    semanticLabel: 'Indietro',
                    color: AppColors.surface,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: AppSizes.gap),
                  Text('INFO', style: AppTextStyles.heading),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.padding),
              child: PillSelector<InfoTab>(
                keyPrefix: 'infoTab',
                options: const [
                  (InfoTab.rules, 'Regolamento'),
                  (InfoTab.about, 'About'),
                ],
                selected: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.medium,
                switchInCurve: AppMotion.ease,
                switchOutCurve: AppMotion.ease,
                child: switch (_tab) {
                  InfoTab.rules => const _RulesTab(key: ValueKey('rules')),
                  InfoTab.about => const _AboutTab(key: ValueKey('about')),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RulesTab extends StatelessWidget {
  const _RulesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      key: const Key('rulesList'),
      padding: const EdgeInsets.fromLTRB(
        AppSizes.padding,
        0,
        AppSizes.padding,
        AppSizes.padding,
      ),
      itemCount: gameRules.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSizes.gap),
      itemBuilder: (context, index) => _RuleCard(section: gameRules[index]),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({required this.section});

  final RuleSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.gap),
      decoration: AppDecorations.panel(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.ink, width: 2),
                ),
                child: Icon(section.icon, size: 22, color: AppColors.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(section.title, style: AppTextStyles.rowTitle),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final point in section.points)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 10),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.ink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      point,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.ink,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AboutTab extends ConsumerWidget {
  const _AboutTab({super.key});

  static String versionLabel(AsyncValue<PackageInfo> info) => switch (info) {
    AsyncData(:final value) =>
      'Versione ${value.version} (build ${value.buildNumber})',
    AsyncError() => 'Versione non disponibile',
    _ => 'Versione…',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(packageInfoProvider);
    final contacts = [
      (Icons.person_rounded, DeveloperInfo.name),
      if (DeveloperInfo.email.isNotEmpty)
        (Icons.mail_rounded, DeveloperInfo.email),
      if (DeveloperInfo.website.isNotEmpty)
        (Icons.language_rounded, DeveloperInfo.website),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.padding,
        0,
        AppSizes.padding,
        AppSizes.padding,
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.padding),
          decoration: AppDecorations.panel(color: AppColors.accent),
          child: Column(
            children: [
              Text(
                'BLABBER',
                style: AppTextStyles.title.copyWith(fontSize: 40),
              ),
              const SizedBox(height: 4),
              Text(
                'Party game a squadre, offline.',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: AppSizes.gap),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: AppDecorations.pill(color: AppColors.surface),
                child: Text(
                  versionLabel(info),
                  key: const Key('appVersion'),
                  style: AppTextStyles.chip,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.padding),
        Text('SVILUPPATORE', style: AppTextStyles.label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(AppSizes.gap),
          decoration: AppDecorations.panel(radius: 20),
          child: Column(
            children: [
              for (final (icon, text) in contacts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(icon, color: AppColors.ink),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SelectableText(
                          text,
                          style: AppTextStyles.rowTitle.copyWith(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.padding),
        Text('CREDITI', style: AppTextStyles.label),
        const SizedBox(height: 8),
        Text(
          'Font Fredoka, SIL Open Font License 1.1.',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: AppSizes.gap),
        BigButton(
          key: const Key('licensesButton'),
          label: 'LICENZE OPEN SOURCE',
          icon: Icons.description_rounded,
          outlined: true,
          color: AppColors.ink,
          height: 56,
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'Blabber',
            applicationVersion: info.value?.version,
          ),
        ),
      ],
    );
  }
}
