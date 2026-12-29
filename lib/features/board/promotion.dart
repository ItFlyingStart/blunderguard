import 'package:dartchess/dartchess.dart';
import 'package:intl/intl.dart' show toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Asks what a pawn of [side] becomes. Null when the player changes their mind.
Future<Role?> askPromotion(BuildContext context, Side side) => showDialog<Role>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    return SimpleDialog(
      title: Text(l10n.promoteTo),
      children: [
        for (final role in [Role.queen, Role.rook, Role.bishop, Role.knight])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, role),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Text(
              toBeginningOfSentenceCase(l10n.pieceName(side.name, role.name)),
            ),
          ),
      ],
    );
  },
);
