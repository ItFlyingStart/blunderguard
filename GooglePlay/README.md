# Publishing Blunder Guard on Google Play

What is left to do, in order. It works the same way as for Cloudsit: you already
have the developer account, and you sign the app on your own computer. Last
changed on 30 December 2026; follow Play Console where it says something else.

**You** means only you can do it: it involves a password, a legal declaration or
publishing. The rest you can ask Claude for.

| Step | Who |
|---|---|
| [1. Try it on your phone](#1-try-it-on-your-phone) | You |
| [2. Make the code public](#2-make-the-code-public) | You and Claude |
| [3. Create the signing key](#3-create-the-signing-key) | You |
| [4. Build the signed app](#4-build-the-signed-app) | You |
| [5. Create the app in Play Console](#5-create-the-app-in-play-console) | You |
| [6. Internal test](#6-internal-test) | You |
| [7. Closed test, if Google asks for it](#7-closed-test-if-google-asks-for-it) | You |
| [8. Publish](#8-publish) | You |

## Already done

- App ID `com.itflyingstart.blunderguard`. It is fixed after the first upload.
- Version `1.0.0+1`, for Android 7 and later, made for Android 16 (API 36).
- Privacy policy: in the app under **Settings > Privacy**, and in
  [docs/PRIVACY.md](../docs/PRIVACY.md) for the store link.
- Store texts, release notes, pictures, icon and feature graphic in English and
  Dutch: the folder [store](../store).
- The licence, and the origin of everything in the app:
  [docs/ASSETS.md](../docs/ASSETS.md).

---

## 1. Try it on your phone

So far the app has only run on an emulator.

- [ ] Connect your phone and install the app:

```powershell
flutter run --release
```

- [ ] Solve a puzzle, do ten lessons of the calculation trainer, play a game on
      the 3D board, let the app review it, and make a backup.
- [ ] Use the app in Dutch for a while and note any text that sounds wrong.

This version has a different signature from the one in Google Play. Save a backup
in the app and remove it before you install from Google Play, then restore the
backup.

## 2. Make the code public

The app is free software under the GNU GPL, version 3. Everyone who gets the
app, testers included, must be able to get its source. So do this before the
first tester gets the app. Once it is public, others may copy it.

On 30 December 2026 a search through the files and history found no passwords,
keys or personal data. Your public contact address, the same one as for
Cloudsit, is in the privacy policy.

GitHub still keeps old commits with your personal email address, for anyone who
knows their number, and the old **Actions** results show those numbers. So do not
switch the present repository to public. Replace it with a new one:

- [ ] Ask Claude to check that the project folder on your computer is complete
      and up to date.
- [ ] On GitHub, open the repository `blunderguard` and go to **Settings >
      General**. At the bottom, under **Danger Zone**, choose **Delete this
      repository**. The code stays on your computer.
- [ ] Create a new repository, also named `blunderguard`. Choose **Public** and
      leave it empty: no README, licence or .gitignore.
- [ ] Ask Claude to push the code to it.
- [ ] Open the [privacy policy](https://github.com/ItFlyingStart/blunderguard/blob/main/docs/PRIVACY.md)
      in a private browser window. It must be visible without signing in.

## 3. Create the signing key

Blunder Guard gets a key of its own, next to the one of Cloudsit. Run this in
your own terminal. It asks for a password and your name:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\keys"
```

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\keys\blunderguard-upload.jks" -keyalg RSA -keysize 4096 -validity 10000 -alias upload
```

- [ ] Copy the example file, then open the copy in a text editor and fill in your
      user name and the password, twice:

```powershell
Copy-Item android\key.properties.example android\key.properties
```

- [ ] Save the `.jks` file and the password in a second safe place, such as your
      password manager.

Git ignores both files. Never share them, also not in a chat with Claude.

## 4. Build the signed app

- [ ] Ask Claude to run all checks first.
- [ ] Build the bundle:

```powershell
flutter build appbundle --release
```

- [ ] Check who signed it. "Owner" must show your name, not "Android Debug":

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
```

Upload `build\app\outputs\bundle\release\app-release.aab`.

## 5. Create the app in Play Console

- [ ] Choose **Create app** and fill in:

| Question | Answer |
|---|---|
| App name | Blunder Guard: Chess Coach |
| Default language | English (United States) |
| App or game | Game |
| Free or paid | Free. A free app can never become a paid app |

- [ ] Fill in the store listing in English, then add Dutch as a translation:

| Field | English | Dutch |
|---|---|---|
| App name | [title.txt](../store/en-US/title.txt) | [title.txt](../store/nl-NL/title.txt) |
| Short description | [short_description.txt](../store/en-US/short_description.txt) | [short_description.txt](../store/nl-NL/short_description.txt) |
| Full description | [full_description.txt](../store/en-US/full_description.txt) | [full_description.txt](../store/nl-NL/full_description.txt) |
| Phone screenshots, in order | [screenshots](../store/en-US/screenshots) | [screenshots](../store/nl-NL/screenshots) |
| Icon | [icon-512.png](../store/icon-512.png) | The same |
| Feature graphic | [feature-graphic.png](../store/feature-graphic.png) | The same |

- [ ] Choose the category **Board** and enter your public contact address.
- [ ] Fill in the forms on the **App content** page. These are suggestions:
      you are the one who declares them, so check each answer.

| Form | Suggested answer |
|---|---|
| Privacy policy | `https://github.com/ItFlyingStart/blunderguard/blob/main/docs/PRIVACY.md` |
| Ads | No |
| App access | Everything is available without signing in |
| Content rating | Board game. No violence, chat, purchases, gambling or location |
| Target audience | 13 and over. Younger groups fall under the Families policy |
| Data safety | The app does not collect or share user data |
| News, health, financial or government app | No |

If Google asks something that is not in this table, ask Claude what the app
does before you answer.

## 6. Internal test

- [ ] Go to **Test and release > Testing > Internal testing** and create a
      release. Accept **Play App Signing** and upload the `.aab` file.
- [ ] Release notes: [English](../store/en-US/release_notes.txt) and
      [Dutch](../store/nl-NL/release_notes.txt).
- [ ] Add your own Google address as a tester, open the test link on your phone,
      and install the app from Google Play.
- [ ] Repeat the checks from step 1.

## 7. Closed test, if Google asks for it

Personal accounts made after 13 November 2023 must test with **at least 12
people for 14 days in a row**. Google's page does not say whether that holds
again for a second app. The **Dashboard** of the new app shows it: if you can
create a release under **Production**, skip this step. If you see **Apply for
production**, do this first. The testers of Cloudsit can help again.

- [ ] Ask about 15 people with an Android phone and a Google account, so that a
      few can drop out.
- [ ] Go to **Testing > Closed testing**, create a release with the same build,
      choose the countries your testers live in, and add their addresses.
- [ ] Send the release to Google for review.
- [ ] Send your testers the link. You can use this message:

> Hi! I made a chess app called Blunder Guard and need testers before Google
> lets me publish it. Could you open this link on your Android phone, tap
> "Become a tester" and install the app? Please keep it installed for at least
> two weeks, use it a few times, and tell me what you like and what goes wrong.
> It is free, has no ads and works offline. Link: …

- [ ] Write down what testers say and what you changed. Google asks about it.
- [ ] Give problems to Claude to fix. Upload the fixed build to the same test.

- [ ] After 14 days, choose **Apply for production** on the dashboard and answer
      the questions about the test. The answer usually takes up to 7 days.

## 8. Publish

- [ ] Go to **Production**, choose the countries, create a release with the
      tested build, and send it for review.
- [ ] Ask Claude to put the tag `v1.0.0` on GitHub, so that everyone can see
      which source belongs to the app.

---

## Every update

1. **Claude:** raise `version` in `pubspec.yaml`, for example from `1.0.0+1` to
   `1.0.1+2`. The number after `+` must go up with each upload.
2. **Claude:** run all checks and push. After a change on the screen, make new
   pictures with `tool/release/store_pictures.py`.
3. **You:** build and upload it as in step 4, first to internal testing and then
   to production.
4. **Claude, after your yes:** push the matching tag, such as `v1.0.1`.

## Google's own pages

- [Prepare your app for review](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
- [Testing rules for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Android version rules](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en).
  The app meets the rule of August 2026; it usually goes up once a year.
