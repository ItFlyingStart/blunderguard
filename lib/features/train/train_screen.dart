import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../l10n/app_localizations.dart';

/// Every way to train, as a grid of pictures.
class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lessons = ref.watch(lessonsProvider).value ?? const [];
    final completed = ref.watch(completedLessonsProvider).value ?? const {};
    final done = lessons.where((l) => completed.contains(l.id)).length;
    final tiles = [
      for (final (artwork, title, route) in [
        (Artwork.notation, l10n.notation, Routes.notation),
        (Artwork.lessons, l10n.lessons, Routes.lessons),
        (Artwork.topics, l10n.puzzlesByTopic, Routes.topics),
        (Artwork.woodpecker, l10n.woodpecker, Routes.woodpecker),
        (Artwork.ahead, l10n.thinkAhead, Routes.ahead),
        (Artwork.champions, l10n.championGames, Routes.champions),
      ])
        _Tile(
          key: ValueKey(artwork),
          artwork: artwork,
          title: title,
          subtitle: artwork == Artwork.lessons && done > 0
              ? l10n.lessonsDone(done, lessons.length)
              : l10n.trainMotto(artwork.name),
          onTap: () => unawaited(context.push(route)),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        // Larger text needs wider tiles.
        final tileWidth = MediaQuery.textScalerOf(context).scale(140);
        final columns = (constraints.maxWidth / tileWidth).floor().clamp(1, 3);
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            for (var i = 0; i < tiles.length; i += columns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final tile in tiles.skip(i).take(columns))
                      Expanded(child: tile),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.artwork,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  final Artwork artwork;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.4,
              // The subject of every picture stands on the right.
              child: Ink.image(
                image: AssetImage(artwork.asset),
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
