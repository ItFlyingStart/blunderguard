import 'dart:convert';

import 'package:dartchess/dartchess.dart';

import 'lesson.dart' show LocalizedText;

/// A position from a title match with one or two clearly best moves.
class KeyMoment {
  KeyMoment.fromJson(Map<String, dynamic> json)
    : ply = json['ply'] as int,
      best = (json['best'] as List<dynamic>).cast<String>(),
      line = (json['line'] as List<dynamic>).cast<String>(),
      loss = json['loss'] as int;

  /// How many moves had been played.
  final int ply;

  /// Every move that counts as right, strongest first. In UCI.
  final List<String> best;

  /// How play could go on after the strongest move, which comes first.
  final List<String> line;

  /// Winning chances the next best move would give away, in percent.
  final int loss;
}

class ChampionGame {
  ChampionGame.fromJson(Map<String, dynamic> json)
    : round = json['round'] as int,
      tieBreak = json['tieBreak'] as bool? ?? false,
      white = json['white'] as String,
      black = json['black'] as String,
      result = json['result'] as String,
      opening = json['opening'] as String,
      sans = (json['moves'] as String).split(' '),
      whiteChances = (json['chances'] as List<dynamic>).cast<int>(),
      moments = [
        for (final moment in json['moments'] as List<dynamic>)
          KeyMoment.fromJson(moment as Map<String, dynamic>),
      ],
      note = switch (json['note']) {
        final Map<String, dynamic> text => LocalizedText.fromJson(text),
        _ => null,
      };

  /// Counted separately for the games of a tie-break.
  final int round;
  final bool tieBreak;
  final String white;
  final String black;
  final String result;
  final String opening;
  final List<String> sans;

  /// White's winning chances in percent, at the start and after each move.
  final List<int> whiteChances;
  final List<KeyMoment> moments;

  /// Why the game is famous. Null for most games.
  final LocalizedText? note;

  /// Points for [player]: 1, 0.5 or 0.
  double pointsFor(String player) => switch (result) {
    '1-0' => player == white ? 1 : 0,
    '0-1' => player == black ? 1 : 0,
    _ => 0.5,
  };

  /// The game with every position, which takes a moment to work out.
  ({List<Position> positions, List<Move> moves}) replay() {
    final positions = <Position>[Chess.initial];
    final moves = <Move>[];
    for (final san in sans) {
      final move = positions.last.parseSan(san)!;
      moves.add(move);
      positions.add(positions.last.play(move));
    }
    return (positions: positions, moves: moves);
  }
}

class ChampionMatch {
  ChampionMatch.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      year = json['year'] as int,
      women = json['women'] as bool,
      place = LocalizedText.fromJson(json['place'] as Map<String, dynamic>),
      players = (json['players'] as List<dynamic>).cast<String>(),
      story = LocalizedText.fromJson(json['story'] as Map<String, dynamic>),
      games = [
        for (final game in json['games'] as List<dynamic>)
          ChampionGame.fromJson(game as Map<String, dynamic>),
      ];

  final String id;
  final int year;
  final bool women;
  final LocalizedText place;

  /// The winner first.
  final List<String> players;
  final LocalizedText story;
  final List<ChampionGame> games;

  /// Names a moment in saved results, so it must never change.
  String momentKey(int game, KeyMoment moment) => '$id/$game/${moment.ply}';

  Iterable<String> momentKeys(int game) =>
      games[game].moments.map((moment) => momentKey(game, moment));

  bool get hasTieBreak => games.any((game) => game.tieBreak);

  double points(String player, {bool tieBreak = false}) => games
      .where((game) => game.tieBreak == tieBreak)
      .fold(0, (sum, game) => sum + game.pointsFor(player));

  static List<ChampionMatch> parseAll(String json) => [
    for (final match in jsonDecode(json) as List<dynamic>)
      ChampionMatch.fromJson(match as Map<String, dynamic>),
  ];
}
