// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get tagline => 'Leren • Onthouden • Winnen';

  @override
  String get navHome => 'Start';

  @override
  String get navTrain => 'Trainen';

  @override
  String get navPlay => 'Spelen';

  @override
  String get navReview => 'Analyse';

  @override
  String get navProgress => 'Voortgang';

  @override
  String get homeTitle => 'Je dagelijkse training';

  @override
  String get careTitle => 'C.A.R.E.-checklist';

  @override
  String get careChecks => 'Checks: zoek naar schaakzetten.';

  @override
  String get careAttacks => 'Attacks: zoek de aangevallen stukken.';

  @override
  String get careReplies =>
      'Replies: bedenk het beste antwoord van je tegenstander.';

  @override
  String get careEvaluate => 'Evaluate: vergelijk de stelling die ontstaat.';

  @override
  String get reviewEmpty =>
      'Hier verschijnen je geïmporteerde en gespeelde partijen.';

  @override
  String get progressEmpty =>
      'Nog geen resultaten. Maak je eerste oefening om je voortgang te zien.';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get languageTitle => 'Taal';

  @override
  String get languageSystem => 'Taal van het apparaat gebruiken';

  @override
  String get licencesTitle => 'Opensourcelicenties';

  @override
  String get startTraining => 'Start training';

  @override
  String get extraPractice => 'Meer oefenen';

  @override
  String get dailyDone => 'Je training van vandaag is klaar.';

  @override
  String dailyReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count herhalingen',
      one: '1 herhaling',
      zero: 'Geen herhalingen',
    );
    return '$_temp0';
  }

  @override
  String dailyNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe puzzels',
      one: '1 nieuwe puzzel',
      zero: 'Geen nieuwe puzzels',
    );
    return '$_temp0';
  }

  @override
  String dayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen op rij',
      one: '1 dag op rij',
      zero: 'Begin vandaag een reeks',
    );
    return '$_temp0';
  }

  @override
  String get loadFailed => 'Er ging iets mis bij het laden van deze pagina.';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get damagedData =>
      'Je opgeslagen voortgang was beschadigd. Blunder Guard is daarom opnieuw begonnen. Het oude bestand is bewaard.';

  @override
  String get lessons => 'Lessen';

  @override
  String get puzzlesByTopic => 'Puzzels per onderwerp';

  @override
  String get completed => 'Voltooid';

  @override
  String get sectionThreats => 'Dreigingen zien';

  @override
  String get sectionMiddlegame => 'Middenspel';

  @override
  String get sectionEndgame => 'Eindspel';

  @override
  String get sectionReview => 'Vooruitdenken';

  @override
  String puzzleProgress(int current, int total) {
    return 'Puzzel $current van $total';
  }

  @override
  String get whiteToMove => 'Wit aan zet';

  @override
  String get blackToMove => 'Zwart aan zet';

  @override
  String get coach => 'Coach';

  @override
  String get findBestMove => 'Zoek de beste zet.';

  @override
  String findMateIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zoek mat in $count zetten.',
      one: 'Zoek mat in één zet.',
    );
    return '$_temp0';
  }

  @override
  String get goodKeepGoing => 'Goede zet. Zoek nu de volgende.';

  @override
  String get notBest => 'Dat is niet de beste zet. Kijk nog eens.';

  @override
  String get solvedUnaided => 'Goed, zonder hulp!';

  @override
  String get solvedAided => 'Opgelost. Deze zie je morgen terug.';

  @override
  String get solvedPractice => 'Opgelost.';

  @override
  String nextReview(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Volgende herhaling over $days dagen.',
      one: 'Volgende herhaling morgen.',
    );
    return '$_temp0';
  }

  @override
  String get hint => 'Hint';

  @override
  String get hintPiece => 'Hint: welk stuk?';

  @override
  String get hintMove => 'Toon de zet';

  @override
  String get next => 'Volgende';

  @override
  String get finish => 'Afronden';

  @override
  String get sessionDone => 'Training afgerond';

  @override
  String sessionResult(int unaided, int total) {
    return '$unaided van $total opgelost zonder hulp';
  }

  @override
  String get backHome => 'Terug';

  @override
  String get careShort => 'Checks • Attacks • Replies • Evaluate';

  @override
  String get noPuzzlesLeft =>
      'Je hebt alle puzzels over dit onderwerp gezien. Ze komen terug als herhaling.';

  @override
  String lessonStep(int current, int total) {
    return 'Stap $current van $total';
  }

  @override
  String get lessonWrong => 'Deze zet niet. Probeer het opnieuw.';

  @override
  String get lessonAlsoWorks =>
      'Die zet is ook goed. Zie je ook het idee van deze les?';

  @override
  String get nextMove => 'Volgende zet';

  @override
  String get rememberRule => 'Onthoud';

  @override
  String get statRating => 'Trainingsniveau';

  @override
  String get statSolved => 'Gemaakte oefeningen';

  @override
  String get statUnaided => 'Opgelost zonder hulp';

  @override
  String get statMastered => 'Patronen beheerst';

  @override
  String get statMasteredHelp =>
      'Beheerst betekent: drie keer verspreid herhaald zonder hulp.';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String ofTotal(int value, int total) {
    return '$value van $total';
  }

  @override
  String squareEmpty(String square) {
    return '$square, leeg';
  }

  @override
  String squarePiece(String square, String piece) {
    return '$square, $piece';
  }

  @override
  String pieceName(String side, String role) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'witte',
      'other': 'zwarte',
    });
    String _temp1 = intl.Intl.selectLogic(role, {
      'king': 'koning',
      'queen': 'dame',
      'rook': 'toren',
      'bishop': 'loper',
      'knight': 'paard',
      'other': 'pion',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String get selected => 'geselecteerd';

  @override
  String topicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'hangingPiece': 'Ongedekte stukken',
      'trappedPiece': 'Gevangen stukken',
      'defensiveMove': 'Verdedigen',
      'mateIn1': 'Mat in één',
      'mateIn2': 'Mat in twee',
      'backRankMate': 'Mat op de onderste rij',
      'fork': 'Vorken',
      'pin': 'Penningen',
      'skewer': 'Spiesen',
      'discoveredAttack': 'Aftrekaanvallen',
      'capturingDefender': 'Verdediger uitschakelen',
      'deflection': 'Afleiding',
      'attraction': 'Lokken',
      'exposedKing': 'Open koning',
      'kingsideAttack': 'Koningsaanval',
      'promotion': 'Promotie',
      'pawnEndgame': 'Pionneneindspelen',
      'rookEndgame': 'Toreneindspelen',
      'queenEndgame': 'Dame-eindspelen',
      'minorPieceEndgame': 'Loper- en paardeindspelen',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String topicRule(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'hangingPiece': 'Een stuk zonder voldoende dekking kun je gewoon slaan.',
      'trappedPiece': 'Val een stuk aan dat geen veilig veld meer heeft.',
      'defensiveMove':
          'Word je aangevallen, zoek dan de zet die alles bij elkaar houdt.',
      'mateIn1': 'Bekijk eerst alle schaakzetten.',
      'mateIn2':
          'Zoek het schaak dat maar één antwoord toelaat en maak het af.',
      'backRankMate': 'Een koning achter zijn eigen pionnen is kwetsbaar op de laatste rij.',
      'fork': 'Eén zet valt twee doelen aan en maar één ervan is te redden.',
      'pin': 'Een gepend stuk kan niet weg zonder prijs te geven wat erachter staat.',
      'skewer':
          'Val het waardevolle stuk vooraan aan en win het stuk erachter.',
      'discoveredAttack': 'Speel een stuk weg en open de lijn van een ander.',
      'capturingDefender': 'Sla het stuk dat je echte doel verdedigt.',
      'deflection': 'Dwing een verdediger zijn taak op te geven.',
      'attraction': 'Lok een stuk naar een veld waar je het kunt aanvallen.',
      'exposedKing':
          'Een koning zonder beschutting kan niet elk schaak opvangen.',
      'kingsideAttack':
          'Breng meer aanvallers naar de koning dan er verdedigers zijn.',
      'promotion': 'Maak de weg vrij en laat de pion promoveren.',
      'pawnEndgame': 'Tel de zetten en gebruik je koning.',
      'rookEndgame': 'Houd je toren actief.',
      'queenEndgame': 'Gebruik schaaks om je dame steeds beter neer te zetten.',
      'minorPieceEndgame':
          'Zet je lichte stuk waar het pionnen stopt en je koning helpt.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get playIntro =>
      'Speel een hele partij. Daarna kun je je fouten bekijken.';

  @override
  String get yourColour => 'Jouw kleur';

  @override
  String get white => 'Wit';

  @override
  String get black => 'Zwart';

  @override
  String get random => 'Willekeurig';

  @override
  String opponentLevel(int level) {
    return 'Tegenstander: niveau $level van 8';
  }

  @override
  String levelHint(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'level1': 'Rustig: maakt af en toe een fout',
      'level2': 'Recreatieve clubspeler',
      'level3': 'Degelijke clubspeler',
      'level4': 'Sterke clubspeler',
      'level5': 'Zeer sterke clubspeler',
      'level6': 'Meesterniveau',
      'level7': 'Boven meesterniveau',
      'other': 'Volle kracht: Stockfish zonder beperking',
    });
    return '$_temp0';
  }

  @override
  String get startGame => 'Partij starten';

  @override
  String get yourMove => 'Jij bent aan zet.';

  @override
  String get thinking => 'De computer denkt na…';

  @override
  String get engineFailed => 'De computertegenstander werkt niet meer.';

  @override
  String get undo => 'Terug';

  @override
  String get resign => 'Opgeven';

  @override
  String get resignConfirm => 'Wil je deze partij opgeven?';

  @override
  String get cancel => 'Annuleren';

  @override
  String get newGame => 'Nieuwe partij';

  @override
  String get youWon => 'Je hebt gewonnen!';

  @override
  String get youLost => 'Je hebt verloren.';

  @override
  String get draw => 'Remise.';

  @override
  String endReason(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'checkmate': 'Door schaakmat',
      'stalemate': 'Door pat',
      'insufficientMaterial': 'Geen van beide kan mat geven',
      'repetition': 'Dezelfde stelling kwam drie keer voor',
      'fiftyMoves': 'Vijftig zetten zonder slagzet of pionzet',
      'other': 'Door opgave',
    });
    return '$_temp0';
  }

  @override
  String get importGames => 'Partijen importeren';

  @override
  String get importHelp =>
      'Plak een partij in PGN-formaat, open een PGN-bestand of deel een partij met Blunder Guard vanuit een andere schaakapp.';

  @override
  String get pgnText => 'PGN-tekst';

  @override
  String get openFile => 'Bestand openen';

  @override
  String get readGames => 'Partijen lezen';

  @override
  String gamesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partijen gevonden',
      one: '1 partij gevonden',
      zero: 'Geen partijen gevonden',
    );
    return '$_temp0';
  }

  @override
  String gamesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count partijen konden niet worden gelezen en worden overgeslagen.',
      one: '1 partij kon niet worden gelezen en wordt overgeslagen.',
    );
    return '$_temp0';
  }

  @override
  String get pgnUnreadable =>
      'Deze tekst bevat geen volledige, geldige schaakpartij. Controleer of je de hele partij hebt gekopieerd.';

  @override
  String get fileUnreadable => 'Dit bestand kon niet worden geopend.';

  @override
  String get whoAreYou => 'Welke speler ben jij?';

  @override
  String get notSure => 'Niet in deze lijst';

  @override
  String get importAction => 'Importeren';

  @override
  String gamesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partijen toegevoegd',
      one: '1 partij toegevoegd',
      zero: 'Je had deze partijen al',
    );
    return '$_temp0';
  }

  @override
  String get gameAnalysed => 'Bekeken';

  @override
  String gameTitle(String white, String black) {
    return '$white – $black';
  }

  @override
  String get youPlayed => 'Met welke kleur speelde je?';

  @override
  String get findMistakes => 'Zoek mijn fouten';

  @override
  String analysing(int value) {
    return 'Fouten zoeken… $value%';
  }

  @override
  String get analysisNote =>
      'Je kunt deze pagina verlaten. De analyse pauzeert als je de app verlaat.';

  @override
  String get stop => 'Stoppen';

  @override
  String get analysisFailed =>
      'De analyse is onverwacht gestopt. Geanalyseerde zetten blijven bewaard.';

  @override
  String get noMistakes => 'Geen duidelijke fouten gevonden. Goed gespeeld!';

  @override
  String get keyMistakes => 'Belangrijkste fouten';

  @override
  String severity(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'inaccuracy': 'Onnauwkeurigheid',
      'mistake': 'Fout',
      'other': 'Blunder',
    });
    return '$_temp0';
  }

  @override
  String chanceDrop(int before, int after) {
    return 'De winstkans daalde van $before% naar $after%.';
  }

  @override
  String strongestReply(String move) {
    return 'Sterkste antwoord: $move';
  }

  @override
  String get showOnBoard => 'Toon op het bord';

  @override
  String whiteChance(int value) {
    return 'Winstkans voor wit: $value%';
  }

  @override
  String get firstPosition => 'Beginstelling';

  @override
  String get previousMove => 'Vorige zet';

  @override
  String get lastPosition => 'Eindstelling';

  @override
  String get startPosition => 'Beginstelling';

  @override
  String get deleteGame => 'Partij verwijderen';

  @override
  String get deleteGameConfirm =>
      'Deze partij en de oefeningen die ervan zijn gemaakt verwijderen? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get delete => 'Verwijderen';

  @override
  String get gameGone => 'Deze partij bestaat niet meer.';

  @override
  String get reviewGame => 'Deze partij bekijken';

  @override
  String get ownMistake => 'Uit je eigen partij';

  @override
  String youPlayedInstead(String move) {
    return 'In de partij speelde je $move.';
  }

  @override
  String theRole(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'king': 'de koning',
      'queen': 'de dame',
      'rook': 'de toren',
      'bishop': 'de loper',
      'knight': 'het paard',
      'other': 'de pion',
    });
    return '$_temp0';
  }

  @override
  String listAnd(String first, String second) {
    return '$first en $second';
  }

  @override
  String get whyBackRank =>
      'De koning zit opgesloten achter zijn eigen stukken, dus een schaak op de achterste rij is mat.';

  @override
  String whyMate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Het dwingt schaakmat in $count zetten af.',
      one: 'Het is meteen schaakmat.',
    );
    return '$_temp0';
  }

  @override
  String whyFork(String square, String actor, String targets) {
    return 'Vanaf $square valt $actor tegelijk $targets aan.';
  }

  @override
  String whySkewer(String front, String back) {
    return 'Het valt $front aan. Als dat stuk weggaat, gaat $back erachter verloren.';
  }

  @override
  String whyDiscovered(String actor, String target) {
    return 'De zet opent de lijn van $actor, die daarna $target wint.';
  }

  @override
  String whyDefender(String actor, String target) {
    return 'Het slaat $actor, de enige verdediger van $target.';
  }

  @override
  String whyTrapped(String target, String square) {
    return 'Er is geen veilig veld meer voor $target op $square.';
  }

  @override
  String whyPin(String target, String square) {
    return 'Op $square staat $target voor de koning en kan niet weg.';
  }

  @override
  String whyHanging(String target, String square) {
    return 'Niets beschermt $target op $square.';
  }

  @override
  String missedChance(String topic) {
    return 'Je miste een kans: $topic.';
  }

  @override
  String get missedMate => 'Je miste een geforceerd schaakmat.';

  @override
  String whyReply(String move, String reason) {
    return 'Waarom $move sterk is: $reason';
  }

  @override
  String extraAttention(String topic) {
    return 'Vandaag extra aandacht: $topic';
  }

  @override
  String get patternsTitle => 'Patronen';

  @override
  String get patternsHelp =>
      'Gebaseerd op je recente antwoorden en de fouten in je eigen partijen.';

  @override
  String skillLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'weak': 'Extra oefenen',
      'strong': 'Sterk',
      'other': 'In ontwikkeling',
    });
    return '$_temp0';
  }

  @override
  String get achievementsTitle => 'Prestaties';

  @override
  String achievement(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'firstLesson': 'Rond je eerste les af',
      'allLessons': 'Rond alle lessen af',
      'tenMastered': 'Beheers 10 patronen',
      'hundredMastered': 'Beheers 100 patronen',
      'allTopics': 'Probeer elk soort puzzel',
      'ownMistakesFixed': 'Verbeter 5 fouten uit je eigen partijen',
      'comeback': 'Los 10 puzzels op die je eerder versloegen',
      'weekStreak': 'Train 7 dagen op rij',
      'other': 'Bekijk 5 van je partijen',
    });
    return '$_temp0';
  }

  @override
  String get earned => 'Behaald';

  @override
  String get backupTitle => 'Reservekopie';

  @override
  String get backupHelp =>
      'Je voortgang staat alleen op deze telefoon. Bewaar een kopie voor de zekerheid of om over te stappen op een andere telefoon.';

  @override
  String get backupSave => 'Reservekopie maken';

  @override
  String get backupRestore => 'Reservekopie terugzetten';

  @override
  String get backupSaved => 'Reservekopie bewaard.';

  @override
  String get backupSaveFailed => 'De reservekopie kon niet worden bewaard.';

  @override
  String get backupRestored => 'Je voortgang is teruggezet.';

  @override
  String get backupInvalid =>
      'Dit bestand is geen bruikbare reservekopie van Blunder Guard. Er is niets veranderd.';

  @override
  String get backupConfirm =>
      'Alle voortgang en partijen op deze telefoon vervangen door de reservekopie? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get replace => 'Vervangen';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyText =>
      'Blunder Guard werkt volledig offline. Er is geen account, geen reclame en geen tracking, en de app kan het internet niet gebruiken. Je partijen en voortgang blijven op deze telefoon, tenzij je ze zelf bewaart of deelt.';

  @override
  String get aboutTitle => 'Over Blunder Guard';

  @override
  String get aboutText =>
      'Blunder Guard is vrije software onder de GNU General Public License, versie 3. Schaakanalyse door Stockfish. Puzzels en kampioenspartijen van Lichess.';

  @override
  String sourceCode(String url) {
    return 'Broncode: $url';
  }

  @override
  String get playHeading => 'Jij bent • aan zet';

  @override
  String get sectionTraps => 'Vallen voor je tegenstander';

  @override
  String calculate(int moves) {
    return 'Reken $moves zetten vooruit';
  }

  @override
  String get calculateTask =>
      'Speel de zetten in je hoofd. Tik op het veld waar het stuk nu staat en dan waar het heen gaat.';

  @override
  String get patternQuiz => 'Herken het patroon';

  @override
  String get patternQuizHelp => 'Bekijk de zetten en benoem het idee erachter.';

  @override
  String get patternQuestion => 'Welk patroon was dit?';

  @override
  String get patternRight => 'Goed!';

  @override
  String patternWrong(String name) {
    return 'Dit was: $name';
  }

  @override
  String get playAgain => 'Nog eens tonen';

  @override
  String quizResult(int right, int total) {
    return 'Je herkende er $right van de $total.';
  }

  @override
  String topicMemory(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'hangingPiece': 'Denk aan een jas die van de kapstok valt. Losse stukken vallen eraf.',
      'trappedPiece':
          'Denk aan een vogel in een kooi. Sluit het deurtje voor je hem pakt.',
      'defensiveMove': 'Denk aan een paraplu. Open hem voordat het regent.',
      'mateIn1':
          'Denk aan kloppen op de deur van de koning. Probeer eerst elke klop.',
      'mateIn2':
          'Denk aan duwen en vangen. Het eerste schaak duwt, het tweede vangt.',
      'backRankMate': 'Denk aan een koning die in zijn kelder zit opgesloten. Geef de jouwe een raam.',
      'fork': 'Denk aan een vork met twee erwten eraan. Eén prik, twee doelen.',
      'pin': 'Denk aan een vlinder op een prikbord. Hij kan niet meer weg.',
      'skewer': 'Denk aan vlees aan een spies. Het grote stuk zit vooraan, het kleine erachter.',
      'discoveredAttack':
          'Denk aan een gordijn dat opengaat. Het gevaar stond er al achter.',
      'capturingDefender': 'Denk aan een kasteel zonder wachter. Haal de wachter weg en loop naar binnen.',
      'deflection':
          'Denk aan een keeper die wordt weggeroepen. Het doel is leeg.',
      'attraction':
          'Denk aan kaas in een muizenval. Bied hem aan en klap dicht.',
      'exposedKing': 'Denk aan een koning zonder jas in de sneeuw. Laat de wind blijven waaien.',
      'kingsideAttack': 'Denk aan een menigte voor één deur. Breng er één meer dan ze aankunnen.',
      'promotion':
          'Denk aan een hardloper vlak voor de finish. Maak de baan vrij.',
      'pawnEndgame': 'Denk aan een wedstrijd. Tel de stappen voor je begint.',
      'rookEndgame':
          'Denk aan een waakhond. Die werkt buiten, niet in zijn hok.',
      'queenEndgame':
          'Denk aan een herdershond. Ze drijft de koning op met schaaks.',
      'minorPieceEndgame': 'Denk aan een poortwachter. Eén stuk op het juiste veld stopt elke pion.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get championGames => 'Partijen om de wereldtitel';

  @override
  String openTitle(String year) {
    return 'Wereldkampioenschap $year';
  }

  @override
  String womenTitle(String year) {
    return 'Wereldkampioenschap vrouwen $year';
  }

  @override
  String matchScore(String score, String place) {
    return '$score in $place';
  }

  @override
  String tieBreakScore(String score) {
    return 'Tiebreak: $score';
  }

  @override
  String gameNumber(int number) {
    return 'Partij $number';
  }

  @override
  String tieBreakGame(int number) {
    return 'Tiebreak $number';
  }

  @override
  String gameAndResult(String players, String result) {
    return '$players, $result';
  }

  @override
  String get famousGame => 'Beroemde partij';

  @override
  String get keyMoments => 'Sleutelmomenten';

  @override
  String keyMomentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sleutelmomenten',
      one: '1 sleutelmoment',
      zero: 'Geen sleutelmomenten om te oefenen',
    );
    return '$_temp0';
  }

  @override
  String get practiseMoments => 'Vind zelf de sleutelzetten';

  @override
  String get noKeyMoments =>
      'Deze partij was zo in evenwicht dat geen enkele zet eruit sprong. Speel hem na en zie hoe beide spelers problemen voorkomen.';

  @override
  String momentLabel(int number, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'wit',
      'other': 'zwart',
    });
    return 'Zet $number, $_temp0 aan zet';
  }

  @override
  String momentProgress(int current, int total) {
    return 'Sleutelmoment $current van $total';
  }

  @override
  String momentTask(String player) {
    return '$player is aan zet. Wat zou jij spelen?';
  }

  @override
  String sameAsChampion(String player) {
    return 'Je speelde dezelfde zet als $player!';
  }

  @override
  String goodAsChampion(String player, String move) {
    return 'Net zo goed als de zet van $player, $move.';
  }

  @override
  String betterThanChampion(String player, String move) {
    return 'Jij vond wat $player miste! In de partij volgde $move.';
  }

  @override
  String championFound(String player, String move) {
    return '$player vond $move.';
  }

  @override
  String championMissed(String best, String player, String move) {
    return 'De beste zet was $best. $player miste die en speelde $move.';
  }

  @override
  String otherMoves(int loss) {
    return 'Elke andere zet kost minstens $loss% winstkans.';
  }

  @override
  String bestLine(String line) {
    return 'Beste voortzetting: $line';
  }

  @override
  String get closeApp => 'App sluiten';

  @override
  String keyMovesFound(int found, int total) {
    return '$found van de $total sleutelzetten gevonden';
  }

  @override
  String get momentFound => 'Gevonden';

  @override
  String get momentMissed => 'Nog niet gevonden';

  @override
  String get notation => 'Zetten lezen en schrijven';

  @override
  String get notationIntro =>
      'Schaaknotatie is een geheime code die iedereen kan leren. Elke zet is een heel klein verhaal: wie, waarheen en wat gebeurt er.';

  @override
  String notationLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'squares': 'Zoek het adres',
      'pieces': 'Wie zet er?',
      'signs': 'Zwaarden en tralies',
      'special': 'Bijzondere zetten',
      'name': 'Kraak de code',
      'write': 'Schrijf het zelf',
      'other': 'Lees een hele partij',
    });
    return '$_temp0';
  }

  @override
  String notationLevelHelp(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'squares': 'Velden zoals e4',
      'pieces': 'Letters zoals N en Q',
      'signs': 'Tekens zoals x, + en #',
      'special': 'Rokade, promotie en meer',
      'name': 'Zie een zet, kies de notatie',
      'write': 'Zie een zet, schrijf de notatie',
      'other': 'Speel een beroemde partij na vanaf de notatie',
    });
    return '$_temp0';
  }

  @override
  String get notationAnimals =>
      '🐒 Aap, 🐻 Beer, 🐹 Cavia, 🐬 Dolfijn, 🦆 Eend, 🐟 Forel, 🐐 Geit, 🐶 Hond';

  @override
  String get notationAnimalsHelp =>
      'In elke straat woont een dier. Zeg het rijtje drie keer hardop:';

  @override
  String notationAid(String sign) {
    String _temp0 = intl.Intl.selectLogic(sign, {
      'address': 'Elk veld heeft een adres. Eerst de straat: een letter van a tot h. Dan de verdieping: een cijfer van 1 tot 8. Dus eerst lopen, dan de trap op.',
      'king': 'Koning, in het Engels king. Ook in het Nederlands een K.',
      'queen': 'Dame, in het Engels queen. De Q is een ronde kroon met een lint. In Nederlandse boeken: D.',
      'rook': 'Toren, in het Engels rook. Denk aan een rots van een toren. In Nederlandse boeken: T.',
      'bishop': 'Loper, in het Engels bishop. Denk aan een B van baan: hij glijdt over schuine banen. In Nederlandse boeken: L.',
      'knight': 'Paard, in het Engels knight. Luister naar het paard: Nnnhihihi! In Nederlandse boeken: P.',
      'pawn': 'Pion. Te klein voor een letter. Zie je alleen een adres, dan gaat er een pion heen.',
      'takes': 'Slaan. Twee gekruiste zwaarden: er wordt gevochten.',
      'check': 'Schaak. Het kruis van een verbanddoos: de koning heeft nu hulp nodig.',
      'mate':
          'Schaakmat. De tralies van een gevangenis: de koning zit opgesloten.',
      'good': 'Een goede zet. Iemand roept: wauw! Twee betekent briljant.',
      'bad': 'Een fout. Hè, waarom? Twee betekent een blunder.',
      'castleShort':
          'Korte rokade. Tel de rondjes: de toren springt twee velden.',
      'castleLong': 'Lange rokade. Drie rondjes: de toren springt drie velden.',
      'which': 'Twee paarden kunnen naar d2. De extra letter zegt welk: dat uit de b-straat.',
      'promotion': 'Een pion bereikt de laatste rij. Lees = als “wordt”: de pion wordt een dame.',
      'read': 'Lees in vier woorden: Wie? Wam! Waar? Wauw! Wie: het paard. Wam: het slaat iets. Waar: op f3. Wauw: schaak!',
      'write': 'Schrijven gaat met dezelfde vier woorden, in dezelfde volgorde: Wie? Wam! Waar? Wauw! Sla over wat niet gebeurt.',
      'who': 'Wie? Schrijf de letter van het stuk. Een pion heeft geen letter.',
      'whack': 'Wam! Schrijf x, maar alleen als er iets geslagen wordt.',
      'where': 'Waar? Schrijf het veld waar het stuk belandt, nooit waar het vandaan komt.',
      'wow': 'Wauw! Eindig met + bij schaak of # bij mat. Bij een rustige zet ben je al klaar.',
      'pawnTakes': 'Een pion die slaat noemt eerst zijn eigen straat: de pion van de e-lijn slaat op d5.',
      'other': 'Eén nummer is twee zetten: eerst wit, dan zwart. Net als dansen: stap, stap.',
    });
    return '$_temp0';
  }

  @override
  String get notationStart => 'Spelen maar';

  @override
  String notationTapSquare(String square) {
    return 'Tik op $square';
  }

  @override
  String get notationNoEdge => 'Nu zonder de letters en cijfers!';

  @override
  String notationPlay(String move) {
    return 'Speel $move';
  }

  @override
  String get notationWhich => 'Welke notatie hoort bij deze zet?';

  @override
  String notationWrongSquare(String square) {
    return 'Dat was $square. Eerst de straat, dan de verdieping.';
  }

  @override
  String notationWrongMove(String words) {
    return 'Die niet. Er staat: $words.';
  }

  @override
  String notationRight(String words) {
    return 'Ja! $words.';
  }

  @override
  String get notationAids => 'Geheugenplaatjes';

  @override
  String notationMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fouten. Bekijk de plaatjes en probeer het nog eens.',
      one: '1 fout. Bijna perfect!',
      zero: 'Geen enkele fout!',
    );
    return '$_temp0';
  }

  @override
  String get notationOpera =>
      'Je hebt net een hele partij gelezen! Morphy speelde hem in 1858, in een loge van de opera in Parijs.';

  @override
  String starCount(int count) {
    return '$count van 3 sterren';
  }

  @override
  String wordsPiece(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'K': 'Koning',
      'Q': 'Dame',
      'R': 'Toren',
      'B': 'Loper',
      'N': 'Paard',
      'other': 'Pion',
    });
    return '$_temp0';
  }

  @override
  String wordsFromFile(String piece, String file) {
    return '$piece van de $file-lijn';
  }

  @override
  String wordsFromRank(String piece, String rank) {
    return '$piece van rij $rank';
  }

  @override
  String wordsFromSquare(String piece, String square) {
    return '$piece van $square';
  }

  @override
  String wordsTo(String piece, String square) {
    return '$piece naar $square';
  }

  @override
  String wordsTakes(String piece, String square) {
    return '$piece slaat op $square';
  }

  @override
  String wordsBecomes(String move, String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'Q': 'dame',
      'R': 'toren',
      'B': 'loper',
      'other': 'paard',
    });
    return '$move, wordt een $_temp0';
  }

  @override
  String wordsCheck(String move) {
    return '$move, schaak';
  }

  @override
  String wordsMate(String move) {
    return '$move, schaakmat';
  }

  @override
  String get wordsShort => 'Korte rokade';

  @override
  String get wordsLong => 'Lange rokade';

  @override
  String get notationWrite => 'Schrijf deze zet';

  @override
  String notationArrow(String from, String to) {
    return 'Van $from naar $to';
  }

  @override
  String get notationBecomesQueen => 'De pion wordt een dame.';

  @override
  String get notationErase => 'Wis het laatste teken';

  @override
  String get notationCheck => 'Controleer je antwoord';

  @override
  String writingHint(String hint) {
    String _temp0 = intl.Intl.selectLogic(hint, {
      'piece': 'Wie? Begin met de letter van het stuk.',
      'pawn': 'Wie? Een pion heeft geen letter, dus begin met het veld waar hij belandt.',
      'pawnTakes':
          'Wie? Een pion die slaat begint met de straat waar hij vandaan komt.',
      'castle': 'De koning en toren gaan samen. Springt de toren twee velden of drie?',
      'which': 'Goed zo ver! Twee stukken kunnen daarheen. Zet de straat of verdieping erbij van het stuk dat gaat.',
      'takes': 'Goed zo ver! Wam! Er wordt iets geslagen.',
      'square':
          'Goed zo ver! Waar belandt het? Eerst de straat, dan de verdieping.',
      'promotion': 'Goed zo ver! Wat wordt de pion? Schrijf = en de letter.',
      'check': 'Goed zo ver! Wauw! De koning staat schaak.',
      'mate': 'Goed zo ver! Wauw! De koning kan niet ontsnappen.',
      'other': 'Dit is al compleet. Er hoeft niets bij.',
    });
    return '$_temp0';
  }

  @override
  String get woodpecker => 'Spechttraining';

  @override
  String get woodpeckerIntro =>
      'Een specht tikt op dezelfde plek tot hij erdoor is. Je lost dezelfde puzzels ronde na ronde op, steeds in ongeveer de helft van de dagen, tot je de patronen in één oogopslag ziet.';

  @override
  String get woodpeckerTips =>
      'Reken de hele variant uit voordat je zet: je eerste poging telt. Eerst nauwkeurig, de snelheid komt vanzelf.';

  @override
  String get woodpeckerCredit =>
      'Gebaseerd op de trainingsmethode van Hans Tikkanen en Axel Smith. De puzzels komen van Lichess.';

  @override
  String get woodpeckerSize => 'Hoeveel puzzels?';

  @override
  String get woodpeckerDifficulty => 'Hoe moeilijk?';

  @override
  String woodpeckerLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'easy': 'Makkelijk',
      'medium': 'Gemiddeld',
      'hard': 'Moeilijk',
      'expert': 'Zeer moeilijk',
      'other': 'Meester',
    });
    return '$_temp0';
  }

  @override
  String woodpeckerSchedule(int rounds, String days) {
    return '$rounds rondes, in dagen: $days';
  }

  @override
  String get woodpeckerStart => 'Start ronde 1';

  @override
  String woodpeckerContinue(int round) {
    return 'Verder met ronde $round';
  }

  @override
  String woodpeckerNextRound(int round) {
    return 'Start ronde $round';
  }

  @override
  String woodpeckerNextHelp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dezelfde puzzels, nu in $days dagen.',
      one: 'Dezelfde puzzels, nu in 1 dag.',
    );
    return '$_temp0 Neem gerust eerst een dag rust.';
  }

  @override
  String woodpeckerRound(int round, int total) {
    return 'Ronde $round van $total';
  }

  @override
  String woodpeckerDone(int done, int total) {
    return '$done van de $total puzzels gedaan';
  }

  @override
  String woodpeckerDaysLeft(int days, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Nog $days dagen',
      one: 'Laatste dag',
    );
    return '$_temp0: ongeveer $count per dag';
  }

  @override
  String get woodpeckerLate =>
      'De dagen voor deze ronde zijn om. Geen probleem: maak hem rustig af.';

  @override
  String woodpeckerScore(int correct, int done) {
    return '$correct van $done goed';
  }

  @override
  String woodpeckerPace(int seconds) {
    return '$seconds seconden per puzzel';
  }

  @override
  String woodpeckerRoundDone(int round) {
    return 'Ronde $round klaar!';
  }

  @override
  String get woodpeckerComplete =>
      'Je hebt alle rondes gedaan. Deze patronen zitten erin!';

  @override
  String get woodpeckerNewSet => 'Kies een nieuwe set';

  @override
  String get woodpeckerStop => 'Stop met deze set';

  @override
  String get woodpeckerStopConfirm =>
      'Stoppen met deze set? Je ziet de rondes dan niet meer en een nieuwe set begint bij ronde 1.';

  @override
  String get woodpeckerStopYes => 'Stoppen';

  @override
  String get woodpeckerMissed =>
      'Gemist. Volg de pijl om de oplossing te spelen.';

  @override
  String get woodpeckerMissedDone =>
      'Deze telt als gemist. Je komt hem in de volgende ronde weer tegen.';

  @override
  String woodpeckerTime(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconden',
      one: '1 seconde',
    );
    return '$_temp0';
  }

  @override
  String woodpeckerTimeBefore(String now, String before) {
    return '$now. Vorige ronde: $before.';
  }

  @override
  String woodpeckerRatings(int from, int to) {
    return 'Puzzelrating $from tot $to';
  }

  @override
  String trainMotto(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'notation': 'Zeven korte spelletjes',
      'lessons': 'Eén idee tegelijk',
      'topics': '20 patronen om te kennen',
      'woodpecker': 'Elke ronde sneller',
      'ahead': 'Zie het voor je het speelt',
      'other': 'Vind de beslissende zetten',
    });
    return '$_temp0';
  }

  @override
  String lessonsDone(int done, int total) {
    return '$done van $total klaar';
  }

  @override
  String topicGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'safety': 'Houd je stukken veilig',
      'mate': 'Schaakmat',
      'tactics': 'Win materiaal',
      'other': 'Eindspelen',
    });
    return '$_temp0';
  }

  @override
  String get board3d => '3D-bord';

  @override
  String get board2d => 'Gewoon bord';

  @override
  String get board3dHelp =>
      'Sleep om rond te kijken en knijp met twee vingers om te zoomen.';

  @override
  String get board3dFailed =>
      'Deze telefoon kan het 3D-bord niet tonen. Daarom is het gewone bord terug.';

  @override
  String get boardMotionTitle => 'Beweging op het 3D-bord';

  @override
  String boardMotion(String speed) {
    String _temp0 = intl.Intl.selectLogic(speed, {
      'off': 'Uit',
      'fast': 'Snel',
      'cinematic': 'Als een film',
      'other': 'Normaal',
    });
    return '$_temp0';
  }

  @override
  String get changeView => 'Verander het aanzicht';

  @override
  String get promoteTo => 'Laat de pion promoveren tot';

  @override
  String get lookTitle => 'Bord en stukken';

  @override
  String get lookHelp => 'Kies de omgeving en de legers van het 3D-bord.';

  @override
  String get lookPlace => 'Bord';

  @override
  String get lookWhite => 'Witte stukken';

  @override
  String get lookBlack => 'Zwarte stukken';

  @override
  String get lookReset => 'Terug naar het standaardbord en de standaardstukken';

  @override
  String lookCloser(String name) {
    return 'Bekijk van dichtbij: $name';
  }

  @override
  String get lookTurn => 'Sleep om de stukken te draaien.';

  @override
  String get lookMove => 'Laat een zet zien';

  @override
  String get lookChoose => 'Gebruik deze stukken';

  @override
  String get lookChosen => 'Je gebruikt deze stukken';

  @override
  String get training3d => '3D-bord ook bij training en naspelen';

  @override
  String get soundTitle => 'Geluid en muziek';

  @override
  String get soundHelp => 'Zetten, omgeving en muziek.';

  @override
  String get soundOn => 'Geluid';

  @override
  String get soundEffects => 'Zetten';

  @override
  String get soundPlaces => 'Omgeving';

  @override
  String get soundPlacesHelp =>
      'Golven, wind of vogels, passend bij je 3D-bord.';

  @override
  String get soundMusic => 'Muziek';

  @override
  String get musicShuffle => 'Willekeurig';

  @override
  String get musicRepeat => 'Dit nummer herhalen';

  @override
  String get musicNext => 'Volgend nummer';

  @override
  String musicChoice(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'everything': 'Alle muziek',
      'quiet': 'Rustige aandacht',
      'zen': 'Zentuin',
      'nordic': 'Het noorden',
      'olympus': 'Olympus',
      'desert': 'Woestijnreis',
      'jungle': 'Jungletempel',
      'future': 'Toekomst',
      'animals': 'Dierenrijk',
      'other': 'Geen muziek',
    });
    return '$_temp0';
  }

  @override
  String musicMood(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'everything': 'Alle nummers achter elkaar.',
      'quiet': 'Kalme piano om bij na te denken.',
      'zen': 'Tokkelende snaren en een fluit.',
      'nordic': 'Trage strijkers en diepe trommels.',
      'olympus': 'Trots, met koper en strijkers.',
      'desert': 'Geheimzinnige snaren en handtrommels.',
      'jungle': 'Marimba op reis.',
      'future': 'Zachte synthesizers met een puls.',
      'animals': 'Vrolijke blaasinstrumenten.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get planTitle => 'Trainingsplan';

  @override
  String get planOffer =>
      'Krijg een schema dat past bij je niveau, je doel en je week.';

  @override
  String get planMake => 'Maak mijn plan';

  @override
  String get planOpen => 'Bekijk het plan';

  @override
  String get planNew => 'Maak een nieuw plan';

  @override
  String get planIntro =>
      'Beantwoord een paar vragen. Je ziet je eerste week voordat je beslist.';

  @override
  String get planLevelQuestion => 'Hoe goed schaak je?';

  @override
  String get planLevelKnown => 'Je niveau';

  @override
  String planLevelFrom(int count, int rating) {
    return 'Na $count oefeningen is je puzzelrating $rating. Het plan begint daar en oefent je zwakste patronen het meest.';
  }

  @override
  String planLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'beginner': 'Ik leer de regels',
      'casual': 'Ik speel af en toe',
      'club': 'Ik speel vaak',
      'other': 'Ik speel bij een club of toernooien',
    });
    return '$_temp0';
  }

  @override
  String get planGoalQuestion => 'Wat wil je verbeteren?';

  @override
  String planGoal(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'allRound': 'Van alles wat',
      'blunders': 'Minder blunders',
      'tactics': 'Scherpere tactiek',
      'calculation': 'Vooruitdenken',
      'other': 'Betere eindspelen',
    });
    return '$_temp0';
  }

  @override
  String get planDaysQuestion => 'Op welke dagen?';

  @override
  String get planTimeQuestion => 'Hoeveel tijd per dag?';

  @override
  String planMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten',
      one: '$count minuut',
    );
    return '$_temp0';
  }

  @override
  String get planFirstWeek => 'Je eerste week';

  @override
  String get planNoDays => 'Kies minstens één dag.';

  @override
  String get planAdapts =>
      'Het plan duurt vier weken. Elke training wordt op de dag zelf gekozen, uit wat je op dat moment moeilijk vindt.';

  @override
  String get planStart => 'Start dit plan';

  @override
  String get planKeep => 'Houd mijn huidige plan';

  @override
  String get planChange => 'Wijzig het plan';

  @override
  String get planStop => 'Stop het plan';

  @override
  String get planStopConfirm =>
      'Dit plan stoppen? Je resultaten blijven bewaard.';

  @override
  String planWeek(int week, int total) {
    return 'Trainingsplan: week $week van $total';
  }

  @override
  String planToday(int done, int total) {
    return 'Vandaag: $done van $total klaar';
  }

  @override
  String get planDoneToday => 'Goed gedaan! De training van vandaag is klaar.';

  @override
  String get planRest => 'Vandaag is een rustdag.';

  @override
  String planNext(String day) {
    return 'Volgende training: $day';
  }

  @override
  String get planAnyway => 'Toch vandaag trainen';

  @override
  String get planOver => 'Je vier weken zijn voorbij';

  @override
  String planResult(int done, int planned, int before, int after) {
    return 'Je hebt $done van de $planned trainingen afgemaakt. Je puzzelrating ging van $before naar $after.';
  }

  @override
  String get planThisWeek => 'Deze week';

  @override
  String planDay(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'done': 'klaar',
      'missed': 'gemist',
      'today': 'vandaag',
      'coming': 'gepland',
      'other': 'rust',
    });
    return '$_temp0';
  }

  @override
  String get planMissed =>
      'Een dag gemist? Er gaat niets verloren: je gaat gewoon verder waar je was.';

  @override
  String planSessions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen afgemaakt',
      one: '1 training afgemaakt',
      zero: 'Nog geen training afgemaakt',
    );
    return '$_temp0';
  }

  @override
  String planRating(int before, int now) {
    return 'Puzzelrating: $before aan het begin, $now nu';
  }

  @override
  String get planStepDone => 'Klaar';

  @override
  String planStep(String activity, String topic, int number) {
    String _temp0 = intl.Intl.selectLogic(activity, {
      'daily': 'Dagelijkse oefening',
      'notation': 'Zetten lezen en schrijven',
      'lesson': 'Volgende les',
      'topic': 'Puzzels: $topic',
      'calculate': 'Rekentrainer',
      'woodpecker': 'Spechttraining',
      'champions': 'Sleutelmomenten uit titelpartijen',
      'play': 'Partij tegen niveau $number',
      'other': 'Bekijk een van je partijen',
    });
    return '$_temp0';
  }

  @override
  String planWhy(String activity) {
    String _temp0 = intl.Intl.selectLogic(activity, {
      'daily': 'Oude oefeningen komen terug vlak voor je ze vergeet.',
      'notation': 'Zodat je boeken en partijen kunt volgen.',
      'lesson': 'Eén idee om te onthouden.',
      'topic': 'Een patroon dat je in je eigen partijen tegenkomt.',
      'calculate': 'Zie de stelling zonder de stukken te verzetten.',
      'woodpecker': 'Los dezelfde puzzels opnieuw op, steeds sneller.',
      'champions': 'Vind de zet die een titel besliste.',
      'play': 'Gebruik wat je hebt geleerd.',
      'other': 'Van je eigen fouten leer je het meest.',
    });
    return '$_temp0';
  }

  @override
  String get tourTitle => 'Rondleiding';

  @override
  String get tourOfferTitle => 'Nieuw hier?';

  @override
  String get tourOffer =>
      'Zie in twee minuten wat Blunder Guard voor je kan doen.';

  @override
  String get tourStart => 'Start de rondleiding';

  @override
  String get tourNoThanks => 'Nee, bedankt';

  @override
  String tourPage(int page, int total) {
    return '$page van $total';
  }

  @override
  String tourLook(String name) {
    return 'Neem een kijkje: $name';
  }

  @override
  String get tourWelcome =>
      'Welkom! Blunder Guard leert je gevaar en kansen te zien voordat je zet.';

  @override
  String get tourOffline =>
      'Alles werkt zonder internet, en niets verlaat je telefoon.';

  @override
  String get tourMemory =>
      'Oefeningen komen terug na 1, 3, 7, 14 en 30 dagen, zodat je ze onthoudt.';

  @override
  String get tourTryTitle => 'Probeer het: mat in één';

  @override
  String get tourTry =>
      'Tik op de witte toren en dan op het veld waar hij schaakmat geeft. Slepen kan ook.';

  @override
  String get tourTryWrong =>
      'Dat is geen schaakmat. Kijk naar de laatste rij, achter de eigen pionnen van zwart.';

  @override
  String get tourTrySolved =>
      'Schaakmat! De koning zit opgesloten achter zijn eigen pionnen. Alle oefeningen werken zo.';

  @override
  String get tourTrain =>
      'Bij Trainen kies je hoe je oefent. Met Start training op het beginscherm kiest de app voor je.';

  @override
  String get tourNotation => 'Notatie: lees en schrijf zetten zoals Pf3.';

  @override
  String get tourLessons =>
      'Lessen: één idee per keer, met een regel om te onthouden.';

  @override
  String get tourTopics => 'Puzzels per thema: vorken, penningen, mat en meer.';

  @override
  String get tourWoodpecker =>
      'Specht: herhaal een set tot je de antwoorden meteen ziet.';

  @override
  String get tourAhead =>
      'Rekentrainer: 10.000 korte lessen, van het bord zien tot hele varianten in je hoofd.';

  @override
  String get tourChampions =>
      'Titelpartijen: vind de zetten die kampioenen maakten.';

  @override
  String get tourPlay =>
      'Speel tegen de computer op acht niveaus, en neem zetten terug zo vaak je wilt.';

  @override
  String get tour3d =>
      '3D-bord: zet het aan tijdens een partij of bij Instellingen, en kies uit veel werelden en legers.';

  @override
  String get tour3dHow =>
      'Sleep over het 3D-bord om rond te kijken en knijp met twee vingers om in en uit te zoomen.';

  @override
  String get tourReview =>
      'Na een partij laat de engine zien waar de kansen keerden en waarom.';

  @override
  String get tourImport =>
      'Importeren: haal je partijen uit andere schaakapps binnen.';

  @override
  String get tourMistakes =>
      'Je fouten: van elke fout wordt een oefening gemaakt.';

  @override
  String get tourProgress =>
      'Voortgang toont je sterke en zwakke patronen, je reeks en je medailles.';

  @override
  String get tourSound =>
      'Geluid: muziek en natuurgeluiden staan uit tot je ze kiest.';

  @override
  String get tourBackup =>
      'Reservekopie: bewaar je voortgang in een bestand bij Instellingen.';

  @override
  String get tourPlan =>
      'Weet je niet waar je moet beginnen? Beantwoord vier vragen en krijg een weekplan op jouw niveau.';

  @override
  String get tourAgain =>
      'Je vindt deze rondleiding terug in het menu rechtsboven.';

  @override
  String get zoomIn => 'Inzoomen';

  @override
  String get zoomOut => 'Uitzoomen';

  @override
  String get wholeBoard => 'Hele bord tonen';

  @override
  String get dayTimeTitle => 'Tijd van de dag';

  @override
  String dayTime(String time) {
    String _temp0 = intl.Intl.selectLogic(time, {
      'morning': 'Ochtend',
      'afternoon': 'Middag',
      'sunset': 'Zonsondergang',
      'night': 'Nacht',
      'other': 'Zoals mijn klok',
    });
    return '$_temp0';
  }

  @override
  String get livingWorld => 'Levende werelden';

  @override
  String get livingWorldHelp =>
      'Water, bladeren en dieren bewegen rond het 3D-bord. Zet dit uit om de batterij te sparen.';

  @override
  String get improvementTitle => 'Word ik beter?';

  @override
  String get improvementMore => 'Mijn vooruitgang bekijken';

  @override
  String get improvementHelp =>
      'Je eerste resultaten vergeleken met je laatste. Kleine verschillen kunnen toeval zijn en tellen dus als gelijk.';

  @override
  String improvementVerdict(String verdict) {
    String _temp0 = intl.Intl.selectLogic(verdict, {
      'better': 'Ja, je wordt beter!',
      'same': 'Je houdt je niveau tot nu toe vast.',
      'mixed': 'Beter op sommige punten, zwakker op andere.',
      'worse': 'Je laatste resultaten zijn zwakker dan je eerste. Neem de tijd en controleer elke zet.',
      'other': 'Het is nog te vroeg om het te zeggen. Blijf trainen om erachter te komen.',
    });
    return '$_temp0';
  }

  @override
  String trendName(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {
      'games': 'Fouten in partijen',
      'puzzles': 'Puzzelniveau',
      'other': 'Geheugen',
    });
    return '$_temp0';
  }

  @override
  String trendDirection(String direction) {
    String _temp0 = intl.Intl.selectLogic(direction, {
      'better': 'beter',
      'worse': 'zwakker',
      'other': 'ongeveer gelijk',
    });
    return '$_temp0';
  }

  @override
  String trendChange(String first, String last) {
    return 'Van $first naar $last';
  }

  @override
  String trendMissing(String measure, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count geanalyseerde partijen nodig',
      one: 'nog 1 geanalyseerde partij nodig',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count nieuwe puzzels nodig',
      one: 'nog 1 nieuwe puzzel nodig',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count herhalingen nodig',
      one: 'nog 1 herhaling nodig',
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
      'games': 'Ernstige fouten per 40 zetten van jou. Lager is beter. Sterkere tegenstanders maken dit moeilijker.',
      'puzzles': 'Hoe moeilijk de nieuwe puzzels zijn die je kunt oplossen. Hoger is beter.',
      'other': 'Hoe vaak je een eerdere oefening zonder hulp oplost als die terugkomt. Hoger is beter.',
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
  String get movesTitle => 'Zetten';

  @override
  String get copyMoves => 'Kopieer de zetten';

  @override
  String get copyGame => 'Kopieer de partij (PGN)';

  @override
  String get copied => 'Gekopieerd. Je kunt het overal plakken.';

  @override
  String get explainMove => 'Leg deze zet uit';

  @override
  String get backToGame => 'Terug naar de partij';

  @override
  String whyBetter(String move) {
    return 'Waarom $move beter is';
  }

  @override
  String whyBest(String move) {
    return '$move was de beste zet';
  }

  @override
  String whyNearlyBest(String move, String best) {
    return '$move verandert de winstkansen nauwelijks. De beste zet was $best.';
  }

  @override
  String whyWorse(String move) {
    return 'Wat er misgaat na $move';
  }

  @override
  String get whyQuiet =>
      'Er gaat niet meteen iets verloren. De stukken staan alleen minder goed, en dat merk je later. Speel beide varianten om het verschil te zien.';

  @override
  String lineGoes(String line) {
    return 'Zo kan het verdergaan: $line';
  }

  @override
  String playLine(String move) {
    return 'Speel het na vanaf $move';
  }

  @override
  String chancesCompared(int best, String better, int left, String played) {
    return 'Winstkansen: $best% na $better, $left% na $played.';
  }

  @override
  String get outcomeMate => 'De variant eindigt in schaakmat.';

  @override
  String outcomeWins(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dit wint materiaal ter waarde van $count pionnen.',
      one: 'Dit wint een pion.',
    );
    return '$_temp0';
  }

  @override
  String outcomeLoses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dit verliest materiaal ter waarde van $count pionnen.',
      one: 'Dit verliest een pion.',
    );
    return '$_temp0';
  }

  @override
  String outcomeCosts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Het kost materiaal ter waarde van $count pionnen, maar er is niets beters.',
      one: 'Het kost een pion, maar er is niets beters.',
    );
    return '$_temp0';
  }

  @override
  String outcomeMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'De kans om materiaal ter waarde van $count pionnen te winnen is voorbij.',
      one: 'De kans om een pion te winnen is voorbij.',
    );
    return '$_temp0';
  }

  @override
  String get outcomeEven => 'In deze variant verliest niemand materiaal.';

  @override
  String factTakes(String piece, String square) {
    return 'Het slaat $piece op $square.';
  }

  @override
  String get factCheck =>
      'Het geeft schaak, dus de tegenstander moet meteen reageren.';

  @override
  String get factCastles =>
      'Het brengt de koning in veiligheid en de toren in het spel.';

  @override
  String factSaves(String piece, String square) {
    return 'Op $square was $piece in gevaar. Deze zet haalt het stuk daar weg.';
  }

  @override
  String factProtects(String piece, String square) {
    return 'Op $square was $piece in gevaar. Deze zet lost dat op.';
  }

  @override
  String factThreatens(String piece, String square) {
    return 'Het dreigt $piece op $square te winnen.';
  }

  @override
  String factDevelops(String piece) {
    return 'Het brengt $piece in het spel. In de opening moeten al je stukken snel meedoen.';
  }

  @override
  String get factCentre =>
      'Het neemt ruimte in het centrum. Vandaar kunnen stukken overal naartoe.';

  @override
  String get factOpenFile =>
      'Het zet de toren op een lijn zonder eigen pionnen, dus niets van jezelf staat in de weg.';

  @override
  String get factPassedPawn =>
      'Geen vijandelijke pion kan deze pion nog tegenhouden, en hij komt dichter bij promotie.';

  @override
  String get factActiveKing =>
      'Met weinig stukken over is de koning een sterk stuk. Hij loopt naar het centrum.';

  @override
  String factRoom(String piece, int before, int after) {
    return 'Het geeft $piece meer ruimte: van $before naar $after velden.';
  }

  @override
  String factLoses(String piece, String square) {
    return 'Op $square staat $piece in gevaar, en de tegenstander slaat toe.';
  }

  @override
  String get factNoCastling =>
      'Rokeren kan niet meer, dus de koning is moeilijker te beschermen.';

  @override
  String lookNow(String place, String white, String black) {
    return '$place. Wit: $white. Zwart: $black.';
  }

  @override
  String get lookFlat => 'Voor deze borden en stukken is het 3D-bord nodig.';

  @override
  String get trainer => 'Rekentrainer';

  @override
  String get trainerIntro =>
      'Leer zetten in je hoofd te zien. Het bord staat stil terwijl je denkt, en de hulp verdwijnt langzaam.';

  @override
  String trainerStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'crawl': 'Kruipen',
      'walk': 'Lopen',
      'run': 'Rennen',
      'longWalk': 'Lange wandeling',
      'longRun': 'Lange loop',
      'runFaster': 'Sneller rennen',
      'other': 'Eindspelen',
    });
    return '$_temp0';
  }

  @override
  String trainerSkill(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'crawl': 'Het bord zien zonder te kijken',
      'walk': 'Eén zet zien: schaaks, ongedekte stukken, mat in 1',
      'run': 'Ik zet, zij antwoorden, ik zet',
      'longWalk': 'Eén variant van 3 of 4 eigen zetten',
      'longRun': 'Een goede, een redelijke en een slechte zet vergelijken',
      'runFaster': 'Nieuwe stellingen tegen de klok',
      'other': 'Speel het uit tegen de computer',
    });
    return '$_temp0';
  }

  @override
  String trainerEndgame(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'twoRooks': 'Mat met twee torens',
      'kingQueen': 'Mat met de dame',
      'kingRook': 'Mat met één toren',
      'ruleOfSquare': 'De regel van het vierkant',
      'kingPawnWin': 'Koning en pion: winnen',
      'kingPawnHold': 'Koning en pion: remise houden',
      'lucena': 'Toreneindspel: Lucena',
      'other': 'Toreneindspel: Philidor',
    });
    return '$_temp0';
  }

  @override
  String trainerNow(String stage) {
    return 'Je bent hier: $stage';
  }

  @override
  String trainerLevel(int level) {
    return 'Niveau $level van 10';
  }

  @override
  String trainerNextStage(int good) {
    String _temp0 = intl.Intl.pluralLogic(
      good,
      locale: localeName,
      other: 'Eén goede dag gehad. Nog één met minstens 8 van de 10 goed opent de volgende fase.',
      zero: 'De volgende fase opent na twee trainingsdagen met minstens 8 van de 10 goed.',
    );
    return '$_temp0';
  }

  @override
  String get trainerLast =>
      'Alle fasen zijn open. Er blijven nieuwe lessen komen.';

  @override
  String trainerDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemiste lessen komen vandaag terug',
      one: '1 gemiste les komt vandaag terug',
    );
    return '$_temp0';
  }

  @override
  String get trainerStart => 'Start 10 lessen';

  @override
  String get trainerStages => 'De fasen';

  @override
  String get trainerLocked => 'Nog niet open. Tik om hier te beginnen.';

  @override
  String trainerSkip(String stage) {
    return 'Beginnen bij \"$stage\"?';
  }

  @override
  String get trainerSkipHelp =>
      'Deze fase gaat vanzelf open na goede trainingsdagen. Zijn de fasen ervoor makkelijk voor je, dan kun je nu al hier beginnen. Ze blijven open, voor de warming-up.';

  @override
  String get trainerSkipYes => 'Hier beginnen';

  @override
  String trainerWins(int wins) {
    return '$wins van 3 keer winst op rij';
  }

  @override
  String get trainerLearned => 'Geleerd';

  @override
  String trainerOpensWith(String stage) {
    return 'Opent met \"$stage\"';
  }

  @override
  String get trainerRealGames => 'Uit echte partijen';

  @override
  String get trainerRealGamesHelp =>
      'Puzzels uit partijen tussen mensen, op dezelfde manier op te lossen. Ze komen terug in je dagelijkse oefening.';

  @override
  String get trainerCharacters => 'De figuren';

  @override
  String get trainerCharactersHelp =>
      'Elk stuk is altijd hetzelfde figuur met een eigen kleur. Zo kun je varianten makkelijker voor je zien en onthouden.';

  @override
  String trainerCharacter(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'pawn': 'Kaars: een geel spoor',
      'knight': 'Groene kikker: slijm waar hij landt',
      'bishop': 'Blauwe schaatser: een blauw spoor',
      'rook': 'Rode trein: een rood spoor',
      'queen': 'Paarse draak: een paars spoor',
      'other': 'Zenuwachtig ei: trilt bij schaak, breekt bij mat',
    });
    return '$_temp0';
  }

  @override
  String trainerReported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemelde lessen',
      one: '1 gemelde les',
    );
    return '$_temp0';
  }

  @override
  String get trainerReportedHelp => 'Deze lessen krijg je niet meer.';

  @override
  String get trainerReportedClear => 'Weer gebruiken';

  @override
  String get trainerReport => 'Meld deze les';

  @override
  String get trainerReportDone => 'Gemeld. Je krijgt deze les niet meer.';

  @override
  String trainerChoice(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'light': 'Licht',
      'dark': 'Donker',
      'yes': 'Ja',
      'other': 'Nee',
    });
    return '$_temp0';
  }

  @override
  String get trainerNoBoard => 'Deze keer geen bord. Stel het je voor.';

  @override
  String get trainerTapSquares =>
      'Tik op de velden. Tik nog eens om er een terug te nemen.';

  @override
  String get trainerTapRoute => 'Tik op elk veld waar de kikker landt.';

  @override
  String get trainerTapMoves =>
      'Tik waar het stuk staat en dan waar het heen gaat. Tik hieronder op een zet om die terug te nemen.';

  @override
  String get trainerCheck => 'Controleer mijn antwoord';

  @override
  String get trainerUndo => 'Neem terug';

  @override
  String get trainerPredict => 'Goed! En wat zullen zij antwoorden?';

  @override
  String trainerForeseen(String move) {
    return 'Precies wat je zag: $move. Nu je volgende zet.';
  }

  @override
  String trainerOther(String move) {
    return 'Kan ook, maar deze keer spelen ze $move. Nu je volgende zet.';
  }

  @override
  String get trainerShowReply => 'Vertel me het antwoord';

  @override
  String trainerReplyIs(String move) {
    return 'Ze spelen $move. Nu je volgende zet.';
  }

  @override
  String trainerEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zetten ingevoerd',
      one: '1 zet ingevoerd',
      zero: 'Nog geen zetten ingevoerd',
    );
    return '$_temp0';
  }

  @override
  String trainerTime(String time) {
    return 'Tijd over: $time';
  }

  @override
  String get trainerRight => 'Goed!';

  @override
  String get trainerHalf => 'Goed, met een hint. Dat telt voor de helft.';

  @override
  String get trainerWrong => 'Niet goed. Deze les komt morgen terug.';

  @override
  String get trainerTimeUp => 'De tijd is om. Deze les komt morgen terug.';

  @override
  String trainerYourMove(int number, String move) {
    return 'Zet $number: je speelde $move.';
  }

  @override
  String trainerGrade(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'green': 'Beste',
      'yellow': 'Redelijk',
      'other': 'Verliest',
    });
    return '$_temp0';
  }

  @override
  String get trainerYourChoice => 'jouw keuze';

  @override
  String get trainerReplay => 'Naspelen';

  @override
  String get trainerStory => 'Onthoud het zo';

  @override
  String get trainerGiveUp => 'Opgeven';

  @override
  String trainerMoves(int moves, int best) {
    return 'Jij: $moves, best: $best';
  }

  @override
  String trainerOwnMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zetten',
      one: '1 zet',
    );
    return '$_temp0';
  }

  @override
  String trainerEnd(String end, String move) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'checkmate': 'Schaakmat!',
      'promoted': 'De pion is erdoor en het nieuwe stuk is veilig.',
      'wonRook': 'Je hebt de laatste toren gewonnen.',
      'held': 'Twintig zetten volgehouden. Dat is remise.',
      'draw': 'Remise. Goed gehouden!',
      'wrongStart': 'Met die eerste zet geef je het weg.',
      'winGone': 'Na $move is de winst weg.',
      'drawGone': 'Na $move is de remise weg.',
      'drawnInstead': 'Het is remise, dus de winst is weg.',
      'mated': 'Je staat schaakmat.',
      'pawnThrough': 'De pion is erdoor gekomen.',
      'other': 'Je hebt opgegeven.',
    });
    return '$_temp0';
  }

  @override
  String trainerOpened(String stage) {
    return 'Nieuwe fase open: $stage!';
  }
}
