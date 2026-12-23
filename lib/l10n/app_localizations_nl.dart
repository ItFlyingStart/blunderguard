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
}
