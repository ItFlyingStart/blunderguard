/// The lessons of the trainer are written in English, with a small number of
/// fixed sentences. These are the same sentences in Dutch.
library;

const _square = '[a-h][1-8]';

/// A move in normal notation.
const _move =
    r'(?:[KQRBN]?[a-h]?[1-8]?x?[a-h][1-8](?:=[QRBN])?|O-O(?:-O)?)[+#]?';

/// Moves with or without numbers.
const _line = '(?:\\d+\\.+)?$_move(?:,? (?:\\d+\\.+)?$_move)*';

const _squares = '$_square(?:, $_square)*';
const _piece =
    'candle|green frog|blue skater|red train|purple dragon|nervous egg';

String _color(String? word) => switch (word) {
  'White' => 'Wit',
  'Black' => 'Zwart',
  'white' => 'wit',
  'black' => 'zwart',
  'light' => 'licht',
  _ => 'donker',
};

/// With the article that belongs to it.
String _object(String? piece) => switch (piece) {
  'candle' => 'de kaars',
  'green frog' => 'de groene kikker',
  'blue skater' => 'de blauwe schaatser',
  'red train' => 'de rode trein',
  _ => 'de paarse draak',
};

String _actor(String? owner, String? piece) {
  final name = piece == 'nervous egg'
      ? 'zenuwachtige ei'
      : _object(piece).substring(3);
  return '${owner == 'Your' ? 'Jouw' : 'Hun'} $name';
}

String _count(String? number, String one, String many) =>
    number == '1' ? '1 $one' : '$number $many';

String _howMany(String? number) =>
    number == '1' ? 'Het is er 1.' : 'Het zijn er $number.';

