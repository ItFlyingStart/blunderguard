import 'dart:async';
import 'dart:math' show min;

import 'package:chessground/chessground.dart' show Arrow;
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/engine_rules.dart';
import '../../domain/notation.dart';
import '../../l10n/app_localizations.dart';
import '../board/position_board.dart';
import 'move_words.dart';
import 'notation_screen.dart';

/// One level: first the memory pictures, then the exercises.
class NotationLevelScreen extends ConsumerWidget {
  const NotationLevelScreen({required this.level, super.key});

  final NotationLevel level;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: Text(AppLocalizations.of(context).notationLevel(level.name)),
    ),
    body: SafeArea(
      child: AsyncView(
        value: ref.watch(notationProvider(level)),
        onRetry: () => ref.invalidate(notationProvider(level)),
        builder: (questions) => _Level(level: level, questions: questions),
      ),
    ),
  );
}

class _Level extends ConsumerStatefulWidget {
  const _Level({required this.level, required this.questions});

  final NotationLevel level;
  final List<NotationQuestion> questions;

  @override
  ConsumerState<_Level> createState() => _LevelState();
}

class _LevelState extends ConsumerState<_Level> {
  bool _started = false;
  int _index = 0;
  int _mistakes = 0;

  /// Whether the current question already counts as a mistake.
  bool _missed = false;

  /// Shows the answer until the player goes on.
  bool _answered = false;
  String? _feedback;

  /// The notation written so far, one key at a time.
  List<String> _written = const [];

  AppLocalizations get _l10n => AppLocalizations.of(context);

  /// Quick levels go on at once; elsewhere there is something to read.
  bool get _quick =>
      widget.level == NotationLevel.squares ||
      widget.level == NotationLevel.game;

  void _wrong(String feedback) => setState(() {
    if (!_missed) _mistakes++;
    _missed = true;
    _feedback = feedback;
  });

  void _right(String words) {
    setState(() {
      _feedback = _l10n.notationRight(words);
      _answered = true;
    });
    if (_quick) _next(keepFeedback: true);
  }

  void _next({bool keepFeedback = false}) {
    setState(() {
      _index++;
      _missed = _answered = false;
      _written = const [];
      if (!keepFeedback) _feedback = null;
    });
    if (_index == widget.questions.length) {
      unawaited(
        ref
            .read(progressProvider)
            .completeNotation(widget.level, mistakes: _mistakes),
      );
    }
  }

  void _onSquare(SquareQuestion question, Square square) =>
      square == question.square
      ? _right('${square.name} ${_animal(square)}')
      : _wrong(_l10n.notationWrongSquare(square.name));

  String _animal(Square square) =>
      _l10n.notationAnimals.split(', ')[square.file.value];

  void _onMove(MoveQuestion question, Move move) {
    final words = moveInWords(_l10n, question.san);
    final right =
        standardMove(question.position, move) ==
        standardMove(question.position, question.move);
    right ? _right(words) : _wrong(_l10n.notationWrongMove(words));
  }

  void _choose(MoveQuestion question, String san) => san == question.san
      ? _right(moveInWords(_l10n, san))
      : _wrong(_l10n.notationWrongMove(moveInWords(_l10n, question.san)));

  void _check(MoveQuestion question) {
    final san = question.san;
    if (_written.join() == san) return _right(moveInWords(_l10n, san));
    final keys = notationKeys(san);
    var done = 0;
    while (done < min(keys.length, _written.length) &&
        keys[done] == _written[done]) {
      done++;
    }
    _wrong(_l10n.writingHint(writingHint(san, done)));
    // What was right stays, so the player only has to go on from there.
    setState(() => _written = keys.sublist(0, done));
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return _intro();
    if (_index == widget.questions.length) return _result();
    return switch (widget.questions[_index]) {
      final SquareQuestion question => BoardLayout(
        board: (size) => PositionBoard(
          position: Chess.initial,
          orientation: Side.white,
          size: size,
          coordinates: question.coordinates,
          onSquare: (square) => _onSquare(question, square),
        ),
        child: _panel(
          _l10n.notationTapSquare(question.square.name),
          note: question.coordinates ? null : _l10n.notationNoEdge,
        ),
      ),
      final MoveQuestion question => _moveQuestion(question),
    };
  }

  Widget _moveQuestion(MoveQuestion question) {
    final MoveQuestion(:position, :move, :options) = question;
    final writing = widget.level == NotationLevel.write;
    final shown = writing || options.isNotEmpty;
    final arrow = standardMove(position, move);
    return BoardLayout(
      board: (size) => PositionBoard(
        position: _answered ? position.play(move) : position,
        lastMove: _answered ? move : question.lastMove,
        // A whole game is easier to follow without turning the board.
        orientation: widget.level == NotationLevel.game
            ? Side.white
            : position.turn,
        size: size,
        shapes: {
          if (shown && !_answered && arrow is NormalMove)
            Arrow(color: AppColors.gold, orig: arrow.from, dest: arrow.to),
        },
        onMove: shown || _answered ? null : (move) => _onMove(question, move),
      ),
      child: _panel(
        writing
            ? _l10n.notationWrite
            : shown
            ? _l10n.notationWhich
            : _l10n.notationPlay(question.san),
        extra: [
          if (shown && !_answered) ..._shownMove(arrow),
          if (!_answered)
            for (final san in options)
              OutlinedButton(
                onPressed: () => _choose(question, san),
                child: Text(san),
              ),
          if (writing && !_answered) ..._keypad(question),
          if (widget.level == NotationLevel.game) _score(),
        ],
      ),
    );
  }

