import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../l10n/app_localizations.dart';

/// All moves of a game, to read and to copy.
class MoveRecord extends StatelessWidget {
  const MoveRecord({required this.moves, required this.pgn, super.key});

  /// `1. e4 e5 2. Nf3`
  final String moves;

  /// The same with the players and the result, as other chess programs read it.
  final String Function() pgn;

  Future<void> _copy(BuildContext context, String text) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.copied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CoachCard(
      title: l10n.movesTitle,
      children: [
        SelectableText(moves),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: () => unawaited(_copy(context, moves)),
              icon: const Icon(Icons.copy),
              label: Text(l10n.copyMoves),
            ),
            TextButton.icon(
              onPressed: () => unawaited(_copy(context, pgn())),
              icon: const Icon(Icons.description_outlined),
              label: Text(l10n.copyGame),
            ),
          ],
        ),
      ],
    );
  }
}
