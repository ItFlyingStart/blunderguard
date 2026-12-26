# Animation specification
| Clip | Target | Behavior |
|---|---|---|
| idle | looping | subtle breathing or mechanical motion |
| select | 0.2-0.4 s | highlight, optional pose |
| move | 0.5-1.0 s | travel between square centers |
| attack | 0.6-1.2 s | stylized non-graphic strike or magic |
| defend | 0.3-0.6 s | optional reaction |
| defeat | 0.5-0.9 s | dissolve or retreat |
| promote | 0.8-1.5 s | swap model and effect |
| victory | 1.5-2.5 s | optional endgame |
## Role behavior
Pawn walks; knight arcs over occupied squares; bishop glides diagonally; rook slides heavily; queen moves elegantly; king moves deliberately. Legal movement is determined only by the chess engine.
## Capture timeline
Highlight attacker and target -> optional camera focus -> attack/reaction -> remove captured visual -> settle on destination -> restore camera. For en passant remove the piece at captureSquare; for castling animate both pieces; for promotion replace the pawn after landing. No gore.
## Modes
Off (instant), Fast (short), Standard, Cinematic (optional camera). Timed games default to off/fast and never pause the chess clock for presentation. Allow skip and reduced motion. Undo/restart/load cancel all clips and reconcile state. Avoid camera cuts in competitive mode.
