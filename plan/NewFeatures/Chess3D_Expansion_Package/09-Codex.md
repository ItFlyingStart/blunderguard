# Codex implementation brief
You are working in an existing Flutter Android chess game. Read this package and inspect the repository first. Do not create a replacement app or change chess rules unnecessarily.
## Task 1: discovery
Report current architecture, state management, engine, move events, assets, storage and tests. Identify integration points and risks. Preserve existing behavior.
## Task 2: prototype
Implement a renderer abstraction and one simple 3D board with six role models, two color variants, square picking and camera controls. Evaluate renderer compatibility and profile on Android. Retain 2D fallback. Use placeholder assets until approved.
## Task 3: animation
Connect committed move events to movement and capture clips. Support castling, en passant, promotion, cancellation, undo and replay. Reconcile from authoritative state.
## Task 4: customization
Add local theme manifests and settings screens for board, white/black army, animation speed, camera and quality. Persist selections and handle missing assets.
## Task 5: audio
Implement separate music, SFX and ambience channels, track selection, shuffle/repeat, volume, audio focus and lifecycle. Use placeholder licensed or original assets with provenance.
## Task 6: assets
Integrate one winter board and two themed armies; validate GLB clips and previews. Expand catalogs only after performance and UX acceptance.
## Task 7: validation
Run tests, analyze, build Android, profile release mode on device. Report changed files, commands, results, unresolved issues and manual steps. Never claim unexecuted tests passed.
Work in small commits; do not overwrite existing user assets or settings. Ask before destructive changes or adding paid services. Follow repository conventions.
