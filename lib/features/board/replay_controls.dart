import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Buttons to step through a game of [length] moves.
class ReplayControls extends StatelessWidget {
  const ReplayControls({
    required this.ply,
    required this.length,
    required this.onGo,
    super.key,
  });

  /// How many moves have been played on the board.
  final int ply;
  final int length;
  final void Function(int ply) onGo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (icon, label, target) in [
          (Icons.first_page, l10n.firstPosition, 0),
          (Icons.chevron_left, l10n.previousMove, ply - 1),
          (Icons.chevron_right, l10n.nextMove, ply + 1),
          (Icons.last_page, l10n.lastPosition, length),
        ])
          IconButton(
            onPressed: target < 0 || target > length || target == ply
                ? null
                : () => onGo(target),
            icon: Icon(icon),
            tooltip: label,
          ),
      ],
    );
  }
}
