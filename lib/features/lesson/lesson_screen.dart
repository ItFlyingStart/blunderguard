import 'dart:async';

import 'package:dartchess/dartchess.dart' hide File;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../domain/lesson.dart';
import '../../l10n/app_localizations.dart';
import '../board/game_board.dart';
import '../board/position_board.dart';
import '../sound/sounds.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lesson = ref
        .watch(lessonsProvider)
        .whenData((all) => all.firstWhere((l) => l.id == id));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          lesson.value?.title.forLanguage(
                Localizations.localeOf(context).languageCode,
              ) ??
              '',
        ),
      ),
      body: SafeArea(
        child: AsyncView(
          value: lesson,
          onRetry: () => ref.invalidate(lessonsProvider),
          builder: (lesson) => _LessonRunner(lesson: lesson),
        ),
      ),
    );
  }
}

class _LessonRunner extends ConsumerStatefulWidget {
  const _LessonRunner({required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<_LessonRunner> createState() => _LessonRunnerState();
}

class _LessonRunnerState extends ConsumerState<_LessonRunner> {
  int _index = 0;
  int _linePlayed = 0;
  late Position _position = _step.position;
  Move? _lastMove;
  LessonAnswer? _answer;

  LessonStep get _step => widget.lesson.steps[_index];
  bool get _isLast => _index + 1 == widget.lesson.steps.length;
  bool get _stepDone => _step.goal == LessonGoal.watch
      ? _linePlayed == _step.line.length
      : _answer == LessonAnswer.solved;

  void _onMove(Move move) {
    setState(() {
      _answer = _step.judge(move);
      if (_answer == LessonAnswer.solved) _play(move);
    });
    if (_answer != LessonAnswer.solved) {
      ref.read(soundsProvider.notifier).effect(SoundEffect.wrong);
    }
  }

  void _play(Move move) {
    _position = _position.play(move);
    _lastMove = move;
  }

  void _advanceLine() =>
      setState(() => _play(Move.parse(_step.line[_linePlayed++])!));

  void _next() {
    if (_isLast) {
      unawaited(ref.read(progressProvider).completeLesson(widget.lesson.id));
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index++;
      _linePlayed = 0;
      _position = _step.position;
      _lastMove = null;
      _answer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final step = _step;
    final feedback = switch (_answer) {
      LessonAnswer.solved => step.success!.forLanguage(language),
      LessonAnswer.alsoWorks => l10n.lessonAlsoWorks,
      LessonAnswer.wrong => l10n.lessonWrong,
      null => null,
    };
    return BoardLayout(
      board: (size) => GameBoard(
        position: _position,
        lastMove: _lastMove,
        orientation: step.position.turn,
        size: size,
        onMove: step.goal == LessonGoal.watch || _stepDone ? null : _onMove,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (_stepDone)
            FilledButton(
              onPressed: _next,
              child: Text(_isLast ? l10n.finish : l10n.next),
            )
          else if (step.goal == LessonGoal.watch)
            FilledButton(onPressed: _advanceLine, child: Text(l10n.nextMove)),
          CoachCard(
            title: l10n.lessonStep(_index + 1, widget.lesson.steps.length),
            children: [
              Text(step.text.forLanguage(language)),
              if (feedback != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    feedback,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          if (_stepDone && _isLast)
            CoachCard(
              title: l10n.rememberRule,
              children: [Text(widget.lesson.rule.forLanguage(language))],
            ),
        ],
      ),
    );
  }
}
