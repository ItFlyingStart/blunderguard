# Acceptance and test plan
## Rules regression
Run existing tests unchanged. Add cases for legal/illegal moves, check, castling, en passant, promotion, mate, stalemate, repetition and draw handling. Compare 2D and 3D resulting positions.
## Presentation
Test every role and capture, both colors, mixed armies, special moves, undo during animation, rapid taps, restart, load, rotation, background/resume, theme changes and missing assets. Ensure square picking matches board orientation and no pieces are obscured.
## Audio
Verify per-channel volume, mute, shuffle/repeat, track persistence, audio focus, interruption/resume, looping, no duplicate playback and no audio on disabled settings.
## Performance
Proposed targets: 60 fps on a capable device, graceful 30 fps mode on lower-end hardware; measure frame times, memory, load time, battery and thermal behavior on real Android devices. Establish device-specific budgets in prototype; avoid claiming targets achieved until measured. Limit particles, draw calls, textures and simultaneous animations.
## Release gates
Offline cold start, no regressions, stable 2D fallback, asset rights inventory, no missing manifests, English/Dutch UI strings, accessibility labels and reduced motion. Test signed release build as well as debug.
