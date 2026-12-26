import 'dart:async';

import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/pattern_quiz.dart';
import '../../domain/puzzle.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import 'session_result.dart';

/// Shows the moves of a puzzle and asks which pattern they were.
class PatternQuizScreen extends ConsumerWidget {
  const PatternQuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).patternQuiz)),
    body: SafeArea(
      child: AsyncView(
        value: ref.watch(patternQuizProvider),
        onRetry: () => ref.invalidate(patternQuizProvider),
        builder: (questions) => _Quiz(questions: questions),
      ),
    ),
  );
}

class _Quiz extends StatefulWidget {
  const _Quiz({required this.questions});

  final List<PatternQuestion> questions;

  @override
  State<_Quiz> createState() => _QuizState();
}

class _QuizState extends State<_Quiz> {
  static const _moveDelay = Duration(milliseconds: 900);

  late List<Position> _positions;
  Timer? _timer;
  int _index = 0;
  int _ply = 0;
  int _right = 0;
  PuzzleTopic? _chosen;

  PatternQuestion get _question => widget.questions[_index];

  @override
  void initState() {
    super.initState();
    if (widget.questions.isNotEmpty) _show();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _show() {
    _positions = _question.puzzle.replay();
    _play();
  }

  /// Plays the moves from the start.
  void _play() {
    _ply = 0;
    _timer?.cancel();
    _timer = Timer.periodic(_moveDelay, (timer) {
      setState(() => _ply++);
      if (_ply == _positions.length - 1) timer.cancel();
    });
  }

  void _choose(PuzzleTopic topic) => setState(() {
    _chosen = topic;
    if (topic == _question.answer) _right++;
  });

  void _next() => setState(() {
    _index++;
    _chosen = null;
    if (_index < widget.questions.length) _show();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_index == widget.questions.length) {
      return SessionResult(l10n.quizResult(_right, widget.questions.length));
    }
    final question = _question;
    final answer = question.answer.name;
    return BoardLayout(
      board: (size) => GameBoard(
        position: _positions[_ply],
        lastMove: _ply == 0
            ? null
            : Move.parse(question.puzzle.moves[_ply - 1]),
        orientation: _positions[1].turn,
        size: size,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (_chosen == null)
            Text(
              l10n.patternQuestion,
              style: Theme.of(context).textTheme.titleMedium,
            )
          else ...[
            FilledButton(
              onPressed: _next,
              child: Text(
                _index + 1 == widget.questions.length ? l10n.finish : l10n.next,
              ),
            ),
            Semantics(
              liveRegion: true,
              child: CoachCard(
                title: _chosen == question.answer
                    ? l10n.patternRight
                    : l10n.patternWrong(l10n.topicName(answer)),
                children: [
                  Text(l10n.topicRule(answer)),
                  IconLine(
                    Icons.psychology,
                    l10n.topicMemory(answer),
                    color: AppColors.sky,
                  ),
                ],
              ),
            ),
          ],
          if (_chosen == null)
            for (final topic in question.options)
              OutlinedButton(
                onPressed: () => _choose(topic),
                child: Text(l10n.topicName(topic.name)),
              ),
          TextButton.icon(
            onPressed: () => setState(_play),
            icon: const Icon(Icons.replay),
            label: Text(l10n.playAgain),
          ),
        ],
      ),
    );
  }
}
