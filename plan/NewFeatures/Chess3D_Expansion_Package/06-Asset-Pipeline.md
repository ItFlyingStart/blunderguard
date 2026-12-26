# Asset production
## Blender
1. Establish a board unit and coordinate convention; use square centers, consistent pivot at base, and shared scale.
2. Model one simple board and six role silhouettes. Create two side material variants.
3. Rig characters with consistent animation names: idle, select, move, attack, defend, defeat, victory, promote.
4. Bake clips; test root motion or in-place convention. Prefer in-place clips with renderer-controlled travel.
5. Export GLB with only required meshes, materials, textures and clips. Validate in target renderer.
6. Make LODs, texture atlases and low-quality material variants. Profile before choosing budgets.
## ComfyUI / ArtCraft
Generate original concept sheets, environment mood boards, texture references and thumbnails. Use consistent orthographic views and neutral backgrounds. AI images are references, not automatically usable rigged 3D assets. Build or generate geometry separately and inspect topology and rights.
### Example concept prompt
Original stylized 3D mobile chess game miniature, [role], [army], readable distinctive silhouette, full body on circular chess base, orthographic three-quarter view, neutral gray studio background, soft lighting, restrained material detail, no text, no logo, no collage.
### Environment prompt
Original stylized 3D chess diorama, [environment], clear 8 by 8 board, unobstructed playable squares, peripheral scenery only, three-quarter camera, mobile game art direction, no text, no pieces, no logos.
## Audio production
Generate or source original/licensed tracks and effects; use local YuE2 for music experiments if desired. Trim and normalize, listen for artifacts, loop cleanly, record provenance and license. Never overwrite source assets; keep editable project files separate from exported assets.
## Proposed folders
assets/chess3d/boards/<id>/; armies/<id>/; audio/music/; audio/sfx/; audio/ambience/; previews/; manifests/. Keep source .blend, prompts and project files outside shipped assets.
