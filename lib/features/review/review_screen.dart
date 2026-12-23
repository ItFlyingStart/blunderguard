import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../data/database.dart';
import '../../domain/pgn_import.dart';
import '../../l10n/app_localizations.dart';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: AsyncView(
            value: ref.watch(gameListProvider),
            onRetry: () => ref.invalidate(gameListProvider),
            builder: (games) => games.isEmpty
                ? EmptyState(
                    icon: Icons.manage_search,
                    message: l10n.reviewEmpty,
                  )
                : ListView.builder(
                    itemCount: games.length,
                    itemBuilder: (_, index) => _GameTile(game: games[index]),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => unawaited(context.push(Routes.import)),
            icon: const Icon(Icons.file_download_outlined),
            label: Text(l10n.importGames),
          ),
        ),
      ],
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final headers = headersOf(game.pgn);
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(game.playedAt ?? game.addedAt);
    return ListTile(
      title: Text(l10n.gameTitle(headers.white, headers.black)),
      subtitle: Text('${headers.result} · $date'),
      trailing: game.analysedAt == null
          ? const Icon(Icons.chevron_right)
          : Icon(Icons.check_circle_outline, semanticLabel: l10n.gameAnalysed),
      onTap: () => unawaited(context.push(Routes.game(game.id))),
    );
  }
}
