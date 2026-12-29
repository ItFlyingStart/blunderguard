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
      'Your saved progress was damaged, so Blunder Guard started fresh. The old file has been kept.';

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
      'level1': 'Relaxed: makes a mistake now and then',
      'level2': 'Casual club player',
      'level3': 'Solid club player',
      'level4': 'Strong club player',
      'level5': 'Very strong club player',
      'level6': 'Master strength',
      'level7': 'Beyond master strength',
      'other': 'Full power: Stockfish without a limit',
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
      'Paste a game in PGN format, open a PGN file, or share a game to Blunder Guard from another chess app.';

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
      'This file is not a usable Blunder Guard backup. Nothing was changed.';

  @override
  String get backupConfirm =>
      'Replace all progress and games on this phone with the backup? This cannot be undone.';

  @override
  String get replace => 'Replace';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyText =>
      'Blunder Guard works completely offline. It has no account, no advertising and no tracking, and it cannot use the internet. Your games and progress stay on this phone, unless you save or share them yourself.';

  @override
  String get aboutTitle => 'About Blunder Guard';

  @override
  String get aboutText =>
      'Blunder Guard is free software under the GNU General Public License, version 3. Chess analysis by Stockfish. Puzzles and championship games from Lichess.';

  @override
  String sourceCode(String url) {
    return 'Source code: $url';
  }

  @override
  String get playHeading => 'Your • move';

  @override
  String get sectionTraps => 'Traps for your opponent';

  @override
  String calculate(int moves) {
    return 'Calculate $moves moves ahead';
  }

  @override
  String get calculateTask =>
      'Picture the moves in your head. Tap where the piece stands now, then where it goes.';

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
  String get championGames => 'World championship games';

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

  @override
  String get notation => 'Read and write moves';

  @override
  String get notationIntro =>
      'Chess notation is a secret code that anyone can learn. Every move is a tiny story: who moves, where to, and what happens.';

  @override
  String notationLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'squares': 'Find the address',
      'pieces': 'Who is moving?',
      'signs': 'Swords and prison bars',
      'special': 'Special moves',
      'name': 'Crack the code',
      'write': 'Write it yourself',
      'other': 'Read a whole game',
    });
    return '$_temp0';
  }

  @override
  String notationLevelHelp(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'squares': 'Squares such as e4',
      'pieces': 'Letters such as N and Q',
      'signs': 'Signs such as x, + and #',
      'special': 'Castling, promotion and more',
      'name': 'See a move, choose its notation',
      'write': 'See a move, write its notation',
      'other': 'Play a famous game from its notation',
    });
    return '$_temp0';
  }

  @override
  String get notationAnimals =>
      '🐒 Ape, 🐻 Bear, 🐱 Cat, 🐶 Dog, 🐘 Elephant, 🦊 Fox, 🐐 Goat, 🐴 Horse';

  @override
  String get notationAnimalsHelp =>
      'An animal lives in every street. Say the row aloud three times:';

  @override
  String notationAid(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'address': 'Every square has an address. First the street: a letter from a to h. Then the floor: a number from 1 to 8. So walk first, then climb the stairs.',
      'king': 'King. The first letter of his name.',
      'queen': 'Queen. The Q is a round crown with a ribbon.',
      'rook': 'Rook. Think of a rock-solid tower.',
      'bishop': 'Bishop. He makes a beeline along the diagonal.',
      'knight': 'Knight. The king already took the K. So listen to the horse: Nnneigh!',
      'pawn': 'Pawn. Too small to get a letter. If you see only an address, a pawn moves there.',
      'takes': 'Takes. Two crossed swords: there is a fight.',
      'check': 'Check. The cross of a first-aid kit: the king needs help now.',
      'mate': 'Checkmate. The bars of a prison: the king is locked in.',
      'good': 'A good move. Somebody shouts: wow! Two of them mean brilliant.',
      'bad': 'A mistake. Huh, why? Two of them mean a blunder.',
      'castleShort': 'Castling on the king’s side. Count the circles: the rook jumps two squares.',
      'castleLong': 'Castling on the queen’s side. Three circles: the rook jumps three squares.',
      'which': 'Two knights can go to d2. The extra letter tells you which: the one from b street.',
      'promotion': 'A pawn reaches the last row. Read = as “becomes”: the pawn becomes a queen.',
      'read': 'Read it with four words: Who? Whack! Where? Wow! Who: the knight. Whack: it takes something. Where: on f3. Wow: check!',
      'write': 'Writing uses the same four words, in the same order: Who? Whack! Where? Wow! Skip what does not happen.',
      'who': 'Who? Write the letter of the piece. A pawn has no letter.',
      'whack': 'Whack! Write x, but only if something is taken.',
      'where': 'Where? Write the square where the piece lands, never where it came from.',
      'wow': 'Wow! End with + for check or # for mate. For a quiet move you are already done.',
      'pawnTakes': 'A pawn that takes gives its own street first: the pawn from the e-file takes on d5.',
      'other': 'One number holds two moves: first White, then Black. Like a dance: step, step.',
    });
    return '$_temp0';
  }

  @override
  String get notationStart => 'Let’s play';

  @override
  String notationTapSquare(String square) {
    return 'Tap $square';
  }

  @override
  String get notationNoEdge => 'Now without the letters and numbers!';

  @override
  String notationPlay(String move) {
    return 'Play $move';
  }

  @override
  String get notationWhich => 'Which notation fits this move?';

  @override
  String notationWrongSquare(String square) {
    return 'That was $square. First the street, then the floor.';
  }

  @override
  String notationWrongMove(String words) {
    return 'Not that one. It means: $words.';
  }

  @override
  String notationRight(String words) {
    return 'Yes! $words.';
  }

  @override
  String get notationAids => 'Memory pictures';

  @override
  String notationMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes. Look at the pictures and try again.',
      one: '1 mistake. Almost perfect!',
      zero: 'Not a single mistake!',
    );
    return '$_temp0';
  }

  @override
  String get notationOpera =>
      'You have just read a whole game! Morphy played it in 1858, in a box at the Paris opera.';

  @override
  String starCount(int count) {
    return '$count of 3 stars';
  }

  @override
  String wordsPiece(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'K': 'King',
      'Q': 'Queen',
      'R': 'Rook',
      'B': 'Bishop',
      'N': 'Knight',
      'other': 'Pawn',
    });
    return '$_temp0';
  }

  @override
  String wordsFromFile(String piece, String file) {
    return '$piece from the $file-file';
  }

  @override
  String wordsFromRank(String piece, String rank) {
    return '$piece from row $rank';
  }

  @override
  String wordsFromSquare(String piece, String square) {
    return '$piece from $square';
  }

  @override
  String wordsTo(String piece, String square) {
    return '$piece to $square';
  }

  @override
  String wordsTakes(String piece, String square) {
    return '$piece takes on $square';
  }

  @override
  String wordsBecomes(String move, String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'Q': 'queen',
      'R': 'rook',
      'B': 'bishop',
      'other': 'knight',
    });
    return '$move, becomes a $_temp0';
  }

  @override
  String wordsCheck(String move) {
    return '$move, check';
  }

  @override
  String wordsMate(String move) {
    return '$move, checkmate';
  }

  @override
  String get wordsShort => 'Castles on the king’s side';

  @override
  String get wordsLong => 'Castles on the queen’s side';

  @override
  String get notationWrite => 'Write this move';

  @override
  String notationArrow(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get notationBecomesQueen => 'The pawn becomes a queen.';

  @override
  String get notationErase => 'Erase the last sign';

  @override
  String get notationCheck => 'Check your answer';

  @override
  String writingHint(String hint) {
    String _temp0 = intl.Intl.selectLogic(hint, {
      'piece': 'Who? Start with the letter of the piece.',
      'pawn':
          'Who? A pawn has no letter, so start with the square where it lands.',
      'pawnTakes':
          'Who? A pawn that takes starts with the street it comes from.',
      'castle': 'The king and rook move together. Does the rook jump two squares or three?',
      'which': 'Good so far! Two pieces can go there. Add the street or floor of the one that moves.',
      'takes': 'Good so far! Whack! Something is taken.',
      'square':
          'Good so far! Where does it land? First the street, then the floor.',
      'promotion':
          'Good so far! What does the pawn become? Write = and the letter.',
      'check': 'Good so far! Wow! The king is in check.',
      'mate': 'Good so far! Wow! The king cannot escape.',
      'other': 'This is already complete. Nothing has to be added.',
    });
    return '$_temp0';
  }

  @override
  String get woodpecker => 'Woodpecker training';

  @override
  String get woodpeckerIntro =>
      'A woodpecker taps the same spot until it is through. You solve the same puzzles round after round, each in about half the days, until you see the patterns at a glance.';

  @override
  String get woodpeckerTips =>
      'Work out the whole line before you move: your first try counts. Accuracy comes first, speed follows by itself.';

  @override
  String get woodpeckerCredit =>
      'Based on the training method of Hans Tikkanen and Axel Smith. The puzzles come from Lichess.';

  @override
  String get woodpeckerSize => 'How many puzzles?';

  @override
  String get woodpeckerDifficulty => 'How hard?';

  @override
  String woodpeckerLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'easy': 'Easy',
      'medium': 'Medium',
      'hard': 'Hard',
      'expert': 'Very hard',
      'other': 'Master',
    });
    return '$_temp0';
  }

  @override
  String woodpeckerSchedule(int rounds, String days) {
    return '$rounds rounds, in days: $days';
  }

  @override
  String get woodpeckerStart => 'Start round 1';

  @override
  String woodpeckerContinue(int round) {
    return 'Continue round $round';
  }

  @override
  String woodpeckerNextRound(int round) {
    return 'Start round $round';
  }

  @override
  String woodpeckerNextHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Same puzzles, now in $days days.',
      one: 'Same puzzles, now in 1 day.',
    );
    return '$_temp0 Feel free to rest for a day first.';
  }

  @override
  String woodpeckerRound(int round, int total) {
    return 'Round $round of $total';
  }

  @override
  String woodpeckerDone(int done, int total) {
    return '$done of $total puzzles done';
  }

  @override
  String woodpeckerDaysLeft(int days, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: 'Last day',
    );
    return '$_temp0: about $count a day';
  }

  @override
  String get woodpeckerLate =>
      'The days for this round are over. No problem: finish it at your own pace.';

  @override
  String woodpeckerScore(int correct, int done) {
    return '$correct of $done correct';
  }

  @override
  String woodpeckerPace(int seconds) {
    return '$seconds seconds per puzzle';
  }

  @override
  String woodpeckerRoundDone(int round) {
    return 'Round $round finished!';
  }

  @override
  String get woodpeckerComplete =>
      'You finished every round. These patterns are yours now!';

  @override
  String get woodpeckerNewSet => 'Choose a new set';

  @override
  String get woodpeckerStop => 'Stop with this set';

  @override
  String get woodpeckerStopConfirm =>
      'Stop with this set? You will no longer see its rounds, and you start a new set at round 1.';

  @override
  String get woodpeckerStopYes => 'Stop';

  @override
  String get woodpeckerMissed =>
      'Missed. Follow the arrow to play the solution.';

  @override
  String get woodpeckerMissedDone =>
      'This one counts as missed. You will meet it again next round.';

  @override
  String woodpeckerTime(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String woodpeckerTimeBefore(String now, String before) {
    return '$now. Last round: $before.';
  }

  @override
  String woodpeckerRatings(int from, int to) {
    return 'Puzzle rating $from to $to';
  }

  @override
  String trainMotto(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'notation': 'Seven short games',
      'lessons': 'One idea at a time',
      'topics': '20 patterns to know',
      'woodpecker': 'Faster every round',
      'ahead': 'See it before you play it',
      'other': 'Find the key moves',
    });
    return '$_temp0';
  }

  @override
  String lessonsDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String topicGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'safety': 'Keep your pieces safe',
      'mate': 'Checkmate',
      'tactics': 'Win material',
      'other': 'Endgames',
    });
    return '$_temp0';
  }

  @override
  String get board3d => '3D board';

  @override
  String get board2d => 'Normal board';

  @override
  String get board3dHelp => 'Drag to look around, and pinch to zoom.';

  @override
  String get board3dFailed =>
      'This phone cannot show the 3D board, so the normal board is back.';

  @override
  String get boardMotionTitle => 'Movement on the 3D board';

  @override
  String boardMotion(String speed) {
    String _temp0 = intl.Intl.selectLogic(speed, {
      'off': 'Off',
      'fast': 'Fast',
      'cinematic': 'Like a film',
      'other': 'Normal',
    });
    return '$_temp0';
  }

  @override
  String get changeView => 'Change the view';

  @override
  String get promoteTo => 'Promote the pawn to';

  @override
  String get lookTitle => 'Board and pieces';

  @override
  String get lookHelp =>
      'Choose the surroundings and the armies of the 3D board.';

  @override
  String get lookPlace => 'Board';

  @override
  String get lookWhite => 'White pieces';

  @override
  String get lookBlack => 'Black pieces';

  @override
  String get lookReset => 'Back to the standard board and pieces';

  @override
  String lookCloser(String name) {
    return 'Look closer: $name';
  }

  @override
  String get lookTurn => 'Drag to turn the pieces.';

  @override
  String get lookMove => 'Show a move';

  @override
  String get lookChoose => 'Use these pieces';

  @override
  String get lookChosen => 'You use these pieces';

  @override
  String get training3d => '3D board for training and replays too';

  @override
  String get soundTitle => 'Sound and music';

  @override
  String get soundHelp => 'Moves, surroundings and music.';

  @override
  String get soundOn => 'Sound';

  @override
  String get soundEffects => 'Moves';

  @override
  String get soundPlaces => 'Surroundings';

  @override
  String get soundPlacesHelp => 'Waves, wind or birds, to match your 3D board.';

  @override
  String get soundMusic => 'Music';

  @override
  String get musicShuffle => 'Shuffle';

  @override
  String get musicRepeat => 'Repeat this track';

  @override
  String get musicNext => 'Next track';

  @override
  String musicChoice(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'everything': 'All music',
      'quiet': 'Quiet focus',
      'zen': 'Zen garden',
      'nordic': 'Nordic realm',
      'olympus': 'Olympus',
      'desert': 'Desert journey',
      'jungle': 'Jungle temple',
      'future': 'Future circuit',
      'animals': 'Animal kingdom',
      'other': 'No music',
    });
    return '$_temp0';
  }

  @override
  String musicMood(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'everything': 'Every track, one after another.',
      'quiet': 'Calm piano to think by.',
      'zen': 'Plucked strings and a flute.',
      'nordic': 'Slow strings and deep drums.',
      'olympus': 'Proud, with brass and strings.',
      'desert': 'Mysterious strings and hand drums.',
      'jungle': 'Marimba on a journey.',
      'future': 'Soft synthesizers with a pulse.',
      'animals': 'Cheerful wind instruments.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get planTitle => 'Training plan';

  @override
  String get planOffer =>
      'Get a schedule that fits your level, your goal and your week.';

  @override
  String get planMake => 'Make my plan';

  @override
  String get planOpen => 'Show the plan';

  @override
  String get planNew => 'Make a new plan';

  @override
  String get planIntro =>
      'Answer a few questions. You see your first week before you decide.';

  @override
  String get planLevelQuestion => 'How well do you play?';

  @override
  String get planLevelKnown => 'Your level';

  @override
  String planLevelFrom(int count, int rating) {
    return 'After $count exercises, your puzzle rating is $rating. The plan starts from there and practises your weakest patterns most.';
  }

  @override
  String planLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'beginner': 'I am learning the rules',
      'casual': 'I play now and then',
      'club': 'I play often',
      'other': 'I play in a club or tournaments',
    });
    return '$_temp0';
  }

  @override
  String get planGoalQuestion => 'What do you want to improve?';

  @override
  String planGoal(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'allRound': 'A bit of everything',
      'blunders': 'Fewer blunders',
      'tactics': 'Sharper tactics',
      'calculation': 'Thinking ahead',
      'other': 'Better endgames',
    });
    return '$_temp0';
  }

  @override
  String get planDaysQuestion => 'On which days?';

  @override
  String get planTimeQuestion => 'How much time each day?';

  @override
  String planMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
    );
    return '$_temp0';
  }

  @override
  String get planFirstWeek => 'Your first week';

  @override
  String get planNoDays => 'Choose at least one day.';

  @override
  String get planAdapts =>
      'The plan takes four weeks. Every session is chosen on the day itself, from what you find hard at that moment.';

  @override
  String get planStart => 'Start this plan';

  @override
  String get planKeep => 'Keep my current plan';

  @override
  String get planChange => 'Change the plan';

  @override
  String get planStop => 'Stop the plan';

  @override
  String get planStopConfirm => 'Stop this plan? Your results are kept.';

  @override
  String planWeek(int week, int total) {
    return 'Training plan: week $week of $total';
  }

  @override
  String planToday(int done, int total) {
    return 'Today: $done of $total done';
  }

  @override
  String get planDoneToday => 'Well done! Today\'s training is finished.';

  @override
  String get planRest => 'Today is a rest day.';

  @override
  String planNext(String day) {
    return 'Next training: $day';
  }

  @override
  String get planAnyway => 'Train today anyway';

  @override
  String get planOver => 'Your four weeks are over';

  @override
  String planResult(int done, int planned, int before, int after) {
    return 'You finished $done of $planned sessions. Your puzzle rating went from $before to $after.';
  }

  @override
  String get planThisWeek => 'This week';

  @override
  String planDay(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'done': 'finished',
      'missed': 'missed',
      'today': 'today',
      'coming': 'planned',
      'other': 'rest',
    });
    return '$_temp0';
  }

  @override
  String get planMissed =>
      'Missed a day? Nothing is lost: you simply continue where you were.';

  @override
  String planSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions finished',
      one: '1 session finished',
      zero: 'No sessions finished yet',
    );
    return '$_temp0';
  }

  @override
  String planRating(int before, int now) {
    return 'Puzzle rating: $before at the start, $now now';
  }

  @override
  String get planStepDone => 'Finished';

  @override
  String planStep(String activity, String topic, int number) {
    String _temp0 = intl.Intl.selectLogic(activity, {
      'daily': 'Daily practice',
      'notation': 'Read and write moves',
      'lesson': 'Next lesson',
      'topic': 'Puzzles: $topic',
      'calculate': 'Calculation trainer',
      'woodpecker': 'Woodpecker training',
      'champions': 'Key moments from title games',
      'play': 'Game against level $number',
      'other': 'Review one of your games',
    });
    return '$_temp0';
  }

  @override
  String planWhy(String activity) {
    String _temp0 = intl.Intl.selectLogic(activity, {
      'daily': 'Old exercises return just before you forget them.',
      'notation': 'So that you can follow books and games.',
      'lesson': 'One idea to remember.',
      'topic': 'A pattern you will meet in your own games.',
      'calculate': 'See the position without moving the pieces.',
      'woodpecker': 'Solve the same puzzles again, faster each time.',
      'champions': 'Find the move that decided a title.',
      'play': 'Use what you learned.',
      'other': 'Learn most from your own mistakes.',
    });
    return '$_temp0';
  }

  @override
  String get tourTitle => 'Tour of the app';

  @override
  String get tourOfferTitle => 'New here?';

  @override
  String get tourOffer =>
      'See in two minutes what Blunder Guard can do for you.';

  @override
  String get tourStart => 'Take the tour';

  @override
  String get tourNoThanks => 'No, thanks';

  @override
  String tourPage(int page, int total) {
    return '$page of $total';
  }

  @override
  String tourLook(String name) {
    return 'Take a look: $name';
  }

  @override
  String get tourWelcome =>
      'Welcome! Blunder Guard teaches you to see danger and chances before you move.';

  @override
  String get tourOffline =>
      'Everything works without internet, and nothing leaves your phone.';

  @override
  String get tourMemory =>
      'Exercises come back after 1, 3, 7, 14 and 30 days, so that you remember them.';

  @override
  String get tourTryTitle => 'Try it: mate in one';

  @override
  String get tourTry =>
      'Tap the white rook, then the square where it gives checkmate. You can also drag it.';

  @override
  String get tourTryWrong =>
      'That is not checkmate. Look at the last row, behind Black\'s own pawns.';

  @override
  String get tourTrySolved =>
      'Checkmate! The king is locked in by its own pawns. All exercises work this way.';

  @override
  String get tourTrain =>
      'On Train you choose how to practise. Start training on the home screen picks for you.';

  @override
  String get tourNotation => 'Notation: read and write moves such as Nf3.';

  @override
  String get tourLessons =>
      'Lessons: one idea at a time, with a rule to remember.';

  @override
  String get tourTopics => 'Puzzles by theme: forks, pins, mates and more.';

  @override
  String get tourWoodpecker =>
      'Woodpecker: repeat a set until you see the answers at once.';

  @override
  String get tourAhead =>
      'Calculation trainer: 10,000 short lessons, from seeing the board to whole lines in your head.';

  @override
  String get tourChampions =>
      'Title games: find the moves that made champions.';

  @override
  String get tourPlay =>
      'Play against the computer at eight levels, and take moves back as often as you like.';

  @override
  String get tour3d =>
      '3D board: switch it on during a game or in Settings, and choose from many worlds and armies.';

  @override
  String get tour3dHow =>
      'Drag over the 3D board to look around it, and pinch to zoom in and out.';

  @override
  String get tourReview =>
      'After a game, the engine shows where the chances changed and why.';

  @override
  String get tourImport => 'Import: bring in your games from other chess apps.';

  @override
  String get tourMistakes => 'Your mistakes: each one becomes an exercise.';

  @override
  String get tourProgress =>
      'Progress shows your strong and weak patterns, your streak and your medals.';

  @override
  String get tourSound =>
      'Sound: music and the sounds of nature are off until you choose them.';

  @override
  String get tourBackup => 'Backup: save your progress to a file in Settings.';

  @override
  String get tourPlan =>
      'Not sure where to begin? Answer four questions and get a weekly plan for your level.';

  @override
  String get tourAgain =>
      'You find this tour again in the menu at the top right.';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get wholeBoard => 'Show the whole board';

  @override
  String get dayTimeTitle => 'Time of day';

  @override
  String dayTime(String time) {
    String _temp0 = intl.Intl.selectLogic(time, {
      'morning': 'Morning',
      'afternoon': 'Afternoon',
      'sunset': 'Sunset',
      'night': 'Night',
      'other': 'Same as my clock',
    });
    return '$_temp0';
  }

  @override
  String get livingWorld => 'Living worlds';

  @override
  String get livingWorldHelp =>
      'Water, leaves and animals move around the 3D board. Switch this off to save battery.';

  @override
  String get improvementTitle => 'Am I getting better?';

  @override
  String get improvementMore => 'See my progress';

  @override
  String get improvementHelp =>
      'Your first results compared with your latest. Small changes can be luck, so they count as the same.';

  @override
  String improvementVerdict(String verdict) {
    String _temp0 = intl.Intl.selectLogic(verdict, {
      'better': 'Yes, you are getting better!',
      'same': 'You are holding your level so far.',
      'mixed': 'Better in some areas, weaker in others.',
      'worse': 'Your latest results are weaker than your first. Slow down and check every move.',
      'other': 'It is too early to tell. Keep training to find out.',
    });
    return '$_temp0';
  }

  @override
  String trendName(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'games': 'Mistakes in games',
      'puzzles': 'Puzzle level',
      'other': 'Memory',
    });
    return '$_temp0';
  }

  @override
  String trendDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'better': 'better',
      'worse': 'weaker',
      'other': 'about the same',
    });
    return '$_temp0';
  }

  @override
  String trendChange(String first, String last) {
    return 'From $first to $last';
  }

  @override
  String trendMissing(String measure, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more analysed games needed',
      one: '1 more analysed game needed',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more new puzzles needed',
      one: '1 more new puzzle needed',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more reviews needed',
      one: '1 more review needed',
    );
    String _temp3 = intl.Intl.selectLogic(measure, {
      'games': '$_temp0',
      'puzzles': '$_temp1',
      'other': '$_temp2',
    });
    return '$_temp3';
  }

  @override
  String trendHelp(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'games': 'Serious mistakes per 40 of your moves. Lower is better. Stronger opponents make this harder.',
      'puzzles':
          'How hard the new puzzles are that you can solve. Higher is better.',
      'other': 'How often you solve an earlier exercise without help when it comes back. Higher is better.',
    });
    return '$_temp0';
  }

  @override
  String oneDecimal(double value) {
    final intl.NumberFormat valueNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String valueString = valueNumberFormat.format(value);

    return '$valueString';
  }

  @override
  String get movesTitle => 'Moves';

  @override
  String get copyMoves => 'Copy the moves';

  @override
  String get copyGame => 'Copy the game (PGN)';

  @override
  String get copied => 'Copied. You can paste it anywhere.';

  @override
  String get explainMove => 'Explain this move';

  @override
  String get backToGame => 'Back to the game';

  @override
  String whyBetter(String move) {
    return 'Why $move is better';
  }

  @override
  String whyBest(String move) {
    return '$move was the best move';
  }

  @override
  String whyNearlyBest(String move, String best) {
    return '$move hardly changes the winning chances. The best move was $best.';
  }

  @override
  String whyWorse(String move) {
    return 'What goes wrong after $move';
  }

  @override
  String get whyQuiet =>
      'Nothing is lost at once. The pieces just stand less well, and that shows later. Play both lines to see the difference.';

  @override
  String lineGoes(String line) {
    return 'It can go on like this: $line';
  }

  @override
  String playLine(String move) {
    return 'Play it from $move';
  }

  @override
  String chancesCompared(int best, String better, int left, String played) {
    return 'Winning chances: $best% after $better, $left% after $played.';
  }

  @override
  String get outcomeMate => 'The line ends in checkmate.';

  @override
  String outcomeWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This wins material worth $count pawns.',
      one: 'This wins one pawn.',
    );
    return '$_temp0';
  }

  @override
  String outcomeLoses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This loses material worth $count pawns.',
      one: 'This loses one pawn.',
    );
    return '$_temp0';
  }

  @override
  String outcomeCosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'It costs material worth $count pawns, but there is nothing better.',
      one: 'It costs one pawn, but there is nothing better.',
    );
    return '$_temp0';
  }

  @override
  String outcomeMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The chance to win material worth $count pawns is gone.',
      one: 'The chance to win one pawn is gone.',
    );
    return '$_temp0';
  }

  @override
  String get outcomeEven => 'Neither side loses material in this line.';

  @override
  String factTakes(String piece, String square) {
    return 'It takes $piece on $square.';
  }

  @override
  String get factCheck =>
      'It gives check, so the opponent has to react at once.';

  @override
  String get factCastles =>
      'It brings the king to safety and the rook into the game.';

  @override
  String factSaves(String piece, String square) {
    return 'On $square, $piece was in danger. This move gets it away from there.';
  }

  @override
  String factProtects(String piece, String square) {
    return 'On $square, $piece was in danger. This move solves that.';
  }

  @override
  String factThreatens(String piece, String square) {
    return 'It threatens to win $piece on $square.';
  }

  @override
  String factDevelops(String piece) {
    return 'It brings $piece into the game. In the opening, all your pieces should join in quickly.';
  }

  @override
  String get factCentre =>
      'It takes space in the centre. From there, pieces reach every side of the board.';

  @override
  String get factOpenFile =>
      'It puts the rook on a file without its own pawns, so nothing of yours blocks it.';

  @override
  String get factPassedPawn =>
      'No enemy pawn can stop this pawn any more, and it comes closer to becoming a queen.';

  @override
  String get factActiveKing =>
      'With few pieces left, the king is a strong piece. It walks towards the centre.';

  @override
  String factRoom(String piece, int before, int after) {
    return 'It gives $piece more room: from $before to $after squares.';
  }

  @override
  String factLoses(String piece, String square) {
    return 'On $square, $piece is in danger, and the opponent takes it.';
  }

  @override
  String get factNoCastling =>
      'You can no longer castle, so it is harder to keep the king safe.';

  @override
  String lookNow(String place, String white, String black) {
    return '$place. White: $white. Black: $black.';
  }

  @override
  String get lookFlat => 'Boards and pieces like these need the 3D board.';

  @override
  String get trainer => 'Calculation trainer';

  @override
  String get trainerIntro =>
      'Learn to see moves in your head. The board stands still while you think, and the help slowly fades.';

  @override
  String trainerStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'crawl': 'Crawl',
      'walk': 'Walk',
      'run': 'Run',
      'longWalk': 'Long walk',
      'longRun': 'Long run',
      'runFaster': 'Run faster',
      'other': 'Endgames',
    });
    return '$_temp0';
  }

  @override
  String trainerSkill(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'crawl': 'See the board without looking',
      'walk': 'See one move: checks, loose pieces, mate in 1',
      'run': 'I go, they reply, I go',
      'longWalk': 'One line of 3 or 4 of your own moves',
      'longRun': 'Compare a good, an okay and a bad move',
      'runFaster': 'New positions against the clock',
      'other': 'Play it out against the computer',
    });
    return '$_temp0';
  }

  @override
  String trainerEndgame(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'twoRooks': 'Mate with two rooks',
      'kingQueen': 'Mate with the queen',
      'kingRook': 'Mate with one rook',
      'ruleOfSquare': 'The rule of the square',
      'kingPawnWin': 'King and pawn: win',
      'kingPawnHold': 'King and pawn: hold the draw',
      'lucena': 'Rook ending: Lucena',
      'other': 'Rook ending: Philidor',
    });
    return '$_temp0';
  }

  @override
  String trainerNow(String stage) {
    return 'You are here: $stage';
  }

  @override
  String trainerLevel(int level) {
    return 'Level $level of 10';
  }

  @override
  String trainerNextStage(int good) {
    String _temp0 = intl.Intl.pluralLogic(
      good,
      locale: localeName,
      other: 'One good day done. One more with at least 8 of 10 right opens the next stage.',
      zero: 'The next stage opens after two training days with at least 8 of 10 right.',
    );
    return '$_temp0';
  }

  @override
  String get trainerLast => 'All stages are open. New lessons keep coming.';

  @override
  String trainerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed lessons come back today',
      one: '1 missed lesson comes back today',
    );
    return '$_temp0';
  }

  @override
  String get trainerStart => 'Start 10 lessons';

  @override
  String get trainerStages => 'The stages';

  @override
  String get trainerLocked => 'Not open yet. Tap to start here.';

  @override
  String trainerSkip(String stage) {
    return 'Start at \"$stage\"?';
  }

  @override
  String get trainerSkipHelp =>
      'This stage opens by itself after good training days. If the stages before it are easy for you, you can start here now. They stay open, for the warm-up.';

  @override
  String get trainerSkipYes => 'Start here';

  @override
  String trainerWins(int wins) {
    return '$wins of 3 wins in a row';
  }

  @override
  String get trainerLearned => 'Learned';

  @override
  String trainerOpensWith(String stage) {
    return 'Opens with \"$stage\"';
  }

  @override
  String get trainerRealGames => 'From real games';

  @override
  String get trainerRealGamesHelp =>
      'Puzzles from games between people, solved in the same way. They come back in your daily practice.';

  @override
  String get trainerCharacters => 'The characters';

  @override
  String get trainerCharactersHelp =>
      'Every piece is always the same character with its own colour. That makes lines easier to picture and to remember.';

  @override
  String trainerCharacter(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'pawn': 'Candle: a yellow trail',
      'knight': 'Green frog: slime where it lands',
      'bishop': 'Blue skater: a blue trail',
      'rook': 'Red train: a red trail',
      'queen': 'Purple dragon: a purple trail',
      'other': 'Nervous egg: shakes in check, cracks at mate',
    });
    return '$_temp0';
  }

  @override
  String trainerReported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reported lessons',
      one: '1 reported lesson',
    );
    return '$_temp0';
  }

  @override
  String get trainerReportedHelp => 'You do not get these lessons any more.';

  @override
  String get trainerReportedClear => 'Use them again';

  @override
  String get trainerReport => 'Report this lesson';

  @override
  String get trainerReportDone =>
      'Reported. You will not get this lesson again.';

  @override
  String trainerChoice(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'light': 'Light',
      'dark': 'Dark',
      'yes': 'Yes',
      'other': 'No',
    });
    return '$_temp0';
  }

  @override
  String get trainerNoBoard => 'No board this time. Picture it.';

  @override
  String get trainerTapSquares =>
      'Tap the squares. Tap again to take one back.';

  @override
  String get trainerTapRoute => 'Tap each square where the frog lands.';

  @override
  String get trainerTapMoves =>
      'Tap where the piece stands, then where it goes. Tap a move below to take it back.';

  @override
  String get trainerCheck => 'Check my answer';

  @override
  String get trainerUndo => 'Take back';

  @override
  String get trainerPredict => 'Right! And what will they reply?';

  @override
  String trainerForeseen(String move) {
    return 'Just as you saw: $move. Now your next move.';
  }

  @override
  String trainerOther(String move) {
    return 'Possible, but this time they play $move. Now your next move.';
  }

  @override
  String get trainerShowReply => 'Tell me the reply';

  @override
  String trainerReplyIs(String move) {
    return 'They play $move. Now your next move.';
  }

  @override
  String trainerEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves entered',
      one: '1 move entered',
      zero: 'No moves entered yet',
    );
    return '$_temp0';
  }

  @override
  String trainerTime(String time) {
    return 'Time left: $time';
  }

  @override
  String get trainerRight => 'Right!';

  @override
  String get trainerHalf => 'Right, with a hint. That counts for half.';

  @override
  String get trainerWrong => 'Not right. This lesson comes back tomorrow.';

  @override
  String get trainerTimeUp => 'Time is up. This lesson comes back tomorrow.';

  @override
  String trainerYourMove(int number, String move) {
    return 'Move $number: you played $move.';
  }

  @override
  String trainerGrade(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'green': 'Best',
      'yellow': 'Okay',
      'other': 'Loses',
    });
    return '$_temp0';
  }

  @override
  String get trainerYourChoice => 'your choice';

  @override
  String get trainerReplay => 'Replay';

  @override
  String get trainerStory => 'Remember it like this';

  @override
  String get trainerGiveUp => 'Give up';

  @override
  String trainerMoves(int moves, int best) {
    return 'You: $moves, best: $best';
  }

  @override
  String trainerOwnMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String trainerEnd(String end, String move) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'checkmate': 'Checkmate!',
      'promoted': 'The pawn is through, and the new piece is safe.',
      'wonRook': 'You won the last rook.',
      'held': 'Twenty moves held. That is a draw.',
      'draw': 'A draw. Well held!',
      'wrongStart': 'That first move gives it away.',
      'winGone': 'After $move the win is gone.',
      'drawGone': 'After $move the draw is gone.',
      'drawnInstead': 'It is a draw, so the win is gone.',
      'mated': 'That is checkmate against you.',
      'pawnThrough': 'The pawn got through.',
      'other': 'You gave up.',
    });
    return '$_temp0';
  }

  @override
  String trainerOpened(String stage) {
    return 'New stage open: $stage!';
  }
}
