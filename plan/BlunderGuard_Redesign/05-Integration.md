# Flutter integration and animation

## Architecture
Keep the existing chess rules engine authoritative. The renderer consumes board state and legal moves; animations must never decide legality.

Suggested components:
- ThemeCatalog: theme IDs, display names, preview assets and availability.
- PieceAssetResolver: maps theme, side and role to asset path.
- BoardRenderer: draws board and pieces, highlights selection and legal destinations.
- AnimationCoordinator: queues move/capture events and exposes cancellation.
- ThemePreferences: persists selected board and armies locally.
- AssetCache: loads selected assets, disposes unused resources.

Use a 3D renderer only after checking Flutter/Android compatibility and performance. Alternative: pre-rendered 2D sprites from Blender with short animation sequences; simpler and often lighter, but no free camera rotation.

## Asset naming
assets/chess/themes/robots/white/king.glb
assets/chess/themes/robots/black/king.glb
assets/chess/themes/robots/preview.webp
assets/chess/themes/robots/manifest.json

## Manifest example
```json
{
  "id": "robots",
  "displayName": "Robots",
  "roles": ["king", "queen", "bishop", "knight", "rook", "pawn"],
  "sides": ["white", "black"],
  "preview": "preview.webp",
  "animationClips": ["idle", "move", "capture", "celebrate"]
}
```

## Animation timing (design targets)
- Select: subtle lift or glow, 100–180 ms.
- Move: short glide or themed motion, 250–450 ms.
- Capture: 500–900 ms, optional; allow instant mode.
- Check: brief king highlight; avoid distracting repeated effects.
- Checkmate: optional 1–2 second celebration, skippable.
- Respect reduced motion, sound mute and fast-play settings.

## Capture sequence
1. Engine validates move and emits an immutable event with source, target, captured piece and special-move flags.
2. Renderer animates the moving piece and capture.
3. Commit or reconcile with the engine's resulting board state.
4. Release input lock; cancel and redraw immediately on undo, restart, navigation or theme change.
Ensure castling, en passant and promotion use engine events; do not infer them from visual positions alone. Prevent duplicate moves while an animation is active.

## Sound
Provide separate UI, movement, capture and victory channels. Keep effects short, with volume and mute controls. Theme music is optional and should never mask feedback.
