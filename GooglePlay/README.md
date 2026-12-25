# Publishing Blunder Guard on Google Play

Everything you need, in order. Nothing here has been started, so you can stop or
wait at any point. Last changed on 25 December 2026; Google may have moved a menu or
changed a rule since then.

**What it takes**

| | |
|---|---|
| Price of the app | Free, open source, without ads or purchases |
| Your costs | US$25 once, for the Google developer account. Publishing the code on GitHub is free |
| Longest wait | A closed test of at least 14 days with at least 12 testers |
| Cannot be undone | Once the code is public, others may copy it. The app ID `com.itflyingstart.blunderguard` is fixed after the first upload |

**You** means only you can do it: it involves a password, money, your identity,
a legal declaration or publishing. **Claude** means you can ask for it, for
example: "Do step 1 of the Google Play guide".

| Step | Who |
|---|---|
| [1. Finish the app](#1-finish-the-app) | Claude |
| [2. Try it on your phone](#2-try-it-on-your-phone) | You |
| [3. Make the code public](#3-make-the-code-public) | You and Claude |
| [4. Create the signing key](#4-create-the-signing-key) | You |
| [5. Give the key to GitHub](#5-give-the-key-to-github) | You |
| [6. Create the developer account](#6-create-the-developer-account) | You |
| [7. Build the signed app](#7-build-the-signed-app) | Claude, after your yes |
| [8. Create the app in Play Console](#8-create-the-app-in-play-console) | You |
| [9. Internal test](#9-internal-test) | You |
| [10. Closed test](#10-closed-test) | You |
| [11. Publish](#11-publish) | You |

The identity check in step 6 can take a while, so you can start it early.

---

## 1. Finish the app

Ask Claude to do these:

- [ ] Add a link to the privacy policy in Settings. Google wants it in the app
      as well as in the store.
- [ ] Retake the Train screenshots in English and Dutch. They show the old
      screen.
- [ ] Run the tests on the emulator, and check GitHub's result for `main`.

## 2. Try it on your phone

So far the app has only run on an emulator.

- [ ] Ask Claude to install the release build on your phone, or do it yourself.
- [ ] Solve a puzzle, play a game, let the app review it, and make a backup.
- [ ] Use the app in Dutch for a while and note any text that sounds wrong.

This test version has a different signature from the one in Google Play. Save a
backup in the app and remove the test version before you install from Google
Play. Then restore the backup.

## 3. Make the code public

The app is free software under the GNU GPL, version 3. Everyone who gets the
app, testers included, must be able to get its source. So do this before the
first tester gets the app.

Everything in the repository becomes visible: all files, the full history, all
branches, issues and the results under **Actions**. On 25 December 2026 a search
through the files and history found no passwords, keys or personal data. The
commits now use your private GitHub address.

GitHub still keeps the old commits, with your personal email address, for anyone
who knows their number, and the old **Actions** results show those numbers. So
do not switch the present repository to public. Replace it with a new one:

- [ ] Ask Claude to check that the project folder on your computer is complete
      and up to date, and to repeat the search for private data.
- [ ] On GitHub, open the repository `blunderguard` and go to **Settings >
      General**. At the bottom, under **Danger Zone**, choose **Delete this
      repository**. This removes the old Actions results and any issues and
      secrets for good; the code stays on your computer.
- [ ] Create a new repository, also named `blunderguard`. Choose **Public** and
      leave it empty: no README, licence or .gitignore.
- [ ] Ask Claude to push the code to it.
- [ ] Open <https://github.com/ItFlyingStart/blunderguard> in a private browser
      window. The code and `docs/PRIVACY.md` must be visible without signing in.
- [ ] Check that **Issues** is on under **Settings > General > Features**. The
      privacy policy sends people there with questions.

Others may now read, change and share the code under the same licence. Only
people you invite can change your repository.

## 4. Create the signing key

The key proves that updates come from you. Keep it outside the project folder.
Run these in PowerShell:

```powershell
New-Item -ItemType Directory -Force "$HOME\blunderguard-key"
```

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$HOME\blunderguard-key\upload.jks" -alias upload -keyalg RSA -keysize 4096 -validity 10000
```

- [ ] Choose a strong password when it asks. You do not see it while you type.
- [ ] Answer the questions about your name and organisation. `Blunder Guard` is
      enough for the name, and you can skip the others with Enter. Type `yes`
      at the end, or the word it shows in your language.
- [ ] Keep `upload.jks` and the password in two safe places, such as a password
      manager and a USB stick.

Never put the key or the password in the project, an email or a chat, including
a chat with Claude.

## 5. Give the key to GitHub

GitHub builds the signed app, so it needs the key. Secrets are stored encrypted,
cannot be read back, and stay hidden in a public repository.

- [ ] Copy the key as text. This command puts it on the clipboard:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\blunderguard-key\upload.jks")) | Set-Clipboard
```

- [ ] Open the repository `blunderguard` on GitHub. Go to **Settings >
      Secrets and variables > Actions** and choose **New repository secret**.
      Add these four:

| Name | Value |
|---|---|
| `KEYSTORE_BASE64` | Paste the clipboard |
| `KEYSTORE_PASSWORD` | The password from step 4 |
| `KEY_ALIAS` | `upload` |
| `KEY_PASSWORD` | The same password again |

- [ ] Copy something else afterwards, so that the key leaves the clipboard. If
      clipboard history is on, press Windows+V and delete it there too.

Never put these values in a file in the repository: everyone can read those.

## 6. Create the developer account

- [ ] Make a separate email address for the app. Google shows a developer email
      address to everyone in the store.
- [ ] Go to <https://play.google.com/console/signup> and choose a **personal**
      account, unless you have a registered company.
- [ ] Pay the US$25 with a credit or debit card. Prepaid cards are not accepted.
- [ ] Enter your legal name and address exactly as on your identity document,
      and finish the identity check. If the details are wrong, Google does not
      refund the fee.
- [ ] Verify your phone number and email addresses.
- [ ] Install the Play Console app on your Android phone and sign in, to prove
      that you have a device.

Check in Play Console which of your details will be public before you publish.

## 7. Build the signed app

- [ ] Ask Claude to release version 1.0.0. Claude pushes the tag `v1.0.0` after
      you say yes, and GitHub then runs all tests and builds the app.
- [ ] Open **Actions** in the repository, then the finished **Release**
      run. Download `blunderguard-v1.0.0` at the bottom of the page and unzip
      it. Inside is `app-release.aab`.

This build has never run with a real key. If it fails, ask Claude to look at it.

## 8. Create the app in Play Console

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
| Phone screenshots | [screenshots](../store/en-US/screenshots) | [screenshots](../store/nl-NL/screenshots) |
| Icon | [icon-512.png](../store/icon-512.png) | The same |
| Feature graphic | [feature-graphic.png](../store/feature-graphic.png) | The same |

- [ ] Choose the category **Board** and enter the email address from step 6.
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

## 9. Internal test

A quick check with only you, or a few people you know.

- [ ] Go to **Testing > Internal testing** and create a release.
- [ ] Accept **Play App Signing**. Google then keeps the final signing key.
- [ ] Upload `app-release.aab` and enter the release notes from the end of this
      guide.
- [ ] Add your own Google address as a tester, open the link that Google gives
      you, and install the app from Google Play.
- [ ] Repeat the checks from step 2.

## 10. Closed test

New personal accounts need this before they can publish: **at least 12 testers
who stay signed up for 14 days in a row**. Someone who leaves and comes back
starts again at day one.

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

## 11. Publish

- [ ] After 14 days, choose **Apply for production access** on the dashboard and
      answer the questions about the test. Wait for Google's approval.
- [ ] Check that the tag of the version you publish, such as `v1.0.0`, is on
      GitHub. It shows exactly which source belongs to the app.
- [ ] Go to **Production**, choose the countries, create a release with the
      tested build, and send it for review.

---

## Release notes for version 1.0.0

English:

> The first version of Blunder Guard. Review your games, practise your mistakes
> and play against the computer, completely offline.

Dutch:

> De eerste versie van Blunder Guard. Bekijk je partijen, oefen je fouten en
> speel tegen de computer, volledig offline.

## Every update

1. **Claude:** raise `version` in `pubspec.yaml`, for example from `1.0.0+1` to
   `1.0.1+2`. The number after `+` must go up each time.
2. **Claude:** run all checks and merge to `main`.
3. **Claude, after your yes:** push the matching tag, such as `v1.0.1`.
4. **You:** download the build from GitHub and upload it in Play Console, first
   to internal testing and then to production.

## Google's own pages

- [Create a developer account](https://support.google.com/googleplay/android-developer/answer/6112435?hl=en)
  and [the details you need for it](https://support.google.com/googleplay/android-developer/answer/13628312?hl=en)
- [Prepare your app for review](https://support.google.com/googleplay/android-developer/answer/9859455?hl=en)
- [Testing rules for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- [Android version rules](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en).
  The app meets the rule of August 2026; it usually goes up once a year.
