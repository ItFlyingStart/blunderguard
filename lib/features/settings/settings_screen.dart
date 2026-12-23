import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import '../../l10n/app_localizations.dart';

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
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.licencesTitle),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'BlunderGuard',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
