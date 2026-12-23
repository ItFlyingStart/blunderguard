import '../../l10n/app_localizations.dart';

final _san = RegExp(
  r'^(?:(O-O-O)|(O-O)|([KQRBN]?)([a-h]?)([1-8]?)(x?)([a-h][1-8])(?:=([QRBN]))?)([+#]?)$',
);

/// Reads a move aloud: `Nxf3+` becomes "Knight takes on f3, check".
String moveInWords(AppLocalizations l10n, String san) {
  final match = _san.firstMatch(san);
  if (match == null) return san;
  String words;
  if (match[1] != null) {
    words = l10n.wordsLong;
  } else if (match[2] != null) {
    words = l10n.wordsShort;
  } else {
    final piece = l10n.wordsPiece(match[3]!.isEmpty ? 'pawn' : match[3]!);
    final who = switch ((match[4]!, match[5]!)) {
      ('', '') => piece,
      (final file, '') => l10n.wordsFromFile(piece, file),
      ('', final rank) => l10n.wordsFromRank(piece, rank),
      (final file, final rank) => l10n.wordsFromSquare(piece, '$file$rank'),
    };
    words = match[6]!.isEmpty
        ? l10n.wordsTo(who, match[7]!)
        : l10n.wordsTakes(who, match[7]!);
    if (match[8] case final role?) words = l10n.wordsBecomes(words, role);
  }
  return switch (match[9]) {
    '+' => l10n.wordsCheck(words),
    '#' => l10n.wordsMate(words),
    _ => words,
  };
}
