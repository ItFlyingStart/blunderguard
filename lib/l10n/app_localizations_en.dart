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
  String get trainEmpty => 'Puzzles and lessons will appear here.';

  @override
  String get playEmpty => 'Games against the computer will appear here.';

  @override
  String get reviewEmpty => 'Your imported and played games will appear here.';

  @override
  String get progressEmpty =>
      'Your results will appear here after your first exercise.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystem => 'Use device language';

  @override
  String get licencesTitle => 'Open-source licences';
}
