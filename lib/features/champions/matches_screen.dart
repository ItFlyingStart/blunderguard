import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/champions.dart';
import '../../l10n/app_localizations.dart';

String matchTitle(AppLocalizations l10n, ChampionMatch match) => match.women
    ? l10n.womenTitle('${match.year}')
    : l10n.openTitle('${match.year}');

String championGameTitle(AppLocalizations l10n, ChampionGame game) =>
    game.tieBreak ? l10n.tieBreakGame(game.round) : l10n.gameNumber(game.round);

String championResult(String result) => switch (result) {
  '1-0' => '1–0',
  '0-1' => '0–1',
  _ => '½–½',
};

String _score(ChampionMatch match, {bool tieBreak = false}) => [
  for (final player in match.players)
    switch (match.points(player, tieBreak: tieBreak)) {
      0.5 => '½',
      final points => '${points.floor()}${points % 1 == 0 ? '' : '½'}',
    },
].join('–');

/// How many of the moments in [keys] were found, or null if none was tried.
String? _found(
  AppLocalizations l10n,
  Map<String, bool> results,
  Iterable<String> keys,
) => keys.any(results.containsKey)
    ? l10n.keyMovesFound(
        keys.where((key) => results[key] ?? false).length,
        keys.length,
      )
    : null;

/// Every world title match, the latest first.
class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final results = ref.watch(momentResultsProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.championGames)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(championsProvider),
          onRetry: () => ref.invalidate(championsProvider),
          builder: (matches) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PictureBanner(
                Artwork.champions,
                l10n.trainMotto(Artwork.champions.name),
              ),
              const SizedBox(height: 16),
              for (final match in matches)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: const RoundIcon(
                      Icons.emoji_events,
                      color: AppColors.gold,
                    ),
                    title: Text(match.players.join(' – ')),
                    subtitle: Text(
                      [
                        matchTitle(l10n, match),
                        l10n.matchScore(
                          _score(match),
                          match.place.forLanguage(language),
                        ),
                        ?_found(l10n, results, [
                          for (var i = 0; i < match.games.length; i++)
                            ...match.momentKeys(i),
                        ]),
                      ].join('\n'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        unawaited(context.push(Routes.match(match.id))),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The story of one match and a list of its games.
class MatchScreen extends ConsumerWidget {
  const MatchScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final results = ref.watch(momentResultsProvider).value ?? const {};
    final match = ref
        .watch(championsProvider)
        .whenData((all) => all.firstWhere((m) => m.id == id));
    return Scaffold(
      appBar: AppBar(title: Text(match.value?.players.join(' – ') ?? '')),
      body: SafeArea(
        child: AsyncView(
          value: match,
          onRetry: () => ref.invalidate(championsProvider),
          builder: (match) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CoachCard(
                title: matchTitle(l10n, match),
                children: [
                  Text(
                    l10n.matchScore(
                      _score(match),
                      match.place.forLanguage(language),
                    ),
                  ),
                  if (match.hasTieBreak)
                    Text(l10n.tieBreakScore(_score(match, tieBreak: true))),
                  Text(match.story.forLanguage(language)),
                ],
              ),
              const SizedBox(height: 12),
              for (final (index, game) in match.games.indexed)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    title: Text(
                      '${championGameTitle(l10n, game)} · '
                      '${championResult(game.result)}',
                    ),
                    subtitle: Text(
                      '${l10n.gameTitle(game.white, game.black)}\n'
                      '${_found(l10n, results, match.momentKeys(index)) ?? l10n.keyMomentCount(game.moments.length)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (game.note != null)
                          Icon(
                            Icons.star,
                            color: AppColors.gold,
                            semanticLabel: l10n.famousGame,
                          ),
                        if (game.moments.isNotEmpty &&
                            match
                                .momentKeys(index)
                                .every((key) => results[key] ?? false))
                          Icon(
                            Icons.check_circle,
                            color: AppColors.emerald,
                            semanticLabel: l10n.completed,
                          )
                        else
                          const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => unawaited(
                      context.push(Routes.championGame(match.id, index)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