  /// What the arrow cannot tell. The squares are only read aloud, because
  /// seeing them written would give the answer away.
  List<Widget> _shownMove(Move move) => [
    if (move is NormalMove) ...[
      Semantics(
        label: _l10n.notationArrow(move.from.name, move.to.name),
        // An empty label would be skipped.
        child: const SizedBox(width: double.infinity, height: 1),
      ),
      if (move.promotion != null)
        Text(_l10n.notationBecomesQueen, textAlign: TextAlign.center),
    ],
  ];

  List<Widget> _keypad(MoveQuestion question) => [
    Row(
      spacing: 12,
      children: [
        IconButton(
          tooltip: _l10n.notationErase,
          onPressed: _written.isEmpty
              ? null
              : () => setState(
                  () => _written = _written.sublist(0, _written.length - 1),
                ),
          icon: const Icon(Icons.backspace_outlined),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _written.isEmpty ? '…' : _written.join(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
        ),
        IconButton.filled(
          tooltip: _l10n.notationCheck,
          onPressed: _written.isEmpty ? null : () => _check(question),
          icon: const Icon(Icons.check),
        ),
      ],
    ),
    for (final row in const [
      ['K', 'Q', 'R', 'B', 'N'],
      ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'],
      ['1', '2', '3', '4', '5', '6', '7', '8'],
      ['x', '+', '#', '=', 'O-O', 'O-O-O'],
    ])
      Row(
        spacing: 4,
        children: [
          for (final key in row)
            Expanded(
              flex: key.length > 1 ? 2 : 1,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 48),
                ),
                onPressed: () => setState(() => _written = [..._written, key]),
                child: FittedBox(child: Text(key)),
              ),
            ),
        ],
      ),
  ];

  /// The notation of the whole game, with the current move in bold.
  Widget _score() => Text.rich(
    TextSpan(
      children: [
        for (final (ply, question) in widget.questions.indexed)
          TextSpan(
            text:
                '${ply.isEven ? '${ply ~/ 2 + 1}. ' : ''}'
                '${(question as MoveQuestion).san} ',
            style: ply == _index
                ? const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                  )
                : null,
          ),
      ],
    ),
  );

  Widget _panel(
    String task, {
    String? note,
    List<Widget> extra = const [],
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      ExcludeSemantics(
        child: LinearProgressIndicator(value: _index / widget.questions.length),
      ),
      if (_answered)
        FilledButton(onPressed: _next, child: Text(_l10n.next))
      // The keypad needs the room, so there a hint replaces the task.
      else if (_feedback == null || widget.level != NotationLevel.write)
        Text(
          task,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppColors.gold, fontWeight: FontWeight.bold),
        ),
      if (note != null) Text(note, textAlign: TextAlign.center),
      if (_feedback case final feedback?)
        Semantics(
          liveRegion: true,
          child: Text(
            feedback,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _missed && !_answered
                  ? AppColors.flame
                  : AppColors.emerald,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ...extra,
      TextButton.icon(
        onPressed: () => unawaited(
          showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (_) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: _Aids(level: widget.level),
            ),
          ),
        ),
        icon: const Icon(Icons.psychology),
        label: Text(_l10n.notationAids),
      ),
    ],
  );

  Widget _intro() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _Aids(level: widget.level),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => setState(() => _started = true),
        child: Text(_l10n.notationStart),
      ),
    ],
  );

  Widget _result() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        spacing: 16,
        children: [
          Stars(starsFor(_mistakes), size: 56),
          Text(
            _l10n.notationMistakes(_mistakes),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (widget.level == NotationLevel.game)
            Text(_l10n.notationOpera, textAlign: TextAlign.center),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_l10n.backHome),
          ),
        ],
      ),
    ),
  );
}

/// The signs of a level, each with a picture to remember it by.
class _Aids extends StatelessWidget {
  const _Aids({required this.level});

  final NotationLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final large = Theme.of(context).textTheme.headlineSmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (sign, aid) in level.aids)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 16,
                children: [
                  SizedBox(
                    width: 72,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        sign,
                        style: large?.copyWith(
                          color: AppColors.gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: Text(l10n.notationAid(aid))),
                ],
              ),
            ),
          ),
        if (level == NotationLevel.squares)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text(l10n.notationAnimalsHelp),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      for (final animal in l10n.notationAnimals.split(', '))
                        Text(
                          animal,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