final Map<RegExp, String Function(Match m)> _sentences = {
  // Questions.
  RegExp('Eyes closed\\. Is ($_square) light or dark\\?'): (m) =>
      'Ogen dicht. Is ${m[1]} licht of donker?',
  RegExp('Eyes closed\\. Are ($_square) and ($_square) the same colour\\?'): (
    m,
  ) => 'Ogen dicht. Hebben ${m[1]} en ${m[2]} dezelfde kleur?',
  RegExp(
    'A green frog sits on ($_square)\\. Name every square it can hop to\\.',
  ): (m) =>
      'Op ${m[1]} zit een groene kikker. Wijs elk veld aan waar hij heen kan '
      'springen.',
  RegExp(
    '(?:A|The) ($_piece) \\((queen|rook|bishop)\\) goes from ($_square) to '
    '($_square)\\. Which squares does it cross in between\\?',
  ): (m) {
    final piece = switch (m[2]) {
      'queen' => 'dame',
      'rook' => 'toren',
      _ => 'loper',
    };
    final name = _object(m[1]);
    return 'D${name.substring(1)} ($piece) gaat van ${m[3]} naar ${m[4]}. '
        'Over welke velden komt hij onderweg?';
  },
  RegExp(
    'The frog sits on ($_square)\\. Take it to ($_square) in as few hops as '
    'possible\\. Name every landing square\\.',
  ): (m) =>
      'De kikker zit op ${m[1]}. Breng hem in zo weinig mogelijk sprongen naar '
      '${m[2]}. Wijs elk veld aan waar hij landt.',
  RegExp(
    'The board stays frozen\\. In your head, play ($_line)\\. On which squares '
    "do (White|Black)'s men \\(pieces, pawns and king\\) stand now\\?",
  ): (m) =>
      'Het bord blijft stilstaan. Speel in je hoofd ${m[1]}. Op welke velden '
      'staan de stukken, pionnen en koning van ${_color(m[2])} nu?',
  RegExp(
    'Find every (White|Black) piece \\(not pawns, not the king\\) that no '
    'other (?:White|Black) man protects\\. There (?:is|are) (\\d+)\\.',
  ): (m) =>
      'Zoek elk stuk van ${_color(m[1])} (geen pionnen, niet de koning) dat '
      'door niets anders van ${_color(m[1])} gedekt wordt. '
      '${_howMany(m[2])}',
  RegExp('(White|Black) to move\\.'): (m) => '${_color(m[1])} is aan zet.',
  RegExp(r'Find mate in (\d+)\.'): (m) => 'Zoek mat in ${m[1]}.',
  RegExp(r'Win material in (\d+) moves\.'): (m) =>
      'Win materiaal in ${m[1]} zetten.',
  RegExp(r'Enter the whole line before the board moves\.'): (_) =>
      'Voer de hele variant in voordat het bord beweegt.',
  RegExp(r'One capture wins material safely\. Which one\?'): (_) =>
      'Eén slagzet wint veilig materiaal. Welke?',
  RegExp(r'Find every check\. There (?:is|are) (\d+)\.'): (m) =>
      'Zoek elk schaak. ${_howMany(m[1])}',
  RegExp(
    r'Three candidates are shown\. Which one is best, and what is the '
    r"opponent's best answer to each\?",
  ): (_) =>
      'Je ziet drie kandidaatzetten. Welke is de beste, en wat is steeds het '
      'beste antwoord van de tegenstander?',
  RegExp(
    r'Checkmate with two rooks\. Lawnmower: cut off one row at a time\.',
  ): (_) =>
      'Geef mat met twee torens. De grasmaaier: snijd steeds één rij af.',
  RegExp(r'Checkmate with king and (queen|rook)\.'): (m) =>
      'Geef mat met koning en ${m[1] == 'queen' ? 'dame' : 'toren'}.',
  RegExp(
    "White's candle on ($_square) runs alone\\. Can the black egg on "
    '($_square) catch it\\?',
  ): (m) =>
      'De witte kaars op ${m[1]} rent alleen. Kan het zwarte ei op ${m[2]} '
      'hem nog pakken?',
  RegExp(r'Win by promoting the pawn\.'): (_) =>
      'Win door de pion te laten promoveren.',
  RegExp(r'Only one move draws\. Find it\.'): (_) =>
      'Maar één zet houdt remise. Zoek hem.',
  RegExp(r'Win this rook ending \(Lucena type\)\.'): (_) =>
      'Win dit toreneindspel (type Lucena).',
  RegExp(r'Hold the draw \(Philidor type\)\.'): (_) =>
      'Houd remise (type Philidor).',

  // Hints.
  RegExp(r'a1 is dark\. Each single step sideways or up flips the colour\.'): (
    _,
  ) => 'a1 is donker. Bij elke stap opzij of omhoog verandert de kleur.',
  RegExp(r'Work out each colour first, then compare\.'): (_) =>
      'Bepaal eerst elke kleur en vergelijk dan.',
  RegExp(
    r'Two steps one way, one step sideways\. It always lands on the other '
    r'colour\.',
  ): (_) =>
      'Twee stappen rechtdoor, één opzij. Hij landt altijd op de andere '
      'kleur.',
  RegExp(r'Say the squares one by one, like stations on a line\.'): (_) =>
      'Noem de velden één voor één, zoals stations op een spoorlijn.',
  RegExp('It takes (\\d+) hops?\\. Work backwards from ($_square)\\.'): (m) =>
      'Het kost ${_count(m[1], 'sprong', 'sprongen')}. Werk terug vanaf '
      '${m[2]}.',
  RegExp(r'Move one ghost at a time\. Say the new square out loud\.'): (_) =>
      'Verplaats één spook tegelijk. Zeg het nieuwe veld hardop.',
  RegExp(r'Ask each piece: who is your bodyguard\?'): (_) =>
      'Vraag elk stuk: wie is jouw lijfwacht?',
  RegExp(r'Go piece by piece: which piece can touch the egg\?'): (_) =>
      'Ga stuk voor stuk na: welk stuk kan het ei raken?',
  RegExp(r'Start with checks\.'): (_) => 'Begin met schaakzetten.',
  RegExp(r'Look at captures\.'): (_) => 'Kijk naar slagzetten.',
  RegExp(r'The first move is quiet: look for a threat\.'): (_) =>
      'De eerste zet is stil: zoek een dreiging.',
  RegExp(
    r'One rook guards a row, the other one gives check on the next row\.',
  ): (_) =>
      'De ene toren bewaakt een rij, de andere geeft schaak op de volgende.',
  RegExp(
    r'Shrink the cage with the dragon, then bring your egg\. Before each '
    r'move, check the enemy egg still has a square, or it is stalemate\.',
  ): (_) =>
      'Maak de kooi kleiner met de draak en haal dan je ei erbij. Kijk voor '
      'elke zet of het andere ei nog een veld heeft, anders is het pat.',
  RegExp(r'Make the box smaller\. When you cannot, bring your king closer\.'): (
    _,
  ) => 'Maak het hok kleiner. Lukt dat niet, breng dan je koning dichterbij.',
  RegExp(
    r'Draw a square from the candle to its last row\. Can the egg step '
    r'inside it in time\?',
  ): (_) =>
      'Teken een vierkant van de kaars tot zijn laatste rij. Kan het ei er op '
      'tijd in stappen?',
  RegExp(
    r'Your king is the bodyguard: it usually walks in front of the candle\.',
  ): (_) =>
      'Je koning is de lijfwacht: hij loopt meestal voor de kaars uit.',
  RegExp(
    r'Stay in front of the candle, or face the enemy egg with one square '
    r'between you\.',
  ): (_) =>
      'Blijf voor de kaars, of ga tegenover het andere ei staan met één veld '
      'ertussen.',
  RegExp(
    r'Free your king from in front of the candle, then use the red train as '
    r'an umbrella against checks\. This is called building a bridge\.',
  ): (_) =>
      'Haal je koning voor de kaars weg en gebruik de rode trein dan als '
      'paraplu tegen schaaks. Dat heet een brug bouwen.',
  RegExp(
    r'Keep your train on the third row from your side\. When the candle steps '
    r'forward, run behind it and give checks\.',
  ): (_) =>
      'Houd je trein op de derde rij vanaf jouw kant. Stapt de kaars vooruit, '
      'ga er dan achter staan en geef schaak.',

  // Explanations.
  RegExp(
    '($_square) is (light|dark): from a1 you take (\\d+) single steps?, an '
    '(even|odd) number\\.',
  ): (m) =>
      '${m[1]} is ${_color(m[2])}: vanaf a1 zet je '
      '${_count(m[3], 'stap', 'stappen')}, een '
      '${m[4] == 'even' ? 'even' : 'oneven'} aantal.',
  RegExp('($_square) is (light|dark) and ($_square) is (light|dark)\\.'): (m) =>
      '${m[1]} is ${_color(m[2])} en ${m[3]} is ${_color(m[4])}.',
  RegExp('(\\d+) squares: ($_squares)\\.'): (m) => '${m[1]} velden: ${m[2]}.',
  RegExp('It crosses ($_squares)\\.'): (m) => 'Hij komt over ${m[1]}.',
  RegExp(
    '(\\d+) hops?, for example ($_square(?: → $_square)*)\\. Any other '
    r'\d+-hop route is also right\.',
  ): (m) =>
      '${_count(m[1], 'sprong', 'sprongen')}, bijvoorbeeld ${m[2]}. Elke '
      'andere weg met evenveel sprongen is ook goed.',
  RegExp('(White|Black) stands on ($_squares)\\.'): (m) =>
      '${_color(m[1])} staat op ${m[2]}.',
  RegExp(
    'No bodyguard: ($_squares)\\. Loose pieces are targets for forks\\.',
  ): (m) =>
      'Geen lijfwacht: ${m[1]}. Ongedekte stukken zijn een doelwit voor '
      'vorken.',
  RegExp('The checks are ($_line)\\.'): (m) => 'De schaakzetten zijn ${m[1]}.',
  RegExp('The only check is ($_line)\\.'): (m) =>
      'Het enige schaak is ${m[1]}.',
  RegExp(
    'Best play mates in (\\d+)\\. A good first move is ($_move)\\. Aim for a '
    r'win, then try to get close to \d+ moves?\.',
  ): (m) =>
      'Met het beste spel is het mat in ${m[1]}. Een goede eerste zet is '
      '${m[2]}. Probeer eerst te winnen en kom dan in de buurt van '
      '${_count(m[1], 'zet', 'zetten')}.',
  RegExp(
    r'No, it is too far away\. The candle becomes a dragon and White wins\.',
  ): (_) =>
      'Nee, het is te ver weg. De kaars wordt een draak en Wit wint.',
  RegExp(
    r'Yes, it gets inside the square in time\. The position is a draw\.',
  ): (_) =>
      'Ja, het stapt op tijd in het vierkant. De stelling is remise.',
  RegExp(
    'Only ($_move(?:(?:,| or) $_move)*) wins here\\. Every other move lets '
    r'Black draw\.',
  ): (m) =>
      'Alleen ${m[1]!.replaceAll(' or ', ' of ')} wint hier. Na elke andere '
      'zet houdt Zwart remise.',
  RegExp('Only ($_move) draws\\. Every other move loses\\.'): (m) =>
      'Alleen ${m[1]} houdt remise. Elke andere zet verliest.',
  RegExp('The engine starts with ($_move)\\.'): (m) =>
      'De computer begint met ${m[1]}.',

  // Why a move is good or bad.
  RegExp('($_move) is checkmate\\.'): (m) => '${m[1]} is schaakmat.',
  RegExp('($_move) collects the prize\\.'): (m) => '${m[1]} haalt de buit op.',
  RegExp('The reply ($_move) punishes it\\.'): (m) =>
      'Het antwoord ${m[1]} straft dat af.',
  RegExp(
    "($_move): the engine's best defence is ($_move) \\(out of (\\d+) legal "
    r'repl(?:y|ies)\)\.',
  ): (m) =>
      '${m[1]}: de beste verdediging is ${m[2]} (van de ${m[3]} mogelijke '
      'antwoorden).',
  RegExp('($_move): ($_move) is the only legal reply\\.'): (m) =>
      '${m[1]}: ${m[2]} is het enige mogelijke antwoord.',
  RegExp('After ($_line) you have (won|lost) (\\d+) points?\\.'): (m) =>
      'Na ${m[1]} heb je ${_count(m[3], 'punt', 'punten')} '
      '${m[2] == 'won' ? 'gewonnen' : 'verloren'}.',
  RegExp(r'Not a blunder, but it misses the win of (\d+) points?\.'): (m) =>
      'Geen blunder, maar je mist de winst van '
      '${_count(m[1], 'punt', 'punten')}.',
  RegExp(r'Not a blunder, but it misses the forced mate\.'): (_) =>
      'Geen blunder, maar je mist het gedwongen mat.',
  RegExp('The game stays roughly level after ($_line)\\.'): (m) =>
      'Na ${m[1]} blijft het ongeveer gelijk.',
  RegExp('You are still better after ($_line)\\.'): (m) =>
      'Na ${m[1]} sta je nog steeds beter.',
  RegExp('You are slightly worse after ($_line)\\.'): (m) =>
      'Na ${m[1]} sta je iets slechter.',
  RegExp('It walks into checkmate: ($_line)\\.'): (m) =>
      'Je loopt in schaakmat: ${m[1]}.',

  // The story.
  RegExp(
    '(Your|Their) ($_piece) (?:steps|hops|glides|thunders|swoops|wobbles) to '
    '($_square)(?: and squashes the ($_piece))?'
    '(?: and turns into a ($_piece))?\\.',
  ): (m) {
    final verb = switch (m[2]) {
      'candle' => 'stapt',
      'green frog' => 'springt',
      'blue skater' => 'glijdt',
      'red train' => 'dendert',
      'purple dragon' => 'duikt',
      _ => 'wiebelt',
    };
    return '${_actor(m[1], m[2])} $verb naar ${m[3]}'
        '${m[4] == null ? '' : ' en plet ${_object(m[4])}'}'
        '${m[5] == null ? '' : ' en verandert in ${_new(m[5])}'}.';
  },
  RegExp(r'(Your|Their) nervous egg hides behind the red train\.'): (m) =>
      '${_actor(m[1], 'nervous egg')} verstopt zich achter de rode trein.',
  RegExp(r'The egg shakes\.'): (_) => 'Het ei trilt.',
  RegExp(r'The egg cracks!'): (_) => 'Het ei breekt!',
};

String _new(String? piece) => 'een ${_object(piece).substring(3)}';

String trainerDutch(String english) => _sentences.entries.fold(
  english,
  (text, sentence) => text.replaceAllMapped(sentence.key, sentence.value),
);

/// What of [english] would stay as it is. Empty for every lesson; used by the
/// tests.
String trainerUntranslated(String english) => _sentences.keys
    .fold(english, (text, sentence) => text.replaceAll(sentence, ''))
    .trim();
