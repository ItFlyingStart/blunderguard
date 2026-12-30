import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../l10n/app_localizations.dart';
import 'settings_screen.dart' show sourceUrl;

/// Where the store links to.
const privacyUrl = '$sourceUrl/blob/main/docs/PRIVACY.md';

/// The policy in English and Dutch, as published on the web.
final _policyProvider = FutureProvider<String>(
  (ref) => rootBundle.loadString('docs/PRIVACY.md'),
);

/// The whole privacy policy, inside the app because that has no internet.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dutch = Localizations.localeOf(context).languageCode == 'nl';
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).privacyTitle)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(_policyProvider),
          onRetry: () => ref.invalidate(_policyProvider),
          builder: (policy) {
            final blocks = policyBlocks(policy, dutch: dutch);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final block in blocks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      block,
                      style: block == blocks.first
                          ? Theme.of(context).textTheme.headlineSmall
                          : null,
                    ),
                  ),
                const Text(privacyUrl),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The paragraphs of one language, without Markdown signs.
List<String> policyBlocks(String policy, {required bool dutch}) => [
  for (final block
      in policy
          .replaceAll('\r', '')
          .split('\n---\n')[dutch ? 1 : 0]
          .split(RegExp(r'\n\n|\n(?=- )')))
    if (block.trim().isNotEmpty)
      block
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceFirst(RegExp('^# '), '')
          .replaceFirst(RegExp('^- '), '• ')
          .replaceAll(RegExp('[*<>]'), ''),
];
