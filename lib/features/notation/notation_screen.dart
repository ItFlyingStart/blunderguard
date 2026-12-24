import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/notation.dart';
import '../../l10n/app_localizations.dart';

/// The levels of the notation course, with the stars earned so far.
class NotationScreen extends ConsumerWidget {
  const NotationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stars = ref.watch(notationStarsProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notation)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PictureBanner(
              Artwork.notation,
              l10n.trainMotto(Artwork.notation.name),
            ),
            const SizedBox(height: 16),
            Text(l10n.notationIntro),
            const SizedBox(height: 12),
            for (final level in NotationLevel.values)
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.background,
                    child: Text('${level.index + 1}'),
                  ),
                  title: Text(l10n.notationLevel(level.name)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(l10n.notationLevelHelp(level.name)),
                      if (stars[level] case final count?) Stars(count),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      unawaited(context.push(Routes.notationLevel(level))),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars(this.count, {this.size = 20, super.key});

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).starCount(count),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < count ? Icons.star : Icons.star_border,
            size: size,
            color: AppColors.gold,
          ),
      ],
    ),
  );
}
