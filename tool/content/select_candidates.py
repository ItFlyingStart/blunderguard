"""Pick puzzle candidates from the Lichess database.

Usage: select_candidates.py lichess_db_puzzle.csv.zst candidates.csv

Needs the `zstandard` package. The same input always gives the same output.
Each topic and rating band gets more candidates than the app needs, best first,
because verify_puzzles.dart rejects some of them.
"""

import csv
import heapq
import io
import sys

import zstandard

# Topic -> Lichess themes that qualify a puzzle for it.
TOPICS = {
    "hangingPiece": ["hangingPiece"],
    "trappedPiece": ["trappedPiece"],
    "defensiveMove": ["defensiveMove"],
    "mateIn1": ["mateIn1"],
    "mateIn2": ["mateIn2"],
    "backRankMate": ["backRankMate"],
    "fork": ["fork"],
    "pin": ["pin"],
    "skewer": ["skewer"],
    "discoveredAttack": ["discoveredAttack"],
    "capturingDefender": ["capturingDefender"],
    "deflection": ["deflection"],
    "attraction": ["attraction"],
    "exposedKing": ["exposedKing"],
    "kingsideAttack": ["kingsideAttack"],
    "promotion": ["promotion"],
    "pawnEndgame": ["pawnEndgame"],
    "rookEndgame": ["rookEndgame"],
    "queenEndgame": ["queenEndgame"],
    "minorPieceEndgame": ["bishopEndgame", "knightEndgame"],
}
TOPICS_BY_THEME = {}
for topic, themes in TOPICS.items():
    for theme in themes:
        TOPICS_BY_THEME.setdefault(theme, []).append(topic)

BANDS = [(600, 900), (900, 1200), (1200, 1500), (1500, 1800),
         (1800, 2100), (2100, 2400)]
# These choose first, so that adding harder bands does not change them.
FIRST_BANDS = 4
CANDIDATES_PER_CELL = 90
# Kept while reading, so that puzzles claimed by another topic can be replaced.
POOL_PER_CELL = 900

MAX_RATING_DEVIATION = 90
MIN_POPULARITY = 90
MIN_PLAYS = 1000
MAX_PLIES = 8  # The opponent's setup move plus at most four player moves.


def main(source, target):
    pools = {(topic, band): [] for topic in TOPICS for band in range(len(BANDS))}
    total = 0
    with open(source, "rb") as raw:
        stream = zstandard.ZstdDecompressor().stream_reader(raw)
        rows = csv.reader(io.TextIOWrapper(stream, encoding="utf-8", newline=""))
        header = next(rows)
        expected = ["PuzzleId", "FEN", "Moves", "Rating", "RatingDeviation",
                    "Popularity", "NbPlays", "Themes", "GameUrl"]
        if header[: len(expected)] != expected:
            sys.exit(f"Unexpected columns: {header}")
        for row in rows:
            total += 1
            rating = int(row[3])
            if not BANDS[0][0] <= rating < BANDS[-1][1]:
                continue
            popularity, plays = int(row[5]), int(row[6])
            if (popularity < MIN_POPULARITY or plays < MIN_PLAYS
                    or int(row[4]) > MAX_RATING_DEVIATION
                    or row[2].count(" ") + 1 > MAX_PLIES):
                continue
            band = next(i for i, (_, high) in enumerate(BANDS) if rating < high)
            entry = ((popularity, plays, row[0]), row)
            for theme in row[7].split():
                for topic in TOPICS_BY_THEME.get(theme, ()):
                    pool = pools[topic, band]
                    if len(pool) < POOL_PER_CELL:
                        heapq.heappush(pool, entry)
                    elif entry > pool[0]:
                        heapq.heapreplace(pool, entry)

    # Then the scarcest cells choose first. One puzzle per game and position.
    seen = set()
    chosen = {}
    for cell in sorted(pools, key=lambda c: (c[1] >= FIRST_BANDS, len(pools[c]), c)):
        picked = chosen[cell] = []
        for _, row in sorted(pools[cell], reverse=True):
            game = row[8].split("#")[0].removesuffix("/black")
            keys = {game, row[1].split()[0]}
            if seen & keys:
                continue
            seen |= keys
            picked.append(row)
            if len(picked) == CANDIDATES_PER_CELL:
                break

    with open(target, "w", encoding="utf-8", newline="") as out:
        writer = csv.writer(out, lineterminator="\n")
        writer.writerow(["id", "topic", "band", "fen", "moves", "rating", "themes"])
        for topic in TOPICS:
            for band, (low, _) in enumerate(BANDS):
                rows = chosen[topic, band]
                print(f"{topic:18} {low:5} {len(rows)}")
                for r in rows:
                    writer.writerow([r[0], topic, low, r[1], r[2], r[3], r[7]])
    print(f"read {total} puzzles")


if __name__ == "__main__":
    main(*sys.argv[1:])
