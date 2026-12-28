# Acceptance checklist

## Art
- [ ] Six roles recognizable at normal phone board size.
- [ ] King and queen distinguishable in grayscale.
- [ ] White and black clearly distinguishable on all supported boards.
- [ ] All bases fit their squares; no overlap or occlusion.
- [ ] Thumbnail previews match the actual selected assets.
- [ ] Consistent scale, lighting and materials across each army.

## Function
- [ ] Existing game rules and saved games remain intact.
- [ ] Theme selections persist locally and can be reset.
- [ ] White and black army selections work independently.
- [ ] Castling, promotion and en passant render correctly.
- [ ] Undo, restart and navigation cancel animations safely.
- [ ] Fast mode and reduced motion work.
- [ ] Missing assets fall back to classic pieces.

## Performance
- [ ] Profile on at least one lower-end and one current Android device.
- [ ] Test full board, captures and rapid undo.
- [ ] Measure frame time, peak memory and loading time.
- [ ] No unnecessary asset loading or repeated material creation.
- [ ] Check thermal behavior during a full game.

## Delivery order
1. Classic fallback and renderer abstraction.
2. Robot pilot, six roles, two sides, selection preview.
3. Move/capture animation and sound controls.
4. Imperial China pilot to validate organic modeling.
5. Expand remaining themes after performance and usability review.
