import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/providers.dart';
import '../../data/trainer_repository.dart';
import '../../domain/trainer_lesson.dart';
import '../../l10n/app_localizations.dart';
import '../sound/sounds.dart';
import '../train/session_result.dart';
import 'trainer_endgame.dart';
import 'trainer_feedback.dart';
import 'trainer_question.dart';
import 'trainer_visuals.dart';

/// Lessons of the calculation trainer, one after another.
class TrainerSessionScreen extends ConsumerWidget {
  const TrainerSessionScreen({required this.session, super.key});

  final TrainerSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lessons = ref.watch(trainerSessionProvider(session));
    if (lessons.value case final lessons? when lessons.isNotEmpty) {
      return _Runner(lessons: lessons);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trainer)),
      body: AsyncView(
        value: lessons,
        onRetry: () => ref.invalidate(trainerSessionProvider(session)),
        builder: (_) =>
            EmptyState(icon: Icons.done_all, message: l10n.noPuzzlesLeft),
      ),
    );
  }
}

class _Runner extends ConsumerStatefulWidget {
  const _Runner({required this.lessons});

  final List<TrainerLesson> lessons;

  @override
  ConsumerState<_Runner> createState() => _RunnerState();
}

class _RunnerState extends ConsumerState<_Runner> {
  final _clock = Stopwatch()..start();
  late final Future<TrainerStage?> _stageBefore = _stage();
  int _index = 0;
  int _unaided = 0;
  bool _hintUsed = false;
  TrainerOutcome? _outcome;

  /// Whether the result is saved, so that nothing gets lost by going on.
  bool _saved = false;
  bool _finished = false;
  TrainerStage? _opened;

  TrainerLesson get _lesson => widget.lessons[_index];
  AppLocalizations get _l10n => AppLocalizations.of(context);

  Future<TrainerStage?> _stage() async {
    final progress = await ref
        .read(trainerRepositoryProvider)
        .progress(await ref.read(catalogueProvider.future));
    return progress.stage;
  }

  @override
  void initState() {
    super.initState();
    unawaited(_stageBefore);
  }

  Future<void> _onDone(TrainerOutcome outcome) async {
    _clock.stop();
    setState(() => _outcome = outcome);
    if (!outcome.right) {
      ref.read(soundsProvider.notifier).effect(SoundEffect.wrong);
    }
    if (outcome.right && !_hintUsed) _unaided++;
    // The first result must not count for the stage before it.
    await _stageBefore;
    final puzzle = _lesson.puzzle;
    if (puzzle == null) {
      await ref
          .read(trainerRepositoryProvider)
          .record(
            _lesson.id,
            right: outcome.right,
            hint: _hintUsed,
            duration: _clock.elapsed,
            wrongMove: outcome.wrongMove,
          );
    } else {
      // Without a rating: imagining the moves is harder than it says.
      await ref
          .read(progressProvider)
          .record(
            cardId: puzzle.cardId,
            correctFirstTry: outcome.right,
            hintsUsed: _hintUsed ? 1 : 0,
            duration: _clock.elapsed,
            wrongMove: outcome.wrongMove,
          );
    }
    if (mounted) setState(() => _saved = true);
  }

  Future<void> _next() async {
    if (_index + 1 < widget.lessons.length) {
      setState(() {
        _index++;
        _outcome = null;
        _hintUsed = _saved = false;
        _clock
          ..reset()
          ..start();
      });
      return;
    }
    final before = await _stageBefore;
    final now = await _stage();
    if (!mounted) return;
    setState(() {
      _finished = true;
      _opened = now == before ? null : now;
    });
  }

  Future<void> _report() async {
    await ref.read(trainerRepositoryProvider).report(_lesson.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_l10n.trainerReportDone)));
  }

  String _prompt() {
    final lesson = _lesson;
    final puzzle = lesson.puzzle;
    if (puzzle == null) return lessonText(context, lesson.prompt);
    return [
      lesson.side.name == 'white' ? _l10n.whiteToMove : _l10n.blackToMove,
      _l10n.calculate(puzzle.moves.length ~/ 2),
    ].join('. ');
  }

  String _hint() => switch (_lesson.puzzle) {
    null => lessonText(context, _lesson.hint),
    final puzzle => switch (puzzle.topic) {
      null => _l10n.careShort,
      final topic => _l10n.topicRule(topic.name),
    },
  };

  @override
  Widget build(BuildContext context) {
    final count = widget.lessons.length;
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: Text(_l10n.trainer)),
        body: SessionResult(
          [
            _l10n.sessionResult(_unaided, count),
            if (_opened case final stage?)
              _l10n.trainerOpened(_l10n.trainerStage(stage.name)),
          ].join('\n'),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_l10n.puzzleProgress(_index + 1, count)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: ExcludeSemantics(
            child: LinearProgressIndicator(value: _index / count),
          ),
        ),
      ),
      body: SafeArea(child: _body()),
    );
  }

  Widget _body() {
    final key = ValueKey(_index);
    final lesson = _lesson;
    if (_outcome case final outcome?) {
      return TrainerFeedback(
        key: key,
        lesson: lesson,
        outcome: outcome,
        hintUsed: _hintUsed,
        onReport: lesson.puzzle == null ? () => unawaited(_report()) : null,
        next: FilledButton(
          onPressed: _saved ? () => unawaited(_next()) : null,
          child: Text(
            _index + 1 == widget.lessons.length ? _l10n.finish : _l10n.next,
          ),
        ),
      );
    }
    final hint = HintButton(
      hint: _hint(),
      shown: _hintUsed,
      onShow: () => setState(() => _hintUsed = true),
    );
    void done(TrainerOutcome outcome) => unawaited(_onDone(outcome));
    return lesson.answer is PlayAnswer
        ? TrainerEndgame(
            key: key,
            lesson: lesson,
            prompt: _prompt(),
            hint: hint,
            onDone: done,
          )
        : TrainerQuestion(
            key: key,
            lesson: lesson,
            prompt: _prompt(),
            hint: hint,
            onDone: done,
          );
  }
}
