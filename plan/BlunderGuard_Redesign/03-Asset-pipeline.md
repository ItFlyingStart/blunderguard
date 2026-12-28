# Local asset pipeline

## 1. Concept
Use ArtCraft or ComfyUI locally to create consistent reference sheets. Generate front, side and three-quarter views; use the same style reference for all six roles. Check rights for any models, checkpoints and assets before distribution.

## 2. Blender
- Model a shared circular base and reusable role-specific components.
- Establish a unit footprint from the existing board square; keep every base inside its square with a small margin.
- Use consistent scale, origin at base center, Z up, and applied transforms.
- Use bevels and weighted normals where appropriate; avoid geometry that only looks good in close-up.
- Separate movable parts only when needed for animation.
- Use physically based base color, roughness, metallic and normal maps.
- Export a source .blend plus a runtime .glb if supported by the selected renderer.
- Keep source meshes, textures, rig and animation clips in version control or asset storage.

## 3. Mobile budgets (initial targets, validate on device)
- Start with 2–5k triangles per visible piece; simplify further if needed.
- Start with 512px textures per atlas; test 1024px only if useful.
- Share materials and texture atlases across a set.
- Avoid real-time shadows on every piece; test baked or simple contact shadows.
- Load only selected armies and board; cache previews separately.
- Profile frame time, memory, load time and battery on representative Android devices.
These are starting targets, not guaranteed performance limits.

## 4. Preview renders
Render every army from the same three-quarter camera, with a transparent or themed backdrop. Produce a full six-role lineup, a 3-piece card thumbnail, and a board-size test image. Use consistent framing and color management.
