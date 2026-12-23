# BlunderGuard
Offline-first Android chess coaching prototype. Learn • Remember • Win.

## Start
1. Install Flutter stable and Android Studio / Android SDK: https://docs.flutter.dev/get-started/install
2. From this folder run `flutter create --platforms=android --project-name blunderguard .` to generate Android platform files (review any changes).
3. Run `flutter pub get`, then `flutter run` on an Android device or emulator.
4. Run `flutter test` for the included unit tests.

## Included
- Flutter source: dashboard, puzzle trainer, memory review, lesson library and progress.
- Interactive board, two curated mate-in-one exercises, local progress and basic spaced repetition.
- Design concept montage and individual screen mockups.
- Product requirements, architecture, implementation roadmap, data model and test plan in docs/.

## Scope and limitations
This is a starter prototype, not a finished production chess engine. It does not yet include Stockfish, full game play, PGN import, automatic blunder analysis, or a full puzzle catalogue. The board supports selecting and moving pieces for authored puzzles; it validates moves with the chess package. The authored answer is the training target; other legal moves are not accepted as solutions. No backend or account is required. UI copy is English; Dutch localisation is planned. Flutter SDK was not available in the package-generation environment, so build and device tests must be run locally.

The legacy montage retains the former ChessMind name for reference. New BlunderGuard screen mockups are in design/. Concept images are illustrative, not exact screenshots of the implementation. Chess positions in the app are defined by FEN, not by the concept art.

## Sources
- Flutter: https://flutter.dev/
- Chess rules library: https://pub.dev/packages/chess
- Preferences: https://pub.dev/packages/shared_preferences
- Stockfish: https://stockfishchess.org/
- Lichess puzzle data: https://database.lichess.org/#puzzles
- Flutter internationalisation: https://docs.flutter.dev/ui/accessibility-and-internationalization/internationalization

## Additional documentation
- `docs/PRODUCT_AND_ARCHITECTURE.md`: product scope, architecture, milestones and acceptance tests.
- `design/`: concept montage and individual illustrative screen designs.
- `test/training_test.dart`: scheduler and authored puzzle tests (run locally).

## Branding and asset production
See `docs/ASSET_PIPELINE.md` for local ArtCraft, Blender and ComfyUI workflows.
The new screen concepts are illustrative, not runtime screenshots. The original concept montage is retained as historical reference and may show the former name.
