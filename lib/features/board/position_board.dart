import 'dart:math';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

/// A chess board showing [position]. The player can move when [onMove] is set.
///
/// The board itself is a painting, so a layer of labelled squares on top makes
/// it usable with TalkBack: double-tap a piece, then its destination.
class PositionBoard extends StatefulWidget {
  const PositionBoard({
    required this.position,
    required this.orientation,
    required this.size,
    this.lastMove,
    this.onMove,
    this.shapes = const {},
    this.playFrom,
    this.onSquare,
    this.coordinates = true,
    super.key,
  });

  final Position position;
  final Side orientation;
  final double size;
  final Move? lastMove;
  final void Function(Move move)? onMove;
  final Set<Shape> shapes;

  /// Where the game really stands, when the player has to imagine it. The board
  /// keeps showing [position], and any two squares can be tapped for a move.
  final Position? playFrom;

  /// Asks for a single square instead of a move.
  final void Function(Square square)? onSquare;

  /// Shows the letters and numbers along the edge.
  final bool coordinates;

  @override
  State<PositionBoard> createState() => _PositionBoardState();
}

class _PositionBoardState extends State<PositionBoard> {
  late final ChessboardController _controller = ChessboardController(
    game: _game(),
  );
  Square? _spokenSelection;

  GameData _game() {
    final position = widget.position;
    return GameData(
      fen: position.fen,
      lastMove: widget.lastMove,
      playerSide: widget.onMove == null || widget.playFrom != null
          ? PlayerSide.none
          : position.turn == Side.white
          ? PlayerSide.white
          : PlayerSide.black,
      sideToMove: position.turn,
      kingSquareInCheck: position.isCheck
          ? position.board.kingOf(position.turn)
          : null,
      validMoves: makeLegalMoves(position),
    );
  }

  @override
  void didUpdateWidget(PositionBoard old) {
    super.didUpdateWidget(old);
    if (old.position.fen != widget.position.fen ||
        old.playFrom?.fen != widget.playFrom?.fen) {
      _spokenSelection = null;
    }
    _controller.updatePosition(_game());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onMove(Move move) {
    widget.onMove?.call(move);
    // A refused move leaves the position as it was, so put the piece back.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.updatePosition(_game());
    });
  }

  void _onSpokenTap(Square square) {
    if (widget.onSquare case final onSquare?) return onSquare(square);
    final position = widget.playFrom ?? widget.position;
    final from = _spokenSelection;
    final promotes =
        from != null &&
        position.board.roleAt(from) == Role.pawn &&
        (square.rank == Rank.first || square.rank == Rank.eighth);
    final move = from == null
        ? null
        : NormalMove(
            from: from,
            to: square,
            promotion: promotes ? Role.queen : null,
          );
    if (move != null && position.isLegal(move)) {
      setState(() => _spokenSelection = null);
      _onMove(move);
    } else {
      // An imagined piece is not on the board, so any square will do.
      final own =
          widget.playFrom != null ||
          position.board.pieceAt(square)?.color == position.turn;
      setState(() => _spokenSelection = own ? square : null);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    key: const ValueKey('board'),
    dimension: widget.size,
    child: Stack(
      children: [
        ExcludeSemantics(
          child: Chessboard(
            controller: _controller,
            size: widget.size,
            orientation: widget.orientation,
            shapes: widget.shapes,
            settings: ChessboardSettings(
              enableCoordinates: widget.coordinates,
              enablePremoves: false,
              drawShape: const DrawShapeOptions(enable: false),
              colorScheme: _colors,
            ),
            onMove: (move, {viaDragAndDrop}) => _onMove(move),
          ),
        ),
        // Without playFrom or onSquare these have no hit area, so touches
        // reach the board.
        Positioned.fill(child: _spokenSquares(AppLocalizations.of(context))),
      ],
    ),
  );

  Widget _spokenSquares(AppLocalizations l10n) {
    final white = widget.orientation == Side.white;
    return Column(
      children: [
        for (var row = 0; row < 8; row++)
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < 8; column++)
                  Expanded(
                    child: _spokenSquare(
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

  Widget _spokenSquare(AppLocalizations l10n, Square square) {
    final piece = widget.position.board.pieceAt(square);
    final asked = widget.onMove != null || widget.onSquare != null;
    return Semantics(
      container: true,
      button: asked,
      selected: _spokenSelection == square,
      label: piece == null
          ? l10n.squareEmpty(square.name)
          : l10n.squarePiece(
              square.name,
              l10n.pieceName(piece.color.name, piece.role.name),
            ),
      onTap: asked ? () => _onSpokenTap(square) : null,
      child: !asked || (widget.playFrom == null && widget.onSquare == null)
          ? const SizedBox.expand()
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: () => _onSpokenTap(square),
              child: ColoredBox(
                color: _spokenSelection == square
                    ? AppColors.gold.withValues(alpha: 0.6)
                    : Colors.transparent,
                child: const SizedBox.expand(),
              ),
            ),
    );
  }

  static const _colors = ChessboardColorScheme(
    lightSquare: AppColors.lightSquare,
    darkSquare: AppColors.darkSquare,
    background: SolidColorChessboardBackground(
      lightSquare: AppColors.lightSquare,
      darkSquare: AppColors.darkSquare,
    ),
    whiteCoordBackground: SolidColorChessboardBackground(
      lightSquare: AppColors.lightSquare,
      darkSquare: AppColors.darkSquare,
      coordinates: true,
    ),
    blackCoordBackground: SolidColorChessboardBackground(
      lightSquare: AppColors.lightSquare,
      darkSquare: AppColors.darkSquare,
      coordinates: true,
      orientation: Side.black,
    ),
    lastMove: HighlightDetails(solidColor: Color(0x8043c6ad)),
    selected: HighlightDetails(solidColor: Color(0x90e6b64e)),
    validMoves: Color(0x60091522),
    validPremoves: Color(0x40203085),
  );
}

/// Board on top with [child] scrolling below it, or side by side on wide
/// screens.
class BoardLayout extends StatelessWidget {
  const BoardLayout({required this.board, required this.child, super.key});

  final Widget Function(double size) board;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final BoxConstraints(maxWidth: width, maxHeight: height) = constraints;
      final wide = width > height * 1.1;
      final size = wide ? min(height, width * 0.6) : min(width, height * 0.68);
      final details = Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      );
      return wide
          ? Row(children: [board(size), details])
          : Column(children: [board(size), details]);
    },
  );
}
