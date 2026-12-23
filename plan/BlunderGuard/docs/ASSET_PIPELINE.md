# BlunderGuard asset production

## Local tools
ArtCraft, Blender and ComfyUI are available locally for creating game graphics. Use the existing local installations; do not assume paths, versions or automated access. ArtCraft: concept exploration and visual direction. Blender: consistent 3D chess pieces, lighting, renders and animation. ComfyUI: concept art, textures and promotional illustrations.

## Art direction
Midnight navy #091522, panel #142638, gold #E6B64E, emerald #43C6AD, light wood #EAD5B1, dark wood #926744. Elegant, readable, restrained. Shield + knight emblem.

## Asset list
- App icon: shield/knight silhouette, 1024 square master, export Android adaptive foreground and background separately.
- Chess pieces: 12 transparent square PNGs, consistent orthographic camera, light and dark sets, 512 px masters. Use vector or high-contrast 2D pieces for small boards.
- Board: two seamless square textures, 512 px each; coordinates rendered by Flutter, not baked in.
- Achievements: shield, knight, rook and crown badges, transparent 512 px.
- Backgrounds: 16:9 hero and portrait crop; keep text out of generated artwork.
- UI: native Flutter widgets for text, buttons, boards and charts. Never use generated board art as a playable position.

## Workflow
1. ArtCraft: explore shield/knight silhouettes and palette; select one visual language.
2. Blender: model or import pieces, set a fixed orthographic camera, consistent lighting and transparent background; render each piece individually.
3. ComfyUI: generate decorative backgrounds and achievement concepts; keep workflow JSON, model identifiers, seed and prompt with each output.
4. Review at 48 px and on a real Android screen; check contrast, alignment, recognisability and transparency.
5. Export optimised PNG/WebP assets; retain editable .blend files and workflow JSON outside the app bundle.
6. Integrate approved assets in Flutter assets/ and declare them in pubspec.yaml.

## Suggested prompts
Icon: minimal premium chess knight silhouette inside a protective shield, brushed gold on midnight navy, crisp geometric edges, no text, centered, mobile app icon.
Badge: elegant gold rook achievement medallion, dark navy enamel, restrained emerald accent, isolated, transparent background, no lettering.
Background: premium chess coaching interface backdrop, dark navy studio, subtle warm gold rim light, elegant wooden chess pieces, negative space, no text, no board diagram.

## Rights and distribution
Free distribution does not automatically remove license obligations. Keep a simple asset register with source, model/asset license, attribution and permitted redistribution. Check licenses of downloaded models, textures, fonts and dependencies, especially Stockfish and any bundled chess data. Prefer original or clearly redistributable assets.

## Deliverables
Store masters in design/source/, exports in assets/, and record provenance in design/ASSET_REGISTER.md. Concept screens are not a guarantee of implemented features.
