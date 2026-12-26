import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

/// An invisible layer that names every square of a board for TalkBack.
class SquareLabels extends StatelessWidget {
  const SquareLabels({
    required this.board,
    required this.orientation,
    required this.selected,
    required this.onTap,
    this.touch = false,
    super.key,
  });

  final Board board;
  final Side orientation;
  final Square? selected;
  final void Function(Square square)? onTap;

  /// Also takes normal touches, which otherwise reach what is below.
  final bool touch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final white = orientation == Side.white;
    return Column(
      children: [
        for (var row = 0; row < 8; row++)
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < 8; column++)
                  Expanded(
                    child: _square(
                      l10n,
                      Square.fromCoords(
                        File(white ? column : 7 - column),
                        Rank(white ? 7 - row : row),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _square(AppLocalizations l10n, Square square) {
    final piece = board.pieceAt(square);
    final onTap = this.onTap;
    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected == square,
      label: piece == null
          ? l10n.squareEmpty(square.name)
          : l10n.squarePiece(
              square.name,
              l10n.pieceName(piece.color.name, piece.role.name),
            ),
      onTap: onTap == null ? null : () => onTap(square),
      child: onTap == null || !touch
          ? const SizedBox.expand()
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () => onTap(square),
              child: ColoredBox(
                color: selected == square
                    ? AppColors.gold.withValues(alpha: 0.6)
                    : Colors.transparent,
                child: const SizedBox.expand(),
              ),
            ),
    );
  }
}
