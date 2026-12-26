import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/sound/sounds.dart';
import '../l10n/app_localizations.dart';
import 'providers.dart';
import 'router.dart';
import 'shared_pgn.dart';
import 'theme.dart';

class BlunderGuardApp extends ConsumerWidget {
  const BlunderGuardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sharedPgnProvider, (_, shared) {
      if (shared == null) return;
      ref.read(sharedPgnProvider.notifier).clear();
      unawaited(ref.read(routerProvider).push(Routes.import, extra: shared));
    });
    // Keeps the music going, whatever the screen.
    ref.listen(soundsProvider, (_, _) {});
    final language = ref.watch(languageProvider).value;
    return MaterialApp.router(
      title: 'Blunder Guard',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: language == null ? null : Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
