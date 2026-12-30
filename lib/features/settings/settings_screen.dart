import 'dart:async';

import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';
import '../board3d/board3d_settings.dart';
import '../board3d/looks.dart';
import 'backup_section.dart';

const sourceUrl = 'https://github.com/ItFlyingStart/blunderguard';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(languageProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: RadioGroup<String?>(
          groupValue: language,
          onChanged: (value) =>
              ref.read(databaseProvider).setSetting(SettingKey.language, value),
          child: ListView(
            children: [
              const _LookTile(),
              const Divider(),
              ListTile(title: Text(l10n.languageTitle)),
              RadioListTile<String?>(
                value: null,
                title: Text(l10n.languageSystem),
              ),
              const RadioListTile<String?>(value: 'en', title: Text('English')),
              const RadioListTile<String?>(
                value: 'nl',
                title: Text('Nederlands'),
              ),
              const Divider(),
              SwitchListTile(
                title: Text(l10n.board3d),
                subtitle: Text(l10n.board3dHelp),
                value: ref.watch(board3dProvider).value ?? false,
                onChanged: (on) => unawaited(
                  ref.read(board3dProvider.notifier).choose(on: on),
                ),
              ),
              if (ref.watch(board3dProvider).value ?? false)
                SwitchListTile(
                  title: Text(l10n.training3d),
                  value: ref.watch(training3dProvider).value ?? true,
                  onChanged: (on) => unawaited(
                    ref
                        .read(databaseProvider)
                        .setSetting(SettingKey.training3d, on ? null : 'off'),
                  ),
                ),
              if (ref.watch(board3dProvider).value ?? false)
                SwitchListTile(
                  title: Text(l10n.livingWorld),
                  subtitle: Text(l10n.livingWorldHelp),
                  value: ref.watch(livingWorldProvider).value ?? true,
                  onChanged: (on) => unawaited(
                    ref
                        .read(databaseProvider)
                        .setSetting(SettingKey.livingWorld, on ? null : 'off'),
                  ),
                ),
              ListTile(
                title: Text(l10n.boardMotionTitle),
                subtitle: Wrap(
                  spacing: 8,
                  children: [
                    for (final motion in BoardMotion.values)
                      ChoiceChip(
                        label: Text(l10n.boardMotion(motion.name)),
                        selected:
                            motion == ref.watch(boardMotionProvider).value,
                        onSelected: (_) => unawaited(
                          ref
                              .read(databaseProvider)
                              .setSetting(SettingKey.boardMotion, motion.name),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(),
              ListTile(
                title: Text(l10n.soundTitle),
                subtitle: Text(l10n.soundHelp),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(context.push(Routes.sound)),
              ),
              const Divider(),
              const BackupSection(),
              const Divider(),
              ListTile(
                key: const ValueKey('privacy'),
                title: Text(l10n.privacyTitle),
                subtitle: Text(l10n.privacyText),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(context.push(Routes.privacy)),
              ),
              ListTile(
                title: Text(l10n.aboutTitle),
                subtitle: Text(
                  '${l10n.aboutText}\n${l10n.sourceCode(sourceUrl)}',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.licencesTitle),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'Blunder Guard',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chosen board and pieces, which open the screen to choose others.
class _LookTile extends ConsumerWidget {
  const _LookTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final look = ref.watch(lookProvider).value;
    return ListTile(
      leading: const Icon(Icons.palette_outlined),
      title: Text(l10n.lookTitle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            look == null
                ? l10n.lookHelp
                : l10n.lookNow(
                    look.place.name(locale),
                    look.white.name(locale),
                    look.black.name(locale),
                  ),
          ),
          if (look != null)
            ExcludeSemantics(
              child: Row(
                spacing: 8,
                children: [
                  for (final picture in [
                    look.place.picture,
                    look.white.picture(Side.white),
                    look.black.picture(Side.black),
                  ])
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(picture),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(context.push(Routes.look)),
    );
  }
}
