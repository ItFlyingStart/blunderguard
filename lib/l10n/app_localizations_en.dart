// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tagline => 'Learn • Remember • Win';

  @override
  String get navHome => 'Home';

  @override
  String get navTrain => 'Train';

  @override
  String get navPlay => 'Play';

  @override
  String get navReview => 'Review';

  @override
  String get navProgress => 'Progress';

  @override
  String get homeTitle => 'Your daily practice';

  @override
  String get careTitle => 'C.A.R.E. checklist';

  @override
  String get careChecks => 'Checks: look for checks.';

  @override
  String get careAttacks => 'Attacks: find the pieces under attack.';

  @override
  String get careReplies => 'Replies: consider your opponent\'s best reply.';

  @override
  String get careEvaluate => 'Evaluate: compare the resulting position.';

  @override
  String get reviewEmpty => 'Your imported and played games will appear here.';

  @override
  String get progressEmpty =>
      'No results yet. Finish your first exercise to see your progress.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Use device language';

  @override
  String get licencesTitle => 'Open-source licences';

  @override
  String get startTraining => 'Start training';

  @override
  String get extraPractice => 'Practise more';

  @override
  String get dailyDone => 'You have finished today\'s training.';

  @override
  String dailyReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews due',
      one: '1 review due',
      zero: 'No reviews due',
    );
    return '$_temp0';
  }

  @override
  String dailyNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new puzzles',
      one: '1 new puzzle',
      zero: 'No new puzzles',
    );
    return '$_temp0';
  }

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
      zero: 'Start a streak today',
    );
    return '$_temp0';
  }

  @override
  String get loadFailed => 'Something went wrong while loading this page.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get damagedData =>
      'Your saved progress was damaged, so BlunderGuard started fresh. The old file has been kept.';

  @override
  String get lessons => 'Lessons';

  @override
  String get puzzlesByTopic => 'Puzzles by topic';

  @override
  String get completed => 'Completed';

  @override
  String get sectionThreats => 'Threat awareness';

  @override
  String get sectionMiddlegame => 'Middlegame';

  @override
  String get sectionEndgame => 'Endgame';

  @override
  String get sectionReview => 'Think ahead';

  @override
  String puzzleProgress(int current, int total) {
    return 'Puzzle $current of $total';
  }

  @override
  String get whiteToMove => 'White to move';

  @override
  String get blackToMove => 'Black to move';

  @override
  String get coach => 'Coach';

  @override
  String get findBestMove => 'Find the best move.';

  @override
  String findMateIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Find checkmate in $count moves.',
      one: 'Find checkmate in one move.',
    );
    return '$_temp0';
  }

  @override
  String get goodKeepGoing => 'Good move. Now find the next one.';

  @override
  String get notBest => 'That is not the best move. Look again.';

  @override
  String get solvedUnaided => 'Correct, without any help!';

  @override
  String get solvedAided => 'Solved. You will see this one again tomorrow.';

  @override
  String get solvedPractice => 'Solved.';

  @override
  String nextReview(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Next review in $days days.',
      one: 'Next review tomorrow.',
    );
    return '$_temp0';
  }

  @override
  String get hint => 'Hint';

  @override
  String get hintPiece => 'Hint: which piece?';

  @override
  String get hintMove => 'Show the move';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get sessionDone => 'Training finished';

  @override
  String sessionResult(int unaided, int total) {
    return '$unaided of $total solved without help';
  }

  @override
  String get backHome => 'Back';

  @override
  String get careShort => 'Checks • Attacks • Replies • Evaluate';

  @override
  String get noPuzzlesLeft =>
      'You have seen every puzzle on this topic. They will return as reviews.';

  @override
  String lessonStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get lessonWrong => 'Not this move. Try again.';

  @override
  String get lessonAlsoWorks =>
      'That move works too. Can you also find the idea of this lesson?';

  @override
  String get nextMove => 'Next move';

  @override
  String get rememberRule => 'Remember';

  @override
  String get statRating => 'Training level';

  @override
  String get statSolved => 'Exercises done';

  @override
  String get statUnaided => 'Solved without help';

  @override
  String get statMastered => 'Patterns mastered';

  @override
  String get statMasteredHelp =>
      'Mastered means recalled without help in three spaced reviews.';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String ofTotal(int value, int total) {
    return '$value of $total';
  }

  @override
  String squareEmpty(String square) {
    return '$square, empty';
  }

  @override
  String squarePiece(String square, String piece) {
    return '$square, $piece';
  }

  @override
  String pieceName(String side, String role) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'white',
      'other': 'black',
    });
    String _temp1 = intl.Intl.selectLogic(role, {
      'king': 'king',
      'queen': 'queen',
      'rook': 'rook',
      'bishop': 'bishop',
      'knight': 'knight',
      'other': 'pawn',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String get selected => 'selected';

  @override
  String topicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'hangingPiece': 'Hanging pieces',
      'trappedPiece': 'Trapped pieces',
      'defensiveMove': 'Defence',
      'mateIn1': 'Mate in one',
      'mateIn2': 'Mate in two',
      'backRankMate': 'Back-rank mate',
      'fork': 'Forks',
      'pin': 'Pins',
      'skewer': 'Skewers',
      'discoveredAttack': 'Discovered attacks',
      'capturingDefender': 'Removing the defender',
      'deflection': 'Deflection',
      'attraction': 'Attraction',
      'exposedKing': 'Exposed king',
      'kingsideAttack': 'Kingside attack',
      'promotion': 'Promotion',
      'pawnEndgame': 'Pawn endgames',
      'rookEndgame': 'Rook endgames',
      'queenEndgame': 'Queen endgames',
      'minorPieceEndgame': 'Bishop and knight endgames',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String topicRule(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'hangingPiece': 'A piece without enough protection can simply be taken.',
      'trappedPiece': 'Attack a piece that has no safe square to go to.',
      'defensiveMove':
          'When you are under attack, look for the one move that holds.',
      'mateIn1': 'Look at every check before anything else.',
      'mateIn2': 'Find the check that leaves only one reply, then finish.',
      'backRankMate':
          'A king shut in by its own pawns is weak on the last rank.',
      'fork': 'One move attacks two targets, and only one can be saved.',
      'pin': 'A pinned piece cannot move without exposing what is behind it.',
      'skewer': 'Attack the valuable piece in front to win the one behind it.',
      'discoveredAttack': 'Move one piece to open the line of another.',
      'capturingDefender': 'Take the piece that protects your real target.',
      'deflection': 'Force a defender away from its job.',
      'attraction': 'Lure a piece to a square where it can be hit.',
      'exposedKing': 'A king without cover cannot answer every check.',
      'kingsideAttack':
          'Bring more attackers to the king than there are defenders.',
      'promotion': 'Clear the way and turn the pawn into a queen.',
      'pawnEndgame': 'Count the moves and use your king.',
      'rookEndgame': 'Keep your rook active.',
      'queenEndgame': 'Use checks to improve your queen with every move.',
      'minorPieceEndgame':
          'Place your minor piece where it stops pawns and helps your king.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get playIntro =>
      'Play a full game. Afterwards you can review your mistakes.';

  @override
  String get yourColour => 'Your colour';

  @override
  String get white => 'White';

  @override
  String get black => 'Black';

  @override
  String get random => 'Random';

  @override
  String opponentLevel(int level) {
    return 'Opponent: level $level of 8';
  }

  @override
  String levelHint(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'level1': 'Often leaves pieces unprotected',
      'level2': 'Makes regular mistakes',
      'level3': 'Makes a mistake now and then',
      'level4': 'Rarely gives anything away',
      'level5': 'Casual club player',
      'level6': 'Solid club player',
      'level7': 'Strong club player',
      'other': 'Master strength',
    });
    return '$_temp0';
  }

  @override
  String get startGame => 'Start game';

  @override
  String get yourMove => 'Your move.';

  @override
  String get thinking => 'The computer is thinking…';

  @override
  String get engineFailed => 'The computer opponent stopped working.';

  @override
  String get undo => 'Undo';

  @override
  String get resign => 'Resign';

  @override
  String get resignConfirm => 'Do you want to resign this game?';

  @override
  String get cancel => 'Cancel';

  @override
  String get newGame => 'New game';

  @override
  String get youWon => 'You won!';

  @override
  String get youLost => 'You lost.';

  @override
  String get draw => 'Draw.';

  @override
  String endReason(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'checkmate': 'By checkmate',
      'stalemate': 'By stalemate',
      'insufficientMaterial': 'Neither side can give mate',
      'repetition': 'The same position occurred three times',
      'fiftyMoves': 'Fifty moves without a capture or pawn move',
      'other': 'By resignation',
    });
    return '$_temp0';
  }

  @override
  String get importGames => 'Import games';

  @override
  String get importHelp =>
      'Paste a game in PGN format, open a PGN file, or share a game to BlunderGuard from another chess app.';

  @override
  String get pgnText => 'PGN text';

  @override
  String get openFile => 'Open file';

  @override
  String get readGames => 'Read games';

  @override
  String gamesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games found',
      one: '1 game found',
      zero: 'No games found',
    );
    return '$_temp0';
  }

  @override
  String gamesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games could not be read and will be skipped.',
      one: '1 game could not be read and will be skipped.',
    );
    return '$_temp0';
  }

  @override
  String get pgnUnreadable =>
      'This text contains no complete, legal chess game. Check that you copied the whole game.';

  @override
  String get fileUnreadable => 'This file could not be opened.';

  @override
  String get whoAreYou => 'Which player are you?';

  @override
  String get notSure => 'Not in this list';

  @override
  String get importAction => 'Import';

  @override
  String gamesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games added',
      one: '1 game added',
      zero: 'You already had these games',
    );
    return '$_temp0';
  }

  @override
  String get gameAnalysed => 'Reviewed';

  @override
  String gameTitle(String white, String black) {
    return '$white – $black';
  }

  @override
  String get youPlayed => 'Which side did you play?';

  @override
  String get findMistakes => 'Find my mistakes';

  @override
  String analysing(int value) {
    return 'Looking for mistakes… $value%';
  }

  @override
  String get analysisNote =>
      'You can leave this page. The analysis pauses when you leave the app.';

  @override
  String get stop => 'Stop';

  @override
  String get analysisFailed =>
      'The analysis stopped unexpectedly. Finished moves are kept.';

  @override
  String get noMistakes => 'No clear mistakes found. Well played!';

  @override
  String get keyMistakes => 'Key mistakes';

  @override
  String severity(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'inaccuracy': 'Inaccuracy',
      'mistake': 'Mistake',
      'other': 'Blunder',
    });
    return '$_temp0';
  }

  @override
  String chanceDrop(int before, int after) {
    return 'Winning chances fell from $before% to $after%.';
  }

  @override
  String betterMove(String move) {
    return 'Better: $move';
  }

  @override
  String strongestReply(String move) {
    return 'Strongest reply: $move';
  }

  @override
  String get showOnBoard => 'Show on the board';

  @override
  String whiteChance(int value) {
    return 'White\'s winning chances: $value%';
  }

  @override
  String get firstPosition => 'First position';

  @override
  String get previousMove => 'Previous move';

  @override
  String get lastPosition => 'Last position';

  @override
  String get startPosition => 'Starting position';

  @override
  String get deleteGame => 'Delete game';

  @override
  String get deleteGameConfirm =>
      'Delete this game and the exercises made from it? This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get gameGone => 'This game no longer exists.';

  @override
  String get reviewGame => 'Review this game';

  @override
  String get ownMistake => 'From your own game';

  @override
  String youPlayedInstead(String move) {
    return 'In the game you played $move.';
  }

  @override
  String theRole(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'king': 'the king',
      'queen': 'the queen',
      'rook': 'the rook',
      'bishop': 'the bishop',
      'knight': 'the knight',
      'other': 'the pawn',
    });
    return '$_temp0';
  }

  @override
  String listAnd(String first, String second) {
    return '$first and $second';
  }

  @override
  String get whyBackRank =>
      'The king is shut in by its own pieces, so a check on the back rank is mate.';

  @override
  String whyMate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It forces checkmate in $count moves.',
      one: 'It is checkmate at once.',
    );
    return '$_temp0';
  }

  @override
  String whyFork(String square, String actor, String targets) {
    return 'From $square, $actor attacks $targets at the same time.';
  }

  @override
  String whySkewer(String front, String back) {
    return 'It attacks $front. When that piece moves away, $back behind it is lost.';
  }

  @override
  String whyDiscovered(String actor, String target) {
    return 'The move opens the line of $actor, which then wins $target.';
  }

  @override
  String whyDefender(String actor, String target) {
    return 'It takes $actor, the only defender of $target.';
  }

  @override
  String whyTrapped(String target, String square) {
    return 'There is no safe square left for $target on $square.';
  }

  @override
  String whyPin(String target, String square) {
    return 'On $square, $target shields the king and cannot get away.';
  }

  @override
  String whyHanging(String target, String square) {
    return 'Nothing protects $target on $square.';
  }

  @override
  String missedChance(String topic) {
    return 'You missed a chance: $topic.';
  }

  @override
  String get missedMate => 'You missed a forced checkmate.';

  @override
  String whyReply(String move, String reason) {
    return 'Why $move is strong: $reason';
  }

  @override
  String extraAttention(String topic) {
    return 'Extra attention today: $topic';
  }

  @override
  String get patternsTitle => 'Patterns';

  @override
  String get patternsHelp =>
      'Based on your recent answers and the mistakes in your own games.';

  @override
  String skillLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'weak': 'Needs practice',
      'strong': 'Strong',
      'other': 'Improving',
    });
    return '$_temp0';
  }

  @override
  String get achievementsTitle => 'Achievements';

  @override
  String achievement(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'firstLesson': 'Finish your first lesson',
      'allLessons': 'Finish every lesson',
      'tenMastered': 'Master 10 patterns',
      'hundredMastered': 'Master 100 patterns',
      'allTopics': 'Try every kind of puzzle',
      'ownMistakesFixed': 'Correct 5 mistakes from your own games',
      'comeback': 'Solve 10 puzzles that once beat you',
      'weekStreak': 'Train 7 days in a row',
      'other': 'Review 5 of your games',
    });
    return '$_temp0';
  }

  @override
  String get earned => 'Earned';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupHelp =>
      'Your progress is only stored on this phone. Save a copy to keep it safe or to move to another phone.';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupRestore => 'Restore a backup';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get backupSaveFailed => 'The backup could not be saved.';

  @override
  String get backupRestored => 'Your progress has been restored.';

  @override
  String get backupInvalid =>
      'This file is not a usable BlunderGuard backup. Nothing was changed.';

  @override
  String get backupConfirm =>
      'Replace all progress and games on this phone with the backup? This cannot be undone.';

  @override
  String get replace => 'Replace';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyText =>
      'BlunderGuard works completely offline. It has no account, no advertising and no tracking, and it cannot use the internet. Your games and progress stay on this phone, unless you save or share them yourself.';

  @override
  String get aboutTitle => 'About BlunderGuard';

  @override
  String get aboutText =>
      'BlunderGuard is free software under the GNU General Public License, version 3. Chess analysis by Stockfish. Puzzles and championship games from Lichess.';

  @override
  String sourceCode(String url) {
    return 'Source code: $url';
  }

  @override
  String get playHeading => 'Your • move';

  @override
  String get sectionTraps => 'Traps for your opponent';

  @override
  String get thinkAhead => 'Calculate and remember';

  @override
  String calculate(int moves) {
    return 'Calculate $moves moves ahead';
  }

  @override
  String get calculateHelp =>
      'The pieces stay where they are while you enter the moves.';

  @override
  String get calculateTask =>
      'Picture the moves in your head. Tap where the piece stands now, then where it goes.';

  @override
  String get calculateNext =>
      'Good. Picture the reply too, then enter your next move.';

  @override
  String get showPieces => 'Show the pieces';

  @override
  String get patternQuiz => 'Recognise the pattern';

  @override
  String get patternQuizHelp =>
      'Watch the moves and name the idea behind them.';

  @override
  String get patternQuestion => 'Which pattern was this?';

  @override
  String get patternRight => 'Right!';

  @override
  String patternWrong(String name) {
    return 'This was: $name';
  }

  @override
  String get playAgain => 'Show again';

  @override
  String quizResult(int right, int total) {
    return 'You recognised $right of $total.';
  }

  @override
  String topicMemory(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'hangingPiece':
          'Picture a coat falling off its hook. Loose pieces drop off.',
      'trappedPiece':
          'Picture a bird in a cage. Close the door before you grab it.',
      'defensiveMove': 'Picture an umbrella. Open it before the rain starts.',
      'mateIn1': 'Picture a knock on the king’s door. Try every knock first.',
      'mateIn2': 'Picture two steps, push and catch. The first check pushes, the second catches.',
      'backRankMate':
          'Picture a king locked in his own cellar. Give yours a window.',
      'fork':
          'Picture a dinner fork with two peas on it. One stab, two targets.',
      'pin': 'Picture a butterfly pinned to a board. It cannot fly away.',
      'skewer': 'Picture meat on a skewer. The big piece is in front, the small one behind.',
      'discoveredAttack':
          'Picture a curtain opening. The danger was behind it all along.',
      'capturingDefender':
          'Picture a castle without its guard. Remove the guard and walk in.',
      'deflection': 'Picture a goalkeeper called away. The goal is empty.',
      'attraction': 'Picture cheese in a mousetrap. Offer it and snap shut.',
      'exposedKing': 'Picture a king without a coat in the snow. Keep the cold wind blowing.',
      'kingsideAttack':
          'Picture a crowd at one door. Bring one more than they can hold.',
      'promotion': 'Picture a runner near the finish. Clear the track.',
      'pawnEndgame': 'Picture a race. Count the steps before you run.',
      'rookEndgame':
          'Picture a watchdog. It works on open ground, not in its kennel.',
      'queenEndgame': 'Picture a sheepdog. She drives the king with checks.',
      'minorPieceEndgame': 'Picture a gatekeeper. One piece on the right square stops every pawn.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get champions => 'Learn from champions';

  @override
  String get championGames => 'World championship games';

  @override
  String get championGamesHelp =>
      'Replay the title matches since 2016 and find the key moves yourself.';

  @override
  String openTitle(String year) {
    return 'World Championship $year';
  }

  @override
  String womenTitle(String year) {
    return 'Women’s World Championship $year';
  }

  @override
  String matchScore(String score, String place) {
    return '$score in $place';
  }

  @override
  String tieBreakScore(String score) {
    return 'Tie-break: $score';
  }

  @override
  String gameNumber(int number) {
    return 'Game $number';
  }

  @override
  String tieBreakGame(int number) {
    return 'Tie-break $number';
  }

  @override
  String gameAndResult(String players, String result) {
    return '$players, $result';
  }

  @override
  String get famousGame => 'Famous game';

  @override
  String get keyMoments => 'Key moments';

  @override
  String keyMomentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count key moments',
      one: '1 key moment',
      zero: 'No key moments to practise',
    );
    return '$_temp0';
  }

  @override
  String get practiseMoments => 'Find the key moves yourself';

  @override
  String get noKeyMoments =>
      'This game was so balanced that no single move stood out. Replay it to see how both sides avoid trouble.';

  @override
  String momentLabel(int number, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return 'Move $number, $_temp0 to play';
  }

  @override
  String momentProgress(int current, int total) {
    return 'Key moment $current of $total';
  }

  @override
  String momentTask(String player) {
    return '$player is to move. What would you play?';
  }

  @override
  String sameAsChampion(String player) {
    return 'You played the same move as $player!';
  }

  @override
  String goodAsChampion(String player, String move) {
    return 'Just as good as $player’s move, $move.';
  }

  @override
  String betterThanChampion(String player, String move) {
    return 'You found what $player missed! The game went $move.';
  }

  @override
  String championFound(String player, String move) {
    return '$player found $move.';
  }

  @override
  String championMissed(String best, String player, String move) {
    return 'The best move was $best. $player missed it and played $move.';
  }

  @override
  String otherMoves(int loss) {
    return 'Any other move gives away at least $loss% winning chances.';
  }

  @override
  String bestLine(String line) {
    return 'Best play: $line';
  }

  @override
  String get closeApp => 'Close app';

  @override
  String keyMovesFound(int found, int total) {
    return '$found of $total key moves found';
  }

  @override
  String get momentFound => 'Found';

  @override
  String get momentMissed => 'Not found yet';
}
