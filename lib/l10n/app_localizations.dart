import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_nl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('nl'),
  ];

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Learn • Remember • Win'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTrain.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get navTrain;

  /// No description provided for @navPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get navPlay;

  /// No description provided for @navReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get navReview;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily practice'**
  String get homeTitle;

  /// No description provided for @careTitle.
  ///
  /// In en, this message translates to:
  /// **'C.A.R.E. checklist'**
  String get careTitle;

  /// No description provided for @careChecks.
  ///
  /// In en, this message translates to:
  /// **'Checks: look for checks.'**
  String get careChecks;

  /// No description provided for @careAttacks.
  ///
  /// In en, this message translates to:
  /// **'Attacks: find the pieces under attack.'**
  String get careAttacks;

  /// No description provided for @careReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies: consider your opponent\'s best reply.'**
  String get careReplies;

  /// No description provided for @careEvaluate.
  ///
  /// In en, this message translates to:
  /// **'Evaluate: compare the resulting position.'**
  String get careEvaluate;

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your imported and played games will appear here.'**
  String get reviewEmpty;

  /// No description provided for @progressEmpty.
  ///
  /// In en, this message translates to:
  /// **'No results yet. Finish your first exercise to see your progress.'**
  String get progressEmpty;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Use device language'**
  String get languageSystem;

  /// No description provided for @licencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licencesTitle;

  /// No description provided for @startTraining.
  ///
  /// In en, this message translates to:
  /// **'Start training'**
  String get startTraining;

  /// No description provided for @extraPractice.
  ///
  /// In en, this message translates to:
  /// **'Practise more'**
  String get extraPractice;

  /// No description provided for @dailyDone.
  ///
  /// In en, this message translates to:
  /// **'You have finished today\'s training.'**
  String get dailyDone;

  /// No description provided for @dailyReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reviews due} =1{1 review due} other{{count} reviews due}}'**
  String dailyReviews(int count);

  /// No description provided for @dailyNew.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new puzzles} =1{1 new puzzle} other{{count} new puzzles}}'**
  String dailyNew(int count);

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Start a streak today} =1{1 day in a row} other{{count} days in a row}}'**
  String dayStreak(int count);

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading this page.'**
  String get loadFailed;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @damagedData.
  ///
  /// In en, this message translates to:
  /// **'Your saved progress was damaged, so Blunder Guard started fresh. The old file has been kept.'**
  String get damagedData;

  /// No description provided for @lessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessons;

  /// No description provided for @puzzlesByTopic.
  ///
  /// In en, this message translates to:
  /// **'Puzzles by topic'**
  String get puzzlesByTopic;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @sectionThreats.
  ///
  /// In en, this message translates to:
  /// **'Threat awareness'**
  String get sectionThreats;

  /// No description provided for @sectionMiddlegame.
  ///
  /// In en, this message translates to:
  /// **'Middlegame'**
  String get sectionMiddlegame;

  /// No description provided for @sectionEndgame.
  ///
  /// In en, this message translates to:
  /// **'Endgame'**
  String get sectionEndgame;

  /// No description provided for @sectionReview.
  ///
  /// In en, this message translates to:
  /// **'Think ahead'**
  String get sectionReview;

  /// No description provided for @puzzleProgress.
  ///
  /// In en, this message translates to:
  /// **'Puzzle {current} of {total}'**
  String puzzleProgress(int current, int total);

  /// No description provided for @whiteToMove.
  ///
  /// In en, this message translates to:
  /// **'White to move'**
  String get whiteToMove;

  /// No description provided for @blackToMove.
  ///
  /// In en, this message translates to:
  /// **'Black to move'**
  String get blackToMove;

  /// No description provided for @coach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get coach;

  /// No description provided for @findBestMove.
  ///
  /// In en, this message translates to:
  /// **'Find the best move.'**
  String get findBestMove;

  /// No description provided for @findMateIn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Find checkmate in one move.} other{Find checkmate in {count} moves.}}'**
  String findMateIn(int count);

  /// No description provided for @goodKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Good move. Now find the next one.'**
  String get goodKeepGoing;

  /// No description provided for @notBest.
  ///
  /// In en, this message translates to:
  /// **'That is not the best move. Look again.'**
  String get notBest;

  /// No description provided for @solvedUnaided.
  ///
  /// In en, this message translates to:
  /// **'Correct, without any help!'**
  String get solvedUnaided;

  /// No description provided for @solvedAided.
  ///
  /// In en, this message translates to:
  /// **'Solved. You will see this one again tomorrow.'**
  String get solvedAided;

  /// No description provided for @solvedPractice.
  ///
  /// In en, this message translates to:
  /// **'Solved.'**
  String get solvedPractice;

  /// No description provided for @nextReview.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Next review tomorrow.} other{Next review in {days} days.}}'**
  String nextReview(int days);

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @hintPiece.
  ///
  /// In en, this message translates to:
  /// **'Hint: which piece?'**
  String get hintPiece;

  /// No description provided for @hintMove.
  ///
  /// In en, this message translates to:
  /// **'Show the move'**
  String get hintMove;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @sessionDone.
  ///
  /// In en, this message translates to:
  /// **'Training finished'**
  String get sessionDone;

  /// No description provided for @sessionResult.
  ///
  /// In en, this message translates to:
  /// **'{unaided} of {total} solved without help'**
  String sessionResult(int unaided, int total);

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backHome;

  /// No description provided for @careShort.
  ///
  /// In en, this message translates to:
  /// **'Checks • Attacks • Replies • Evaluate'**
  String get careShort;

  /// No description provided for @noPuzzlesLeft.
  ///
  /// In en, this message translates to:
  /// **'You have seen every puzzle on this topic. They will return as reviews.'**
  String get noPuzzlesLeft;

  /// No description provided for @lessonStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String lessonStep(int current, int total);

  /// No description provided for @lessonWrong.
  ///
  /// In en, this message translates to:
  /// **'Not this move. Try again.'**
  String get lessonWrong;

  /// No description provided for @lessonAlsoWorks.
  ///
  /// In en, this message translates to:
  /// **'That move works too. Can you also find the idea of this lesson?'**
  String get lessonAlsoWorks;

  /// No description provided for @nextMove.
  ///
  /// In en, this message translates to:
  /// **'Next move'**
  String get nextMove;

  /// No description provided for @rememberRule.
  ///
  /// In en, this message translates to:
  /// **'Remember'**
  String get rememberRule;

  /// No description provided for @statRating.
  ///
  /// In en, this message translates to:
  /// **'Training level'**
  String get statRating;

  /// No description provided for @statSolved.
  ///
  /// In en, this message translates to:
  /// **'Exercises done'**
  String get statSolved;

  /// No description provided for @statUnaided.
  ///
  /// In en, this message translates to:
  /// **'Solved without help'**
  String get statUnaided;

  /// No description provided for @statMastered.
  ///
  /// In en, this message translates to:
  /// **'Patterns mastered'**
  String get statMastered;

  /// No description provided for @statMasteredHelp.
  ///
  /// In en, this message translates to:
  /// **'Mastered means recalled without help in three spaced reviews.'**
  String get statMasteredHelp;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @ofTotal.
  ///
  /// In en, this message translates to:
  /// **'{value} of {total}'**
  String ofTotal(int value, int total);

  /// No description provided for @squareEmpty.
  ///
  /// In en, this message translates to:
  /// **'{square}, empty'**
  String squareEmpty(String square);

  /// No description provided for @squarePiece.
  ///
  /// In en, this message translates to:
  /// **'{square}, {piece}'**
  String squarePiece(String square, String piece);

  /// No description provided for @pieceName.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{white} other{black}} {role, select, king{king} queen{queen} rook{rook} bishop{bishop} knight{knight} other{pawn}}'**
  String pieceName(String side, String role);

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get selected;

  /// No description provided for @topicName.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, hangingPiece{Hanging pieces} trappedPiece{Trapped pieces} defensiveMove{Defence} mateIn1{Mate in one} mateIn2{Mate in two} backRankMate{Back-rank mate} fork{Forks} pin{Pins} skewer{Skewers} discoveredAttack{Discovered attacks} capturingDefender{Removing the defender} deflection{Deflection} attraction{Attraction} exposedKing{Exposed king} kingsideAttack{Kingside attack} promotion{Promotion} pawnEndgame{Pawn endgames} rookEndgame{Rook endgames} queenEndgame{Queen endgames} minorPieceEndgame{Bishop and knight endgames} other{}}'**
  String topicName(String topic);

  /// No description provided for @topicRule.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, hangingPiece{A piece without enough protection can simply be taken.} trappedPiece{Attack a piece that has no safe square to go to.} defensiveMove{When you are under attack, look for the one move that holds.} mateIn1{Look at every check before anything else.} mateIn2{Find the check that leaves only one reply, then finish.} backRankMate{A king shut in by its own pawns is weak on the last rank.} fork{One move attacks two targets, and only one can be saved.} pin{A pinned piece cannot move without exposing what is behind it.} skewer{Attack the valuable piece in front to win the one behind it.} discoveredAttack{Move one piece to open the line of another.} capturingDefender{Take the piece that protects your real target.} deflection{Force a defender away from its job.} attraction{Lure a piece to a square where it can be hit.} exposedKing{A king without cover cannot answer every check.} kingsideAttack{Bring more attackers to the king than there are defenders.} promotion{Clear the way and turn the pawn into a queen.} pawnEndgame{Count the moves and use your king.} rookEndgame{Keep your rook active.} queenEndgame{Use checks to improve your queen with every move.} minorPieceEndgame{Place your minor piece where it stops pawns and helps your king.} other{}}'**
  String topicRule(String topic);

  /// No description provided for @playIntro.
  ///
  /// In en, this message translates to:
  /// **'Play a full game. Afterwards you can review your mistakes.'**
  String get playIntro;

  /// No description provided for @yourColour.
  ///
  /// In en, this message translates to:
  /// **'Your colour'**
  String get yourColour;

  /// No description provided for @white.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get white;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get random;

  /// No description provided for @opponentLevel.
  ///
  /// In en, this message translates to:
  /// **'Opponent: level {level} of 8'**
  String opponentLevel(int level);

  /// No description provided for @levelHint.
  ///
  /// In en, this message translates to:
  /// **'{level, select, level1{Relaxed: makes a mistake now and then} level2{Casual club player} level3{Solid club player} level4{Strong club player} level5{Very strong club player} level6{Master strength} level7{Beyond master strength} other{Full power: Stockfish without a limit}}'**
  String levelHint(String level);

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @yourMove.
  ///
  /// In en, this message translates to:
  /// **'Your move.'**
  String get yourMove;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'The computer is thinking…'**
  String get thinking;

  /// No description provided for @engineFailed.
  ///
  /// In en, this message translates to:
  /// **'The computer opponent stopped working.'**
  String get engineFailed;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @resign.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get resign;

  /// No description provided for @resignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Do you want to resign this game?'**
  String get resignConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You won!'**
  String get youWon;

  /// No description provided for @youLost.
  ///
  /// In en, this message translates to:
  /// **'You lost.'**
  String get youLost;

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'Draw.'**
  String get draw;

  /// No description provided for @endReason.
  ///
  /// In en, this message translates to:
  /// **'{end, select, checkmate{By checkmate} stalemate{By stalemate} insufficientMaterial{Neither side can give mate} repetition{The same position occurred three times} fiftyMoves{Fifty moves without a capture or pawn move} other{By resignation}}'**
  String endReason(String end);

  /// No description provided for @importGames.
  ///
  /// In en, this message translates to:
  /// **'Import games'**
  String get importGames;

  /// No description provided for @importHelp.
  ///
  /// In en, this message translates to:
  /// **'Paste a game in PGN format, open a PGN file, or share a game to Blunder Guard from another chess app.'**
  String get importHelp;

  /// No description provided for @pgnText.
  ///
  /// In en, this message translates to:
  /// **'PGN text'**
  String get pgnText;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openFile;

  /// No description provided for @readGames.
  ///
  /// In en, this message translates to:
  /// **'Read games'**
  String get readGames;

  /// No description provided for @gamesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No games found} =1{1 game found} other{{count} games found}}'**
  String gamesFound(int count);

  /// No description provided for @gamesSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game could not be read and will be skipped.} other{{count} games could not be read and will be skipped.}}'**
  String gamesSkipped(int count);

  /// No description provided for @pgnUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This text contains no complete, legal chess game. Check that you copied the whole game.'**
  String get pgnUnreadable;

  /// No description provided for @fileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file could not be opened.'**
  String get fileUnreadable;

  /// No description provided for @whoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Which player are you?'**
  String get whoAreYou;

  /// No description provided for @notSure.
  ///
  /// In en, this message translates to:
  /// **'Not in this list'**
  String get notSure;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @gamesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{You already had these games} =1{1 game added} other{{count} games added}}'**
  String gamesAdded(int count);

  /// No description provided for @gameAnalysed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get gameAnalysed;

  /// No description provided for @gameTitle.
  ///
  /// In en, this message translates to:
  /// **'{white} – {black}'**
  String gameTitle(String white, String black);

  /// No description provided for @youPlayed.
  ///
  /// In en, this message translates to:
  /// **'Which side did you play?'**
  String get youPlayed;

  /// No description provided for @findMistakes.
  ///
  /// In en, this message translates to:
  /// **'Find my mistakes'**
  String get findMistakes;

  /// No description provided for @analysing.
  ///
  /// In en, this message translates to:
  /// **'Looking for mistakes… {value}%'**
  String analysing(int value);

  /// No description provided for @analysisNote.
  ///
  /// In en, this message translates to:
  /// **'You can leave this page. The analysis pauses when you leave the app.'**
  String get analysisNote;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @analysisFailed.
  ///
  /// In en, this message translates to:
  /// **'The analysis stopped unexpectedly. Finished moves are kept.'**
  String get analysisFailed;

  /// No description provided for @noMistakes.
  ///
  /// In en, this message translates to:
  /// **'No clear mistakes found. Well played!'**
  String get noMistakes;

  /// No description provided for @keyMistakes.
  ///
  /// In en, this message translates to:
  /// **'Key mistakes'**
  String get keyMistakes;

  /// No description provided for @severity.
  ///
  /// In en, this message translates to:
  /// **'{level, select, inaccuracy{Inaccuracy} mistake{Mistake} other{Blunder}}'**
  String severity(String level);

  /// No description provided for @chanceDrop.
  ///
  /// In en, this message translates to:
  /// **'Winning chances fell from {before}% to {after}%.'**
  String chanceDrop(int before, int after);

  /// No description provided for @strongestReply.
  ///
  /// In en, this message translates to:
  /// **'Strongest reply: {move}'**
  String strongestReply(String move);

  /// No description provided for @showOnBoard.
  ///
  /// In en, this message translates to:
  /// **'Show on the board'**
  String get showOnBoard;

  /// No description provided for @whiteChance.
  ///
  /// In en, this message translates to:
  /// **'White\'s winning chances: {value}%'**
  String whiteChance(int value);

  /// No description provided for @firstPosition.
  ///
  /// In en, this message translates to:
  /// **'First position'**
  String get firstPosition;

  /// No description provided for @previousMove.
  ///
  /// In en, this message translates to:
  /// **'Previous move'**
  String get previousMove;

  /// No description provided for @lastPosition.
  ///
  /// In en, this message translates to:
  /// **'Last position'**
  String get lastPosition;

  /// No description provided for @startPosition.
  ///
  /// In en, this message translates to:
  /// **'Starting position'**
  String get startPosition;

  /// No description provided for @deleteGame.
  ///
  /// In en, this message translates to:
  /// **'Delete game'**
  String get deleteGame;

  /// No description provided for @deleteGameConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this game and the exercises made from it? This cannot be undone.'**
  String get deleteGameConfirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @gameGone.
  ///
  /// In en, this message translates to:
  /// **'This game no longer exists.'**
  String get gameGone;

  /// No description provided for @reviewGame.
  ///
  /// In en, this message translates to:
  /// **'Review this game'**
  String get reviewGame;

  /// No description provided for @ownMistake.
  ///
  /// In en, this message translates to:
  /// **'From your own game'**
  String get ownMistake;

  /// No description provided for @youPlayedInstead.
  ///
  /// In en, this message translates to:
  /// **'In the game you played {move}.'**
  String youPlayedInstead(String move);

  /// No description provided for @theRole.
  ///
  /// In en, this message translates to:
  /// **'{role, select, king{the king} queen{the queen} rook{the rook} bishop{the bishop} knight{the knight} other{the pawn}}'**
  String theRole(String role);

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String listAnd(String first, String second);

  /// No description provided for @whyBackRank.
  ///
  /// In en, this message translates to:
  /// **'The king is shut in by its own pieces, so a check on the back rank is mate.'**
  String get whyBackRank;

  /// No description provided for @whyMate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It is checkmate at once.} other{It forces checkmate in {count} moves.}}'**
  String whyMate(int count);

  /// No description provided for @whyFork.
  ///
  /// In en, this message translates to:
  /// **'From {square}, {actor} attacks {targets} at the same time.'**
  String whyFork(String square, String actor, String targets);

  /// No description provided for @whySkewer.
  ///
  /// In en, this message translates to:
  /// **'It attacks {front}. When that piece moves away, {back} behind it is lost.'**
  String whySkewer(String front, String back);

  /// No description provided for @whyDiscovered.
  ///
  /// In en, this message translates to:
  /// **'The move opens the line of {actor}, which then wins {target}.'**
  String whyDiscovered(String actor, String target);

  /// No description provided for @whyDefender.
  ///
  /// In en, this message translates to:
  /// **'It takes {actor}, the only defender of {target}.'**
  String whyDefender(String actor, String target);

  /// No description provided for @whyTrapped.
  ///
  /// In en, this message translates to:
  /// **'There is no safe square left for {target} on {square}.'**
  String whyTrapped(String target, String square);

  /// No description provided for @whyPin.
  ///
  /// In en, this message translates to:
  /// **'On {square}, {target} shields the king and cannot get away.'**
  String whyPin(String target, String square);

  /// No description provided for @whyHanging.
  ///
  /// In en, this message translates to:
  /// **'Nothing protects {target} on {square}.'**
  String whyHanging(String target, String square);

  /// No description provided for @missedChance.
  ///
  /// In en, this message translates to:
  /// **'You missed a chance: {topic}.'**
  String missedChance(String topic);

  /// No description provided for @missedMate.
  ///
  /// In en, this message translates to:
  /// **'You missed a forced checkmate.'**
  String get missedMate;

  /// No description provided for @whyReply.
  ///
  /// In en, this message translates to:
  /// **'Why {move} is strong: {reason}'**
  String whyReply(String move, String reason);

  /// No description provided for @extraAttention.
  ///
  /// In en, this message translates to:
  /// **'Extra attention today: {topic}'**
  String extraAttention(String topic);

  /// No description provided for @patternsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get patternsTitle;

  /// No description provided for @patternsHelp.
  ///
  /// In en, this message translates to:
  /// **'Based on your recent answers and the mistakes in your own games.'**
  String get patternsHelp;

  /// No description provided for @skillLevel.
  ///
  /// In en, this message translates to:
  /// **'{level, select, weak{Needs practice} strong{Strong} other{Improving}}'**
  String skillLevel(String level);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievement.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, firstLesson{Finish your first lesson} allLessons{Finish every lesson} tenMastered{Master 10 patterns} hundredMastered{Master 100 patterns} allTopics{Try every kind of puzzle} ownMistakesFixed{Correct 5 mistakes from your own games} comeback{Solve 10 puzzles that once beat you} weekStreak{Train 7 days in a row} other{Review 5 of your games}}'**
  String achievement(String goal);

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get earned;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backupTitle;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'Your progress is only stored on this phone. Save a copy to keep it safe or to move to another phone.'**
  String get backupHelp;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get backupSave;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get backupRestore;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @backupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved.'**
  String get backupSaveFailed;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Your progress has been restored.'**
  String get backupRestored;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a usable Blunder Guard backup. Nothing was changed.'**
  String get backupInvalid;

  /// No description provided for @backupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace all progress and games on this phone with the backup? This cannot be undone.'**
  String get backupConfirm;

  /// No description provided for @replace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get replace;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'Blunder Guard works completely offline. It has no account, no advertising and no tracking, and it cannot use the internet. Your games and progress stay on this phone, unless you save or share them yourself.'**
  String get privacyText;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Blunder Guard'**
  String get aboutTitle;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'Blunder Guard is free software under the GNU General Public License, version 3. Chess analysis by Stockfish. Puzzles and championship games from Lichess.'**
  String get aboutText;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code: {url}'**
  String sourceCode(String url);

  /// No description provided for @playHeading.
  ///
  /// In en, this message translates to:
  /// **'Your • move'**
  String get playHeading;

  /// No description provided for @sectionTraps.
  ///
  /// In en, this message translates to:
  /// **'Traps for your opponent'**
  String get sectionTraps;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate {moves} moves ahead'**
  String calculate(int moves);

  /// No description provided for @calculateTask.
  ///
  /// In en, this message translates to:
  /// **'Picture the moves in your head. Tap where the piece stands now, then where it goes.'**
  String get calculateTask;

  /// No description provided for @patternQuiz.
  ///
  /// In en, this message translates to:
  /// **'Recognise the pattern'**
  String get patternQuiz;

  /// No description provided for @patternQuizHelp.
  ///
  /// In en, this message translates to:
  /// **'Watch the moves and name the idea behind them.'**
  String get patternQuizHelp;

  /// No description provided for @patternQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which pattern was this?'**
  String get patternQuestion;

  /// No description provided for @patternRight.
  ///
  /// In en, this message translates to:
  /// **'Right!'**
  String get patternRight;

  /// No description provided for @patternWrong.
  ///
  /// In en, this message translates to:
  /// **'This was: {name}'**
  String patternWrong(String name);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get playAgain;

  /// No description provided for @quizResult.
  ///
  /// In en, this message translates to:
  /// **'You recognised {right} of {total}.'**
  String quizResult(int right, int total);

  /// No description provided for @topicMemory.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, hangingPiece{Picture a coat falling off its hook. Loose pieces drop off.} trappedPiece{Picture a bird in a cage. Close the door before you grab it.} defensiveMove{Picture an umbrella. Open it before the rain starts.} mateIn1{Picture a knock on the king’s door. Try every knock first.} mateIn2{Picture two steps, push and catch. The first check pushes, the second catches.} backRankMate{Picture a king locked in his own cellar. Give yours a window.} fork{Picture a dinner fork with two peas on it. One stab, two targets.} pin{Picture a butterfly pinned to a board. It cannot fly away.} skewer{Picture meat on a skewer. The big piece is in front, the small one behind.} discoveredAttack{Picture a curtain opening. The danger was behind it all along.} capturingDefender{Picture a castle without its guard. Remove the guard and walk in.} deflection{Picture a goalkeeper called away. The goal is empty.} attraction{Picture cheese in a mousetrap. Offer it and snap shut.} exposedKing{Picture a king without a coat in the snow. Keep the cold wind blowing.} kingsideAttack{Picture a crowd at one door. Bring one more than they can hold.} promotion{Picture a runner near the finish. Clear the track.} pawnEndgame{Picture a race. Count the steps before you run.} rookEndgame{Picture a watchdog. It works on open ground, not in its kennel.} queenEndgame{Picture a sheepdog. She drives the king with checks.} minorPieceEndgame{Picture a gatekeeper. One piece on the right square stops every pawn.} other{}}'**
  String topicMemory(String topic);

  /// No description provided for @championGames.
  ///
  /// In en, this message translates to:
  /// **'World championship games'**
  String get championGames;

  /// No description provided for @openTitle.
  ///
  /// In en, this message translates to:
  /// **'World Championship {year}'**
  String openTitle(String year);

  /// No description provided for @womenTitle.
  ///
  /// In en, this message translates to:
  /// **'Women’s World Championship {year}'**
  String womenTitle(String year);

  /// No description provided for @matchScore.
  ///
  /// In en, this message translates to:
  /// **'{score} in {place}'**
  String matchScore(String score, String place);

  /// No description provided for @tieBreakScore.
  ///
  /// In en, this message translates to:
  /// **'Tie-break: {score}'**
  String tieBreakScore(String score);

  /// No description provided for @gameNumber.
  ///
  /// In en, this message translates to:
  /// **'Game {number}'**
  String gameNumber(int number);

  /// No description provided for @tieBreakGame.
  ///
  /// In en, this message translates to:
  /// **'Tie-break {number}'**
  String tieBreakGame(int number);

  /// No description provided for @gameAndResult.
  ///
  /// In en, this message translates to:
  /// **'{players}, {result}'**
  String gameAndResult(String players, String result);

  /// No description provided for @famousGame.
  ///
  /// In en, this message translates to:
  /// **'Famous game'**
  String get famousGame;

  /// No description provided for @keyMoments.
  ///
  /// In en, this message translates to:
  /// **'Key moments'**
  String get keyMoments;

  /// No description provided for @keyMomentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No key moments to practise} =1{1 key moment} other{{count} key moments}}'**
  String keyMomentCount(int count);

  /// No description provided for @practiseMoments.
  ///
  /// In en, this message translates to:
  /// **'Find the key moves yourself'**
  String get practiseMoments;

  /// No description provided for @noKeyMoments.
  ///
  /// In en, this message translates to:
  /// **'This game was so balanced that no single move stood out. Replay it to see how both sides avoid trouble.'**
  String get noKeyMoments;

  /// No description provided for @momentLabel.
  ///
  /// In en, this message translates to:
  /// **'Move {number}, {side, select, white{White} other{Black}} to play'**
  String momentLabel(int number, String side);

  /// No description provided for @momentProgress.
  ///
  /// In en, this message translates to:
  /// **'Key moment {current} of {total}'**
  String momentProgress(int current, int total);

  /// No description provided for @momentTask.
  ///
  /// In en, this message translates to:
  /// **'{player} is to move. What would you play?'**
  String momentTask(String player);

  /// No description provided for @sameAsChampion.
  ///
  /// In en, this message translates to:
  /// **'You played the same move as {player}!'**
  String sameAsChampion(String player);

  /// No description provided for @goodAsChampion.
  ///
  /// In en, this message translates to:
  /// **'Just as good as {player}’s move, {move}.'**
  String goodAsChampion(String player, String move);

  /// No description provided for @betterThanChampion.
  ///
  /// In en, this message translates to:
  /// **'You found what {player} missed! The game went {move}.'**
  String betterThanChampion(String player, String move);

  /// No description provided for @championFound.
  ///
  /// In en, this message translates to:
  /// **'{player} found {move}.'**
  String championFound(String player, String move);

  /// No description provided for @championMissed.
  ///
  /// In en, this message translates to:
  /// **'The best move was {best}. {player} missed it and played {move}.'**
  String championMissed(String best, String player, String move);

  /// No description provided for @otherMoves.
  ///
  /// In en, this message translates to:
  /// **'Any other move gives away at least {loss}% winning chances.'**
  String otherMoves(int loss);

  /// No description provided for @bestLine.
  ///
  /// In en, this message translates to:
  /// **'Best play: {line}'**
  String bestLine(String line);

  /// No description provided for @closeApp.
  ///
  /// In en, this message translates to:
  /// **'Close app'**
  String get closeApp;

  /// No description provided for @keyMovesFound.
  ///
  /// In en, this message translates to:
  /// **'{found} of {total} key moves found'**
  String keyMovesFound(int found, int total);

  /// No description provided for @momentFound.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get momentFound;

  /// No description provided for @momentMissed.
  ///
  /// In en, this message translates to:
  /// **'Not found yet'**
  String get momentMissed;

  /// No description provided for @notation.
  ///
  /// In en, this message translates to:
  /// **'Read and write moves'**
  String get notation;

  /// No description provided for @notationIntro.
  ///
  /// In en, this message translates to:
  /// **'Chess notation is a secret code that anyone can learn. Every move is a tiny story: who moves, where to, and what happens.'**
  String get notationIntro;

  /// No description provided for @notationLevel.
  ///
  /// In en, this message translates to:
  /// **'{level, select, squares{Find the address} pieces{Who is moving?} signs{Swords and prison bars} special{Special moves} name{Crack the code} write{Write it yourself} other{Read a whole game}}'**
  String notationLevel(String level);

  /// No description provided for @notationLevelHelp.
  ///
  /// In en, this message translates to:
  /// **'{level, select, squares{Squares such as e4} pieces{Letters such as N and Q} signs{Signs such as x, + and #} special{Castling, promotion and more} name{See a move, choose its notation} write{See a move, write its notation} other{Play a famous game from its notation}}'**
  String notationLevelHelp(String level);

  /// No description provided for @notationAnimals.
  ///
  /// In en, this message translates to:
  /// **'🐒 Ape, 🐻 Bear, 🐱 Cat, 🐶 Dog, 🐘 Elephant, 🦊 Fox, 🐐 Goat, 🐴 Horse'**
  String get notationAnimals;

  /// No description provided for @notationAnimalsHelp.
  ///
  /// In en, this message translates to:
  /// **'An animal lives in every street. Say the row aloud three times:'**
  String get notationAnimalsHelp;

  /// No description provided for @notationAid.
  ///
  /// In en, this message translates to:
  /// **'{sign, select, address{Every square has an address. First the street: a letter from a to h. Then the floor: a number from 1 to 8. So walk first, then climb the stairs.} king{King. The first letter of his name.} queen{Queen. The Q is a round crown with a ribbon.} rook{Rook. Think of a rock-solid tower.} bishop{Bishop. He makes a beeline along the diagonal.} knight{Knight. The king already took the K. So listen to the horse: Nnneigh!} pawn{Pawn. Too small to get a letter. If you see only an address, a pawn moves there.} takes{Takes. Two crossed swords: there is a fight.} check{Check. The cross of a first-aid kit: the king needs help now.} mate{Checkmate. The bars of a prison: the king is locked in.} good{A good move. Somebody shouts: wow! Two of them mean brilliant.} bad{A mistake. Huh, why? Two of them mean a blunder.} castleShort{Castling on the king’s side. Count the circles: the rook jumps two squares.} castleLong{Castling on the queen’s side. Three circles: the rook jumps three squares.} which{Two knights can go to d2. The extra letter tells you which: the one from b street.} promotion{A pawn reaches the last row. Read = as “becomes”: the pawn becomes a queen.} read{Read it with four words: Who? Whack! Where? Wow! Who: the knight. Whack: it takes something. Where: on f3. Wow: check!} write{Writing uses the same four words, in the same order: Who? Whack! Where? Wow! Skip what does not happen.} who{Who? Write the letter of the piece. A pawn has no letter.} whack{Whack! Write x, but only if something is taken.} where{Where? Write the square where the piece lands, never where it came from.} wow{Wow! End with + for check or # for mate. For a quiet move you are already done.} pawnTakes{A pawn that takes gives its own street first: the pawn from the e-file takes on d5.} other{One number holds two moves: first White, then Black. Like a dance: step, step.}}'**
  String notationAid(String sign);

  /// No description provided for @notationStart.
  ///
  /// In en, this message translates to:
  /// **'Let’s play'**
  String get notationStart;

  /// No description provided for @notationTapSquare.
  ///
  /// In en, this message translates to:
  /// **'Tap {square}'**
  String notationTapSquare(String square);

  /// No description provided for @notationNoEdge.
  ///
  /// In en, this message translates to:
  /// **'Now without the letters and numbers!'**
  String get notationNoEdge;

  /// No description provided for @notationPlay.
  ///
  /// In en, this message translates to:
  /// **'Play {move}'**
  String notationPlay(String move);

  /// No description provided for @notationWhich.
  ///
  /// In en, this message translates to:
  /// **'Which notation fits this move?'**
  String get notationWhich;

  /// No description provided for @notationWrongSquare.
  ///
  /// In en, this message translates to:
  /// **'That was {square}. First the street, then the floor.'**
  String notationWrongSquare(String square);

  /// No description provided for @notationWrongMove.
  ///
  /// In en, this message translates to:
  /// **'Not that one. It means: {words}.'**
  String notationWrongMove(String words);

  /// No description provided for @notationRight.
  ///
  /// In en, this message translates to:
  /// **'Yes! {words}.'**
  String notationRight(String words);

  /// No description provided for @notationAids.
  ///
  /// In en, this message translates to:
  /// **'Memory pictures'**
  String get notationAids;

  /// No description provided for @notationMistakes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not a single mistake!} =1{1 mistake. Almost perfect!} other{{count} mistakes. Look at the pictures and try again.}}'**
  String notationMistakes(int count);

  /// No description provided for @notationOpera.
  ///
  /// In en, this message translates to:
  /// **'You have just read a whole game! Morphy played it in 1858, in a box at the Paris opera.'**
  String get notationOpera;

  /// No description provided for @starCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of 3 stars'**
  String starCount(int count);

  /// No description provided for @wordsPiece.
  ///
  /// In en, this message translates to:
  /// **'{role, select, K{King} Q{Queen} R{Rook} B{Bishop} N{Knight} other{Pawn}}'**
  String wordsPiece(String role);

  /// No description provided for @wordsFromFile.
  ///
  /// In en, this message translates to:
  /// **'{piece} from the {file}-file'**
  String wordsFromFile(String piece, String file);

  /// No description provided for @wordsFromRank.
  ///
  /// In en, this message translates to:
  /// **'{piece} from row {rank}'**
  String wordsFromRank(String piece, String rank);

  /// No description provided for @wordsFromSquare.
  ///
  /// In en, this message translates to:
  /// **'{piece} from {square}'**
  String wordsFromSquare(String piece, String square);

  /// No description provided for @wordsTo.
  ///
  /// In en, this message translates to:
  /// **'{piece} to {square}'**
  String wordsTo(String piece, String square);

  /// No description provided for @wordsTakes.
  ///
  /// In en, this message translates to:
  /// **'{piece} takes on {square}'**
  String wordsTakes(String piece, String square);

  /// No description provided for @wordsBecomes.
  ///
  /// In en, this message translates to:
  /// **'{move}, becomes a {role, select, Q{queen} R{rook} B{bishop} other{knight}}'**
  String wordsBecomes(String move, String role);

  /// No description provided for @wordsCheck.
  ///
  /// In en, this message translates to:
  /// **'{move}, check'**
  String wordsCheck(String move);

  /// No description provided for @wordsMate.
  ///
  /// In en, this message translates to:
  /// **'{move}, checkmate'**
  String wordsMate(String move);

  /// No description provided for @wordsShort.
  ///
  /// In en, this message translates to:
  /// **'Castles on the king’s side'**
  String get wordsShort;

  /// No description provided for @wordsLong.
  ///
  /// In en, this message translates to:
  /// **'Castles on the queen’s side'**
  String get wordsLong;

  /// No description provided for @notationWrite.
  ///
  /// In en, this message translates to:
  /// **'Write this move'**
  String get notationWrite;

  /// No description provided for @notationArrow.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String notationArrow(String from, String to);

  /// No description provided for @notationBecomesQueen.
  ///
  /// In en, this message translates to:
  /// **'The pawn becomes a queen.'**
  String get notationBecomesQueen;

  /// No description provided for @notationErase.
  ///
  /// In en, this message translates to:
  /// **'Erase the last sign'**
  String get notationErase;

  /// No description provided for @notationCheck.
  ///
  /// In en, this message translates to:
  /// **'Check your answer'**
  String get notationCheck;

  /// No description provided for @writingHint.
  ///
  /// In en, this message translates to:
  /// **'{hint, select, piece{Who? Start with the letter of the piece.} pawn{Who? A pawn has no letter, so start with the square where it lands.} pawnTakes{Who? A pawn that takes starts with the street it comes from.} castle{The king and rook move together. Does the rook jump two squares or three?} which{Good so far! Two pieces can go there. Add the street or floor of the one that moves.} takes{Good so far! Whack! Something is taken.} square{Good so far! Where does it land? First the street, then the floor.} promotion{Good so far! What does the pawn become? Write = and the letter.} check{Good so far! Wow! The king is in check.} mate{Good so far! Wow! The king cannot escape.} other{This is already complete. Nothing has to be added.}}'**
  String writingHint(String hint);

  /// No description provided for @woodpecker.
  ///
  /// In en, this message translates to:
  /// **'Woodpecker training'**
  String get woodpecker;

  /// No description provided for @woodpeckerIntro.
  ///
  /// In en, this message translates to:
  /// **'A woodpecker taps the same spot until it is through. You solve the same puzzles round after round, each in about half the days, until you see the patterns at a glance.'**
  String get woodpeckerIntro;

  /// No description provided for @woodpeckerTips.
  ///
  /// In en, this message translates to:
  /// **'Work out the whole line before you move: your first try counts. Accuracy comes first, speed follows by itself.'**
  String get woodpeckerTips;

  /// No description provided for @woodpeckerCredit.
  ///
  /// In en, this message translates to:
  /// **'Based on the training method of Hans Tikkanen and Axel Smith. The puzzles come from Lichess.'**
  String get woodpeckerCredit;

  /// No description provided for @woodpeckerSize.
  ///
  /// In en, this message translates to:
  /// **'How many puzzles?'**
  String get woodpeckerSize;

  /// No description provided for @woodpeckerDifficulty.
  ///
  /// In en, this message translates to:
  /// **'How hard?'**
  String get woodpeckerDifficulty;

  /// No description provided for @woodpeckerLevel.
  ///
  /// In en, this message translates to:
  /// **'{level, select, easy{Easy} medium{Medium} hard{Hard} expert{Very hard} other{Master}}'**
  String woodpeckerLevel(String level);

  /// No description provided for @woodpeckerSchedule.
  ///
  /// In en, this message translates to:
  /// **'{rounds} rounds, in days: {days}'**
  String woodpeckerSchedule(int rounds, String days);

  /// No description provided for @woodpeckerStart.
  ///
  /// In en, this message translates to:
  /// **'Start round 1'**
  String get woodpeckerStart;

  /// No description provided for @woodpeckerContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue round {round}'**
  String woodpeckerContinue(int round);

  /// No description provided for @woodpeckerNextRound.
  ///
  /// In en, this message translates to:
  /// **'Start round {round}'**
  String woodpeckerNextRound(int round);

  /// No description provided for @woodpeckerNextHelp.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Same puzzles, now in 1 day.} other{Same puzzles, now in {days} days.}} Feel free to rest for a day first.'**
  String woodpeckerNextHelp(int days);

  /// No description provided for @woodpeckerRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round} of {total}'**
  String woodpeckerRound(int round, int total);

  /// No description provided for @woodpeckerDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} puzzles done'**
  String woodpeckerDone(int done, int total);

  /// No description provided for @woodpeckerDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Last day} other{{days} days left}}: about {count} a day'**
  String woodpeckerDaysLeft(int days, int count);

  /// No description provided for @woodpeckerLate.
  ///
  /// In en, this message translates to:
  /// **'The days for this round are over. No problem: finish it at your own pace.'**
  String get woodpeckerLate;

  /// No description provided for @woodpeckerScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {done} correct'**
  String woodpeckerScore(int correct, int done);

  /// No description provided for @woodpeckerPace.
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds per puzzle'**
  String woodpeckerPace(int seconds);

  /// No description provided for @woodpeckerRoundDone.
  ///
  /// In en, this message translates to:
  /// **'Round {round} finished!'**
  String woodpeckerRoundDone(int round);

  /// No description provided for @woodpeckerComplete.
  ///
  /// In en, this message translates to:
  /// **'You finished every round. These patterns are yours now!'**
  String get woodpeckerComplete;

  /// No description provided for @woodpeckerNewSet.
  ///
  /// In en, this message translates to:
  /// **'Choose a new set'**
  String get woodpeckerNewSet;

  /// No description provided for @woodpeckerStop.
  ///
  /// In en, this message translates to:
  /// **'Stop with this set'**
  String get woodpeckerStop;

  /// No description provided for @woodpeckerStopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop with this set? You will no longer see its rounds, and you start a new set at round 1.'**
  String get woodpeckerStopConfirm;

  /// No description provided for @woodpeckerStopYes.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get woodpeckerStopYes;

  /// No description provided for @woodpeckerMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed. Follow the arrow to play the solution.'**
  String get woodpeckerMissed;

  /// No description provided for @woodpeckerMissedDone.
  ///
  /// In en, this message translates to:
  /// **'This one counts as missed. You will meet it again next round.'**
  String get woodpeckerMissedDone;

  /// No description provided for @woodpeckerTime.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String woodpeckerTime(int seconds);

  /// No description provided for @woodpeckerTimeBefore.
  ///
  /// In en, this message translates to:
  /// **'{now}. Last round: {before}.'**
  String woodpeckerTimeBefore(String now, String before);

  /// No description provided for @woodpeckerRatings.
  ///
  /// In en, this message translates to:
  /// **'Puzzle rating {from} to {to}'**
  String woodpeckerRatings(int from, int to);

  /// No description provided for @trainMotto.
  ///
  /// In en, this message translates to:
  /// **'{category, select, notation{Seven short games} lessons{One idea at a time} topics{20 patterns to know} woodpecker{Faster every round} ahead{See it before you play it} other{Find the key moves}}'**
  String trainMotto(String category);

  /// No description provided for @lessonsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String lessonsDone(int done, int total);

  /// No description provided for @topicGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, safety{Keep your pieces safe} mate{Checkmate} tactics{Win material} other{Endgames}}'**
  String topicGroup(String group);

  /// No description provided for @board3d.
  ///
  /// In en, this message translates to:
  /// **'3D board'**
  String get board3d;

  /// No description provided for @board2d.
  ///
  /// In en, this message translates to:
  /// **'Normal board'**
  String get board2d;

  /// No description provided for @board3dHelp.
  ///
  /// In en, this message translates to:
  /// **'Drag to look around, and pinch to zoom.'**
  String get board3dHelp;

  /// No description provided for @board3dFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot show the 3D board, so the normal board is back.'**
  String get board3dFailed;

  /// No description provided for @boardMotionTitle.
  ///
  /// In en, this message translates to:
  /// **'Movement on the 3D board'**
  String get boardMotionTitle;

  /// No description provided for @boardMotion.
  ///
  /// In en, this message translates to:
  /// **'{speed, select, off{Off} fast{Fast} cinematic{Like a film} other{Normal}}'**
  String boardMotion(String speed);

  /// No description provided for @changeView.
  ///
  /// In en, this message translates to:
  /// **'Change the view'**
  String get changeView;

  /// No description provided for @promoteTo.
  ///
  /// In en, this message translates to:
  /// **'Promote the pawn to'**
  String get promoteTo;

  /// No description provided for @lookTitle.
  ///
  /// In en, this message translates to:
  /// **'Board and pieces'**
  String get lookTitle;

  /// No description provided for @lookHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the surroundings and the armies of the 3D board.'**
  String get lookHelp;

  /// No description provided for @lookPlace.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get lookPlace;

  /// No description provided for @lookWhite.
  ///
  /// In en, this message translates to:
  /// **'White pieces'**
  String get lookWhite;

  /// No description provided for @lookBlack.
  ///
  /// In en, this message translates to:
  /// **'Black pieces'**
  String get lookBlack;

  /// No description provided for @lookReset.
  ///
  /// In en, this message translates to:
  /// **'Back to the standard board and pieces'**
  String get lookReset;

  /// No description provided for @lookCloser.
  ///
  /// In en, this message translates to:
  /// **'Look closer: {name}'**
  String lookCloser(String name);

  /// No description provided for @lookTurn.
  ///
  /// In en, this message translates to:
  /// **'Drag to turn the pieces.'**
  String get lookTurn;

  /// No description provided for @lookMove.
  ///
  /// In en, this message translates to:
  /// **'Show a move'**
  String get lookMove;

  /// No description provided for @lookChoose.
  ///
  /// In en, this message translates to:
  /// **'Use these pieces'**
  String get lookChoose;

  /// No description provided for @lookChosen.
  ///
  /// In en, this message translates to:
  /// **'You use these pieces'**
  String get lookChosen;

  /// No description provided for @training3d.
  ///
  /// In en, this message translates to:
  /// **'3D board for training and replays too'**
  String get training3d;

  /// No description provided for @soundTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound and music'**
  String get soundTitle;

  /// No description provided for @soundHelp.
  ///
  /// In en, this message translates to:
  /// **'Moves, surroundings and music.'**
  String get soundHelp;

  /// No description provided for @soundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundOn;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get soundEffects;

  /// No description provided for @soundPlaces.
  ///
  /// In en, this message translates to:
  /// **'Surroundings'**
  String get soundPlaces;

  /// No description provided for @soundPlacesHelp.
  ///
  /// In en, this message translates to:
  /// **'Waves, wind or birds, to match your 3D board.'**
  String get soundPlacesHelp;

  /// No description provided for @soundMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get soundMusic;

  /// No description provided for @musicShuffle.
  ///
  /// In en, this message translates to:
  /// **'Shuffle'**
  String get musicShuffle;

  /// No description provided for @musicRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat this track'**
  String get musicRepeat;

  /// No description provided for @musicNext.
  ///
  /// In en, this message translates to:
  /// **'Next track'**
  String get musicNext;

  /// No description provided for @musicChoice.
  ///
  /// In en, this message translates to:
  /// **'{choice, select, everything{All music} quiet{Quiet focus} zen{Zen garden} nordic{Nordic realm} olympus{Olympus} desert{Desert journey} jungle{Jungle temple} future{Future circuit} animals{Animal kingdom} other{No music}}'**
  String musicChoice(String choice);

  /// No description provided for @musicMood.
  ///
  /// In en, this message translates to:
  /// **'{choice, select, everything{Every track, one after another.} quiet{Calm piano to think by.} zen{Plucked strings and a flute.} nordic{Slow strings and deep drums.} olympus{Proud, with brass and strings.} desert{Mysterious strings and hand drums.} jungle{Marimba on a journey.} future{Soft synthesizers with a pulse.} animals{Cheerful wind instruments.} other{}}'**
  String musicMood(String choice);

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Training plan'**
  String get planTitle;

  /// No description provided for @planOffer.
  ///
  /// In en, this message translates to:
  /// **'Get a schedule that fits your level, your goal and your week.'**
  String get planOffer;

  /// No description provided for @planMake.
  ///
  /// In en, this message translates to:
  /// **'Make my plan'**
  String get planMake;

  /// No description provided for @planOpen.
  ///
  /// In en, this message translates to:
  /// **'Show the plan'**
  String get planOpen;

  /// No description provided for @planNew.
  ///
  /// In en, this message translates to:
  /// **'Make a new plan'**
  String get planNew;

  /// No description provided for @planIntro.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions. You see your first week before you decide.'**
  String get planIntro;

  /// No description provided for @planLevelQuestion.
  ///
  /// In en, this message translates to:
  /// **'How well do you play?'**
  String get planLevelQuestion;

  /// No description provided for @planLevelKnown.
  ///
  /// In en, this message translates to:
  /// **'Your level'**
  String get planLevelKnown;

  /// No description provided for @planLevelFrom.
  ///
  /// In en, this message translates to:
  /// **'After {count} exercises, your puzzle rating is {rating}. The plan starts from there and practises your weakest patterns most.'**
  String planLevelFrom(int count, int rating);

  /// No description provided for @planLevel.
  ///
  /// In en, this message translates to:
  /// **'{level, select, beginner{I am learning the rules} casual{I play now and then} club{I play often} other{I play in a club or tournaments}}'**
  String planLevel(String level);

  /// No description provided for @planGoalQuestion.
  ///
  /// In en, this message translates to:
  /// **'What do you want to improve?'**
  String get planGoalQuestion;

  /// No description provided for @planGoal.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, allRound{A bit of everything} blunders{Fewer blunders} tactics{Sharper tactics} calculation{Thinking ahead} other{Better endgames}}'**
  String planGoal(String goal);

  /// No description provided for @planDaysQuestion.
  ///
  /// In en, this message translates to:
  /// **'On which days?'**
  String get planDaysQuestion;

  /// No description provided for @planTimeQuestion.
  ///
  /// In en, this message translates to:
  /// **'How much time each day?'**
  String get planTimeQuestion;

  /// No description provided for @planMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} minutes}}'**
  String planMinutes(int count);

  /// No description provided for @planFirstWeek.
  ///
  /// In en, this message translates to:
  /// **'Your first week'**
  String get planFirstWeek;

  /// No description provided for @planNoDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get planNoDays;

  /// No description provided for @planAdapts.
  ///
  /// In en, this message translates to:
  /// **'The plan takes four weeks. Every session is chosen on the day itself, from what you find hard at that moment.'**
  String get planAdapts;

  /// No description provided for @planStart.
  ///
  /// In en, this message translates to:
  /// **'Start this plan'**
  String get planStart;

  /// No description provided for @planKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my current plan'**
  String get planKeep;

  /// No description provided for @planChange.
  ///
  /// In en, this message translates to:
  /// **'Change the plan'**
  String get planChange;

  /// No description provided for @planStop.
  ///
  /// In en, this message translates to:
  /// **'Stop the plan'**
  String get planStop;

  /// No description provided for @planStopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop this plan? Your results are kept.'**
  String get planStopConfirm;

  /// No description provided for @planWeek.
  ///
  /// In en, this message translates to:
  /// **'Training plan: week {week} of {total}'**
  String planWeek(int week, int total);

  /// No description provided for @planToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {done} of {total} done'**
  String planToday(int done, int total);

  /// No description provided for @planDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Well done! Today\'s training is finished.'**
  String get planDoneToday;

  /// No description provided for @planRest.
  ///
  /// In en, this message translates to:
  /// **'Today is a rest day.'**
  String get planRest;

  /// No description provided for @planNext.
  ///
  /// In en, this message translates to:
  /// **'Next training: {day}'**
  String planNext(String day);

  /// No description provided for @planAnyway.
  ///
  /// In en, this message translates to:
  /// **'Train today anyway'**
  String get planAnyway;

  /// No description provided for @planOver.
  ///
  /// In en, this message translates to:
  /// **'Your four weeks are over'**
  String get planOver;

  /// No description provided for @planResult.
  ///
  /// In en, this message translates to:
  /// **'You finished {done} of {planned} sessions. Your puzzle rating went from {before} to {after}.'**
  String planResult(int done, int planned, int before, int after);

  /// No description provided for @planThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get planThisWeek;

  /// No description provided for @planDay.
  ///
  /// In en, this message translates to:
  /// **'{status, select, done{finished} missed{missed} today{today} coming{planned} other{rest}}'**
  String planDay(String status);

  /// No description provided for @planMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed a day? Nothing is lost: you simply continue where you were.'**
  String get planMissed;

  /// No description provided for @planSessions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sessions finished yet} =1{1 session finished} other{{count} sessions finished}}'**
  String planSessions(int count);

  /// No description provided for @planRating.
  ///
  /// In en, this message translates to:
  /// **'Puzzle rating: {before} at the start, {now} now'**
  String planRating(int before, int now);

  /// No description provided for @planStepDone.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get planStepDone;

  /// No description provided for @planStep.
  ///
  /// In en, this message translates to:
  /// **'{activity, select, daily{Daily practice} notation{Read and write moves} lesson{Next lesson} topic{Puzzles: {topic}} calculate{Calculation trainer} woodpecker{Woodpecker training} champions{Key moments from title games} play{Game against level {number}} other{Review one of your games}}'**
  String planStep(String activity, String topic, int number);

  /// No description provided for @planWhy.
  ///
  /// In en, this message translates to:
  /// **'{activity, select, daily{Old exercises return just before you forget them.} notation{So that you can follow books and games.} lesson{One idea to remember.} topic{A pattern you will meet in your own games.} calculate{See the position without moving the pieces.} woodpecker{Solve the same puzzles again, faster each time.} champions{Find the move that decided a title.} play{Use what you learned.} other{Learn most from your own mistakes.}}'**
  String planWhy(String activity);

  /// No description provided for @tourTitle.
  ///
  /// In en, this message translates to:
  /// **'Tour of the app'**
  String get tourTitle;

  /// No description provided for @tourOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get tourOfferTitle;

  /// No description provided for @tourOffer.
  ///
  /// In en, this message translates to:
  /// **'See in two minutes what Blunder Guard can do for you.'**
  String get tourOffer;

  /// No description provided for @tourStart.
  ///
  /// In en, this message translates to:
  /// **'Take the tour'**
  String get tourStart;

  /// No description provided for @tourNoThanks.
  ///
  /// In en, this message translates to:
  /// **'No, thanks'**
  String get tourNoThanks;

  /// No description provided for @tourPage.
  ///
  /// In en, this message translates to:
  /// **'{page} of {total}'**
  String tourPage(int page, int total);

  /// No description provided for @tourLook.
  ///
  /// In en, this message translates to:
  /// **'Take a look: {name}'**
  String tourLook(String name);

  /// No description provided for @tourWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome! Blunder Guard teaches you to see danger and chances before you move.'**
  String get tourWelcome;

  /// No description provided for @tourOffline.
  ///
  /// In en, this message translates to:
  /// **'Everything works without internet, and nothing leaves your phone.'**
  String get tourOffline;

  /// No description provided for @tourMemory.
  ///
  /// In en, this message translates to:
  /// **'Exercises come back after 1, 3, 7, 14 and 30 days, so that you remember them.'**
  String get tourMemory;

  /// No description provided for @tourTryTitle.
  ///
  /// In en, this message translates to:
  /// **'Try it: mate in one'**
  String get tourTryTitle;

  /// No description provided for @tourTry.
  ///
  /// In en, this message translates to:
  /// **'Tap the white rook, then the square where it gives checkmate. You can also drag it.'**
  String get tourTry;

  /// No description provided for @tourTryWrong.
  ///
  /// In en, this message translates to:
  /// **'That is not checkmate. Look at the last row, behind Black\'s own pawns.'**
  String get tourTryWrong;

  /// No description provided for @tourTrySolved.
  ///
  /// In en, this message translates to:
  /// **'Checkmate! The king is locked in by its own pawns. All exercises work this way.'**
  String get tourTrySolved;

  /// No description provided for @tourTrain.
  ///
  /// In en, this message translates to:
  /// **'On Train you choose how to practise. Start training on the home screen picks for you.'**
  String get tourTrain;

  /// No description provided for @tourNotation.
  ///
  /// In en, this message translates to:
  /// **'Notation: read and write moves such as Nf3.'**
  String get tourNotation;

  /// No description provided for @tourLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons: one idea at a time, with a rule to remember.'**
  String get tourLessons;

  /// No description provided for @tourTopics.
  ///
  /// In en, this message translates to:
  /// **'Puzzles by theme: forks, pins, mates and more.'**
  String get tourTopics;

  /// No description provided for @tourWoodpecker.
  ///
  /// In en, this message translates to:
  /// **'Woodpecker: repeat a set until you see the answers at once.'**
  String get tourWoodpecker;

  /// No description provided for @tourAhead.
  ///
  /// In en, this message translates to:
  /// **'Calculation trainer: 10,000 short lessons, from seeing the board to whole lines in your head.'**
  String get tourAhead;

  /// No description provided for @tourChampions.
  ///
  /// In en, this message translates to:
  /// **'Title games: find the moves that made champions.'**
  String get tourChampions;

  /// No description provided for @tourPlay.
  ///
  /// In en, this message translates to:
  /// **'Play against the computer at eight levels, and take moves back as often as you like.'**
  String get tourPlay;

  /// No description provided for @tour3d.
  ///
  /// In en, this message translates to:
  /// **'3D board: switch it on during a game or in Settings, and choose from many worlds and armies.'**
  String get tour3d;

  /// No description provided for @tour3dHow.
  ///
  /// In en, this message translates to:
  /// **'Drag over the 3D board to look around it, and pinch to zoom in and out.'**
  String get tour3dHow;

  /// No description provided for @tourReview.
  ///
  /// In en, this message translates to:
  /// **'After a game, the engine shows where the chances changed and why.'**
  String get tourReview;

  /// No description provided for @tourImport.
  ///
  /// In en, this message translates to:
  /// **'Import: bring in your games from other chess apps.'**
  String get tourImport;

  /// No description provided for @tourMistakes.
  ///
  /// In en, this message translates to:
  /// **'Your mistakes: each one becomes an exercise.'**
  String get tourMistakes;

  /// No description provided for @tourProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress shows your strong and weak patterns, your streak and your medals.'**
  String get tourProgress;

  /// No description provided for @tourSound.
  ///
  /// In en, this message translates to:
  /// **'Sound: music and the sounds of nature are off until you choose them.'**
  String get tourSound;

  /// No description provided for @tourBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup: save your progress to a file in Settings.'**
  String get tourBackup;

  /// No description provided for @tourPlan.
  ///
  /// In en, this message translates to:
  /// **'Not sure where to begin? Answer four questions and get a weekly plan for your level.'**
  String get tourPlan;

  /// No description provided for @tourAgain.
  ///
  /// In en, this message translates to:
  /// **'You find this tour again in the menu at the top right.'**
  String get tourAgain;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @wholeBoard.
  ///
  /// In en, this message translates to:
  /// **'Show the whole board'**
  String get wholeBoard;

  /// No description provided for @dayTimeTitle.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get dayTimeTitle;

  /// No description provided for @dayTime.
  ///
  /// In en, this message translates to:
  /// **'{time, select, morning{Morning} afternoon{Afternoon} sunset{Sunset} night{Night} other{Same as my clock}}'**
  String dayTime(String time);

  /// No description provided for @livingWorld.
  ///
  /// In en, this message translates to:
  /// **'Living worlds'**
  String get livingWorld;

  /// No description provided for @livingWorldHelp.
  ///
  /// In en, this message translates to:
  /// **'Water, leaves and animals move around the 3D board. Switch this off to save battery.'**
  String get livingWorldHelp;

  /// No description provided for @improvementTitle.
  ///
  /// In en, this message translates to:
  /// **'Am I getting better?'**
  String get improvementTitle;

  /// No description provided for @improvementMore.
  ///
  /// In en, this message translates to:
  /// **'See my progress'**
  String get improvementMore;

  /// No description provided for @improvementHelp.
  ///
  /// In en, this message translates to:
  /// **'Your first results compared with your latest. Small changes can be luck, so they count as the same.'**
  String get improvementHelp;

  /// No description provided for @improvementVerdict.
  ///
  /// In en, this message translates to:
  /// **'{verdict, select, better{Yes, you are getting better!} same{You are holding your level so far.} mixed{Better in some areas, weaker in others.} worse{Your latest results are weaker than your first. Slow down and check every move.} other{It is too early to tell. Keep training to find out.}}'**
  String improvementVerdict(String verdict);

  /// No description provided for @trendName.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, games{Mistakes in games} puzzles{Puzzle level} other{Memory}}'**
  String trendName(String measure);

  /// No description provided for @trendDirection.
  ///
  /// In en, this message translates to:
  /// **'{direction, select, better{better} worse{weaker} other{about the same}}'**
  String trendDirection(String direction);

  /// No description provided for @trendChange.
  ///
  /// In en, this message translates to:
  /// **'From {first} to {last}'**
  String trendChange(String first, String last);

  /// No description provided for @trendMissing.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, games{{count, plural, =1{1 more analysed game needed} other{{count} more analysed games needed}}} puzzles{{count, plural, =1{1 more new puzzle needed} other{{count} more new puzzles needed}}} other{{count, plural, =1{1 more review needed} other{{count} more reviews needed}}}}'**
  String trendMissing(String measure, int count);

  /// No description provided for @trendHelp.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, games{Serious mistakes per 40 of your moves. Lower is better. Stronger opponents make this harder.} puzzles{How hard the new puzzles are that you can solve. Higher is better.} other{How often you solve an earlier exercise without help when it comes back. Higher is better.}}'**
  String trendHelp(String measure);

  /// No description provided for @oneDecimal.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String oneDecimal(double value);

  /// No description provided for @movesTitle.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get movesTitle;

  /// No description provided for @copyMoves.
  ///
  /// In en, this message translates to:
  /// **'Copy the moves'**
  String get copyMoves;

  /// No description provided for @copyGame.
  ///
  /// In en, this message translates to:
  /// **'Copy the game (PGN)'**
  String get copyGame;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied. You can paste it anywhere.'**
  String get copied;

  /// No description provided for @explainMove.
  ///
  /// In en, this message translates to:
  /// **'Explain this move'**
  String get explainMove;

  /// No description provided for @backToGame.
  ///
  /// In en, this message translates to:
  /// **'Back to the game'**
  String get backToGame;

  /// No description provided for @whyBetter.
  ///
  /// In en, this message translates to:
  /// **'Why {move} is better'**
  String whyBetter(String move);

  /// No description provided for @whyBest.
  ///
  /// In en, this message translates to:
  /// **'{move} was the best move'**
  String whyBest(String move);

  /// No description provided for @whyNearlyBest.
  ///
  /// In en, this message translates to:
  /// **'{move} hardly changes the winning chances. The best move was {best}.'**
  String whyNearlyBest(String move, String best);

  /// No description provided for @whyWorse.
  ///
  /// In en, this message translates to:
  /// **'What goes wrong after {move}'**
  String whyWorse(String move);

  /// No description provided for @whyQuiet.
  ///
  /// In en, this message translates to:
  /// **'Nothing is lost at once. The pieces just stand less well, and that shows later. Play both lines to see the difference.'**
  String get whyQuiet;

  /// No description provided for @lineGoes.
  ///
  /// In en, this message translates to:
  /// **'It can go on like this: {line}'**
  String lineGoes(String line);

  /// No description provided for @playLine.
  ///
  /// In en, this message translates to:
  /// **'Play it from {move}'**
  String playLine(String move);

  /// No description provided for @chancesCompared.
  ///
  /// In en, this message translates to:
  /// **'Winning chances: {best}% after {better}, {left}% after {played}.'**
  String chancesCompared(int best, String better, int left, String played);

  /// No description provided for @outcomeMate.
  ///
  /// In en, this message translates to:
  /// **'The line ends in checkmate.'**
  String get outcomeMate;

  /// No description provided for @outcomeWins.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This wins one pawn.} other{This wins material worth {count} pawns.}}'**
  String outcomeWins(int count);

  /// No description provided for @outcomeLoses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This loses one pawn.} other{This loses material worth {count} pawns.}}'**
  String outcomeLoses(int count);

  /// No description provided for @outcomeCosts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It costs one pawn, but there is nothing better.} other{It costs material worth {count} pawns, but there is nothing better.}}'**
  String outcomeCosts(int count);

  /// No description provided for @outcomeMissed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The chance to win one pawn is gone.} other{The chance to win material worth {count} pawns is gone.}}'**
  String outcomeMissed(int count);

  /// No description provided for @outcomeEven.
  ///
  /// In en, this message translates to:
  /// **'Neither side loses material in this line.'**
  String get outcomeEven;

  /// No description provided for @factTakes.
  ///
  /// In en, this message translates to:
  /// **'It takes {piece} on {square}.'**
  String factTakes(String piece, String square);

  /// No description provided for @factCheck.
  ///
  /// In en, this message translates to:
  /// **'It gives check, so the opponent has to react at once.'**
  String get factCheck;

  /// No description provided for @factCastles.
  ///
  /// In en, this message translates to:
  /// **'It brings the king to safety and the rook into the game.'**
  String get factCastles;

  /// No description provided for @factSaves.
  ///
  /// In en, this message translates to:
  /// **'On {square}, {piece} was in danger. This move gets it away from there.'**
  String factSaves(String piece, String square);

  /// No description provided for @factProtects.
  ///
  /// In en, this message translates to:
  /// **'On {square}, {piece} was in danger. This move solves that.'**
  String factProtects(String piece, String square);

  /// No description provided for @factThreatens.
  ///
  /// In en, this message translates to:
  /// **'It threatens to win {piece} on {square}.'**
  String factThreatens(String piece, String square);

  /// No description provided for @factDevelops.
  ///
  /// In en, this message translates to:
  /// **'It brings {piece} into the game. In the opening, all your pieces should join in quickly.'**
  String factDevelops(String piece);

  /// No description provided for @factCentre.
  ///
  /// In en, this message translates to:
  /// **'It takes space in the centre. From there, pieces reach every side of the board.'**
  String get factCentre;

  /// No description provided for @factOpenFile.
  ///
  /// In en, this message translates to:
  /// **'It puts the rook on a file without its own pawns, so nothing of yours blocks it.'**
  String get factOpenFile;

  /// No description provided for @factPassedPawn.
  ///
  /// In en, this message translates to:
  /// **'No enemy pawn can stop this pawn any more, and it comes closer to becoming a queen.'**
  String get factPassedPawn;

  /// No description provided for @factActiveKing.
  ///
  /// In en, this message translates to:
  /// **'With few pieces left, the king is a strong piece. It walks towards the centre.'**
  String get factActiveKing;

  /// No description provided for @factRoom.
  ///
  /// In en, this message translates to:
  /// **'It gives {piece} more room: from {before} to {after} squares.'**
  String factRoom(String piece, int before, int after);

  /// No description provided for @factLoses.
  ///
  /// In en, this message translates to:
  /// **'On {square}, {piece} is in danger, and the opponent takes it.'**
  String factLoses(String piece, String square);

  /// No description provided for @factNoCastling.
  ///
  /// In en, this message translates to:
  /// **'You can no longer castle, so it is harder to keep the king safe.'**
  String get factNoCastling;

  /// No description provided for @lookNow.
  ///
  /// In en, this message translates to:
  /// **'{place}. White: {white}. Black: {black}.'**
  String lookNow(String place, String white, String black);

  /// No description provided for @lookFlat.
  ///
  /// In en, this message translates to:
  /// **'Boards and pieces like these need the 3D board.'**
  String get lookFlat;

  /// No description provided for @trainer.
  ///
  /// In en, this message translates to:
  /// **'Calculation trainer'**
  String get trainer;

  /// No description provided for @trainerIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn to see moves in your head. The board stands still while you think, and the help slowly fades.'**
  String get trainerIntro;

  /// No description provided for @trainerStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, crawl{Crawl} walk{Walk} run{Run} longWalk{Long walk} longRun{Long run} runFaster{Run faster} other{Endgames}}'**
  String trainerStage(String stage);

  /// No description provided for @trainerSkill.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, crawl{See the board without looking} walk{See one move: checks, loose pieces, mate in 1} run{I go, they reply, I go} longWalk{One line of 3 or 4 of your own moves} longRun{Compare a good, an okay and a bad move} runFaster{New positions against the clock} other{Play it out against the computer}}'**
  String trainerSkill(String stage);

  /// No description provided for @trainerEndgame.
  ///
  /// In en, this message translates to:
  /// **'{type, select, twoRooks{Mate with two rooks} kingQueen{Mate with the queen} kingRook{Mate with one rook} ruleOfSquare{The rule of the square} kingPawnWin{King and pawn: win} kingPawnHold{King and pawn: hold the draw} lucena{Rook ending: Lucena} other{Rook ending: Philidor}}'**
  String trainerEndgame(String type);

  /// No description provided for @trainerNow.
  ///
  /// In en, this message translates to:
  /// **'You are here: {stage}'**
  String trainerNow(String stage);

  /// No description provided for @trainerLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level} of 10'**
  String trainerLevel(int level);

  /// No description provided for @trainerNextStage.
  ///
  /// In en, this message translates to:
  /// **'{good, plural, =0{The next stage opens after two training days with at least 8 of 10 right.} other{One good day done. One more with at least 8 of 10 right opens the next stage.}}'**
  String trainerNextStage(int good);

  /// No description provided for @trainerLast.
  ///
  /// In en, this message translates to:
  /// **'All stages are open. New lessons keep coming.'**
  String get trainerLast;

  /// No description provided for @trainerDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missed lesson comes back today} other{{count} missed lessons come back today}}'**
  String trainerDue(int count);

  /// No description provided for @trainerStart.
  ///
  /// In en, this message translates to:
  /// **'Start 10 lessons'**
  String get trainerStart;

  /// No description provided for @trainerStages.
  ///
  /// In en, this message translates to:
  /// **'The stages'**
  String get trainerStages;

  /// No description provided for @trainerLocked.
  ///
  /// In en, this message translates to:
  /// **'Not open yet. Tap to start here.'**
  String get trainerLocked;

  /// No description provided for @trainerSkip.
  ///
  /// In en, this message translates to:
  /// **'Start at \"{stage}\"?'**
  String trainerSkip(String stage);

  /// No description provided for @trainerSkipHelp.
  ///
  /// In en, this message translates to:
  /// **'This stage opens by itself after good training days. If the stages before it are easy for you, you can start here now. They stay open, for the warm-up.'**
  String get trainerSkipHelp;

  /// No description provided for @trainerSkipYes.
  ///
  /// In en, this message translates to:
  /// **'Start here'**
  String get trainerSkipYes;

  /// No description provided for @trainerWins.
  ///
  /// In en, this message translates to:
  /// **'{wins} of 3 wins in a row'**
  String trainerWins(int wins);

  /// No description provided for @trainerLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get trainerLearned;

  /// No description provided for @trainerOpensWith.
  ///
  /// In en, this message translates to:
  /// **'Opens with \"{stage}\"'**
  String trainerOpensWith(String stage);

  /// No description provided for @trainerRealGames.
  ///
  /// In en, this message translates to:
  /// **'From real games'**
  String get trainerRealGames;

  /// No description provided for @trainerRealGamesHelp.
  ///
  /// In en, this message translates to:
  /// **'Puzzles from games between people, solved in the same way. They come back in your daily practice.'**
  String get trainerRealGamesHelp;

  /// No description provided for @trainerCharacters.
  ///
  /// In en, this message translates to:
  /// **'The characters'**
  String get trainerCharacters;

  /// No description provided for @trainerCharactersHelp.
  ///
  /// In en, this message translates to:
  /// **'Every piece is always the same character with its own colour. That makes lines easier to picture and to remember.'**
  String get trainerCharactersHelp;

  /// No description provided for @trainerCharacter.
  ///
  /// In en, this message translates to:
  /// **'{role, select, pawn{Candle: a yellow trail} knight{Green frog: slime where it lands} bishop{Blue skater: a blue trail} rook{Red train: a red trail} queen{Purple dragon: a purple trail} other{Nervous egg: shakes in check, cracks at mate}}'**
  String trainerCharacter(String role);

  /// No description provided for @trainerReported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reported lesson} other{{count} reported lessons}}'**
  String trainerReported(int count);

  /// No description provided for @trainerReportedHelp.
  ///
  /// In en, this message translates to:
  /// **'You do not get these lessons any more.'**
  String get trainerReportedHelp;

  /// No description provided for @trainerReportedClear.
  ///
  /// In en, this message translates to:
  /// **'Use them again'**
  String get trainerReportedClear;

  /// No description provided for @trainerReport.
  ///
  /// In en, this message translates to:
  /// **'Report this lesson'**
  String get trainerReport;

  /// No description provided for @trainerReportDone.
  ///
  /// In en, this message translates to:
  /// **'Reported. You will not get this lesson again.'**
  String get trainerReportDone;

  /// No description provided for @trainerChoice.
  ///
  /// In en, this message translates to:
  /// **'{choice, select, light{Light} dark{Dark} yes{Yes} other{No}}'**
  String trainerChoice(String choice);

  /// No description provided for @trainerNoBoard.
  ///
  /// In en, this message translates to:
  /// **'No board this time. Picture it.'**
  String get trainerNoBoard;

  /// No description provided for @trainerTapSquares.
  ///
  /// In en, this message translates to:
  /// **'Tap the squares. Tap again to take one back.'**
  String get trainerTapSquares;

  /// No description provided for @trainerTapRoute.
  ///
  /// In en, this message translates to:
  /// **'Tap each square where the frog lands.'**
  String get trainerTapRoute;

  /// No description provided for @trainerTapMoves.
  ///
  /// In en, this message translates to:
  /// **'Tap where the piece stands, then where it goes. Tap a move below to take it back.'**
  String get trainerTapMoves;

  /// No description provided for @trainerCheck.
  ///
  /// In en, this message translates to:
  /// **'Check my answer'**
  String get trainerCheck;

  /// No description provided for @trainerUndo.
  ///
  /// In en, this message translates to:
  /// **'Take back'**
  String get trainerUndo;

  /// No description provided for @trainerPredict.
  ///
  /// In en, this message translates to:
  /// **'Right! And what will they reply?'**
  String get trainerPredict;

  /// No description provided for @trainerForeseen.
  ///
  /// In en, this message translates to:
  /// **'Just as you saw: {move}. Now your next move.'**
  String trainerForeseen(String move);

  /// No description provided for @trainerOther.
  ///
  /// In en, this message translates to:
  /// **'Possible, but this time they play {move}. Now your next move.'**
  String trainerOther(String move);

  /// No description provided for @trainerShowReply.
  ///
  /// In en, this message translates to:
  /// **'Tell me the reply'**
  String get trainerShowReply;

  /// No description provided for @trainerReplyIs.
  ///
  /// In en, this message translates to:
  /// **'They play {move}. Now your next move.'**
  String trainerReplyIs(String move);

  /// No description provided for @trainerEntered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No moves entered yet} =1{1 move entered} other{{count} moves entered}}'**
  String trainerEntered(int count);

  /// No description provided for @trainerTime.
  ///
  /// In en, this message translates to:
  /// **'Time left: {time}'**
  String trainerTime(String time);

  /// No description provided for @trainerRight.
  ///
  /// In en, this message translates to:
  /// **'Right!'**
  String get trainerRight;

  /// No description provided for @trainerHalf.
  ///
  /// In en, this message translates to:
  /// **'Right, with a hint. That counts for half.'**
  String get trainerHalf;

  /// No description provided for @trainerWrong.
  ///
  /// In en, this message translates to:
  /// **'Not right. This lesson comes back tomorrow.'**
  String get trainerWrong;

  /// No description provided for @trainerTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up. This lesson comes back tomorrow.'**
  String get trainerTimeUp;

  /// No description provided for @trainerYourMove.
  ///
  /// In en, this message translates to:
  /// **'Move {number}: you played {move}.'**
  String trainerYourMove(int number, String move);

  /// No description provided for @trainerGrade.
  ///
  /// In en, this message translates to:
  /// **'{grade, select, green{Best} yellow{Okay} other{Loses}}'**
  String trainerGrade(String grade);

  /// No description provided for @trainerYourChoice.
  ///
  /// In en, this message translates to:
  /// **'your choice'**
  String get trainerYourChoice;

  /// No description provided for @trainerReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get trainerReplay;

  /// No description provided for @trainerStory.
  ///
  /// In en, this message translates to:
  /// **'Remember it like this'**
  String get trainerStory;

  /// No description provided for @trainerGiveUp.
  ///
  /// In en, this message translates to:
  /// **'Give up'**
  String get trainerGiveUp;

  /// No description provided for @trainerMoves.
  ///
  /// In en, this message translates to:
  /// **'You: {moves}, best: {best}'**
  String trainerMoves(int moves, int best);

  /// No description provided for @trainerOwnMoves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move} other{{count} moves}}'**
  String trainerOwnMoves(int count);

  /// No description provided for @trainerEnd.
  ///
  /// In en, this message translates to:
  /// **'{end, select, checkmate{Checkmate!} promoted{The pawn is through, and the new piece is safe.} wonRook{You won the last rook.} held{Twenty moves held. That is a draw.} draw{A draw. Well held!} wrongStart{That first move gives it away.} winGone{After {move} the win is gone.} drawGone{After {move} the draw is gone.} drawnInstead{It is a draw, so the win is gone.} mated{That is checkmate against you.} pawnThrough{The pawn got through.} other{You gave up.}}'**
  String trainerEnd(String end, String move);

  /// No description provided for @trainerOpened.
  ///
  /// In en, this message translates to:
  /// **'New stage open: {stage}!'**
  String trainerOpened(String stage);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'nl'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'nl':
      return AppLocalizationsNl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
