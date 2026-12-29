"""Independent check of every lesson file. Usage: pip install chess; python validate_lessons.py lessons"""
import chess, json, sys, collections, os
folder = sys.argv[1] if len(sys.argv) > 1 else "lessons"
index = json.load(open(os.path.join(folder, "index.json"), encoding="utf8"))
errors, ids, keys, count = [], set(), set(), collections.Counter()
MODES = {"choice", "squares", "route", "moves", "line", "play"}

def replay(board, ucis):
    for u in ucis:
        m = chess.Move.from_uci(u)
        assert m in board.legal_moves, f"illegal move {u}"
        board.push(m)
    return board

def material(b, c):
    v = {1: 1, 2: 3, 3: 3, 4: 5, 5: 9, 6: 0}
    return sum(v[p.piece_type] * (1 if p.color == c else -1) for p in b.piece_map().values())

def check(x):
    a, t = x["answer"], x["type"]
    assert x["id"] not in ids, "duplicate id"; ids.add(x["id"])
    key = (t, x.get("fen"), x["prompt"]); assert key not in keys, "duplicate lesson"; keys.add(key)
    assert a["mode"] in MODES
    b = chess.Board(x["fen"]) if x.get("fen") else None
    if b and x.get("side"):
        assert b.is_valid(), "invalid position"
        assert ("white" if b.turn else "black") == x["side"]
    if a["mode"] == "line":
        e = replay(b.copy(), a["uci"])
        assert len(a["uci"]) % 2 == 1 and a["uci"][-1] in a["finalAccept"]
        if "mate in" in x["prompt"]:
            assert e.is_checkmate(), "no mate at the end"
            pre = replay(b.copy(), a["uci"][:-1])
            mates = set()
            for m in pre.legal_moves:
                pre.push(m)
                if pre.is_checkmate(): mates.add(m.uci())
                pre.pop()
            assert mates == set(a["finalAccept"]), "missing a mating move"
        else: assert material(e, b.turn) - material(b, b.turn) >= 2, "no material won"
    if a["mode"] == "choice": assert set(a["accept"]) <= set(x["choices"])
    if t == "compare":
        assert sorted(c["colour"] for c in x["candidates"]) == ["green", "red", "yellow"]
        assert {c["move"] for c in x["candidates"]} == set(x["choices"]) and len(x["choices"]) == 3
    for c in x.get("candidates", []): assert chess.Move.from_uci(c["move"]) in b.legal_moves
    if t == "find-checks": assert {m.uci() for m in b.legal_moves if b.gives_check(m)} == set(a["accept"])
    if t == "loose-pieces":
        side = "White piece" in x["prompt"]
        assert {chess.square_name(s) for s, p in b.piece_map().items() if p.color == side and p.piece_type not in (1, 6) and not b.attackers(side, s)} == set(a["accept"])
    if t == "track-pieces":
        e = replay(b.copy(), x["hiddenMoves"]); assert e.fen() == x["finalFen"]
        side = "do White's" in x["prompt"]
        assert {chess.square_name(s) for s, p in e.piece_map().items() if p.color == side} == set(a["accept"])
    if a["mode"] == "route":
        p = [chess.parse_square(s) for s in a["example"]]
        assert len(p) == a["hops"] + 1 and all(chess.square_knight_distance(i, j) == 1 for i, j in zip(p, p[1:]))
        assert chess.square_knight_distance(p[0], p[-1]) == a["hops"]
    if a["mode"] == "play":
        e = replay(b.copy(), a["sampleLine"]); assert a["sampleLine"][0] in a["firstMoves"]
        if t in ("two-rooks", "king-queen", "king-rook"): assert e.is_checkmate()

for s in index["stages"]:
    lessons = json.load(open(os.path.join(folder, s["file"]), encoding="utf8"))
    assert len(lessons) == s["count"]
    for x in lessons:
        count[s["stage"]] += 1
        try: check(x)
        except Exception as ex: errors.append((x["id"], x["type"], str(ex) or repr(ex)))
print(dict(count), "total", sum(count.values()), "| errors:", len(errors))
for e in errors[:20]: print(e)
sys.exit(bool(errors))
