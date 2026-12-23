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
  String get trainEmpty => 'Hier verschijnen puzzels en lessen.';

  @override
  String get playEmpty => 'Hier verschijnen je partijen tegen de computer.';

  @override
  String get reviewEmpty =>
      'Hier verschijnen je geïmporteerde en gespeelde partijen.';

  @override
  String get progressEmpty =>
      'Hier verschijnen je resultaten na je eerste oefening.';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get languageTitle => 'Taal';

  @override
  String get languageSystem => 'Taal van het apparaat gebruiken';

  @override
  String get licencesTitle => 'Opensourcelicenties';
}
