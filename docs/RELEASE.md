# Releasing Blunder Guard

Steps marked **You** need the owner: they involve passwords, money, identity,
legal declarations or publishing.

## Once

1. **You:** make the repository public before anyone outside gets a build. The
   GPL requires the source of every distributed build to be available.
2. **You:** create the upload key and keep it, with its passwords, in two safe
   places. `keytool` asks for the passwords; do not put them in a command.

   ```
   keytool -genkeypair -v -keystore upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
   ```

3. **You:** in GitHub, open Settings > Environments, create `release`, add
   yourself as required reviewer, and add these secrets:
   `KEYSTORE_BASE64` (the key file as base64), `KEYSTORE_PASSWORD`, `KEY_ALIAS`
   (`upload`) and `KEY_PASSWORD`.
4. **You:** create the Google Play developer account and the app, and accept
   Play App Signing. The app ID `com.itflyingstart.blunderguard` can never be
   changed after the first upload.

## Every release

1. Raise `version` in `pubspec.yaml`. The number after `+` must go up each time.
2. Merge to `main`, then push the matching tag, such as `v1.0.0`.
3. **You:** approve the run. Download the bundle from the finished run and upload
   it: first to internal testing, then closed testing, then production.

Personal developer accounts created after 13 November 2023 need a closed test
with at least 12 testers for 14 days in a row before production.

## Store listing

Texts are in `store/en-US` and `store/nl-NL`, the icon is `store/icon-512.png`,
the banner is `store/feature-graphic.png`,
and the screenshots are in the same language folders.

- Category: Games > Board. Tags: chess, puzzle.
- Privacy policy: the public address of `docs/PRIVACY.md`.

## Suggested form answers

Check these yourself: you are the one who declares them.

| Form | Answer |
|---|---|
| Data safety: does the app collect or share user data? | No |
| Ads | No |
| App access | Everything is available without signing in |
| Content rating | Board game; no violence, chat, purchases, gambling or location |
| Target audience | 13 and over (younger groups add the Families policy) |
| News, health, financial or government app | No |
