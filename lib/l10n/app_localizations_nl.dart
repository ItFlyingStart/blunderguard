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
      'Je opgeslagen voortgang was beschadigd. BlunderGuard is daarom opnieuw begonnen. Het oude bestand is bewaard.';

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
      'level1': 'Laat vaak stukken ongedekt staan',
      'level2': 'Maakt regelmatig fouten',
      'level3': 'Maakt af en toe een fout',
      'level4': 'Geeft zelden iets weg',
      'level5': 'Recreatieve clubspeler',
      'level6': 'Degelijke clubspeler',
      'level7': 'Sterke clubspeler',
      'other': 'Meesterniveau',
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
      'Plak een partij in PGN-formaat, open een PGN-bestand of deel een partij met BlunderGuard vanuit een andere schaakapp.';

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
  String betterMove(String move) {
    return 'Beter: $move';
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
      'Dit bestand is geen bruikbare reservekopie van BlunderGuard. Er is niets veranderd.';

  @override
  String get backupConfirm =>
      'Alle voortgang en partijen op deze telefoon vervangen door de reservekopie? Dit kan niet ongedaan worden gemaakt.';

  @override
  String get replace => 'Vervangen';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyText =>
      'BlunderGuard werkt volledig offline. Er is geen account, geen reclame en geen tracking, en de app kan het internet niet gebruiken. Je partijen en voortgang blijven op deze telefoon, tenzij je ze zelf bewaart of deelt.';

  @override
  String get aboutTitle => 'Over BlunderGuard';

  @override
  String get aboutText =>
      'BlunderGuard is vrije software onder de GNU General Public License, versie 3. Schaakanalyse door Stockfish. Puzzels en kampioenspartijen van Lichess.';

  @override
  String sourceCode(String url) {
    return 'Broncode: $url';
  }

  @override
  String get playHeading => 'Jij bent • aan zet';

  @override
  String get sectionTraps => 'Vallen voor je tegenstander';

  @override
  String get thinkAhead => 'Rekenen en onthouden';

  @override
  String calculate(int moves) {
    return 'Reken $moves zetten vooruit';
  }

  @override
  String get calculateHelp =>
      'De stukken blijven staan terwijl je de zetten invoert.';

  @override
  String get calculateTask =>
      'Speel de zetten in je hoofd. Tik op het veld waar het stuk nu staat en dan waar het heen gaat.';

  @override
  String get calculateNext =>
      'Goed. Stel je ook het antwoord voor en voer je volgende zet in.';

  @override
  String get showPieces => 'Toon de stukken';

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
  String get champions => 'Leer van kampioenen';

  @override
  String get championGames => 'Partijen om de wereldtitel';

  @override
  String get championGamesHelp =>
      'Speel de titelmatches sinds 2016 na en vind zelf de belangrijkste zetten.';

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
}
