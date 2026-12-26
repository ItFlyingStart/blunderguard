# Integration architecture
## Discovery
Inspect repository, Flutter/Dart versions, state management, chess rules, engine integration, move history, persistence, platform targets and tests. Record findings before changes. Do not assume package names or rewrite the rules.
## Boundaries
Existing game controller remains authoritative. Renderer receives immutable position snapshots and committed move events; input returns square selections or move requests to the controller. Only the controller validates and commits moves.
Presentation interfaces (illustrative, adapt to repo):
- ChessSceneRenderer: loadTheme, setPosition, animateMove, cancelAnimations, dispose.
- ChessMoveEvent: id, from, to, pieceId, capturedPieceId, captureSquare, rookMove, promotion, resultingPosition.
- AudioService: playCue, setMusicTrack, setVolumes, pause, resume, dispose.
- ThemeRepository: list, validate, load, cache.
- Settings: boardId, whiteArmyId, blackArmyId, musicId, sfxVolume, musicVolume, animationMode, cameraMode.
## Event lifecycle
Validate move -> commit once -> emit event -> animate -> reconcile with authoritative snapshot. Queue events in order; lock board input during animation or safely queue; AI may calculate independently. Undo, restart, load, backgrounding and theme change cancel in-flight animation and snap to current state. Never let animation determine legality. Deduplicate events by ID. Handle castling, en passant, promotion and checkmate.
## Rendering options
Prototype a maintained Flutter 3D renderer (e.g. Flutter Scene or Thermion) against current Flutter/Android versions. Verify GLB skeletal clips, material support, picking, lighting, lifecycle, licensing and device performance. If inadequate, evaluate native Android rendering via a platform integration; keep Flutter UI and a renderer adapter. Do not commit to a package before testing. Fallback: existing 2D board or lightweight 2.5D pre-rendered assets.
## Persistence
Version settings and manifests; use existing local storage where possible. Defaults must work offline. Missing assets fall back to standard pieces and board. No network required.
