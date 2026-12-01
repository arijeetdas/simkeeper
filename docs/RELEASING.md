# 📦 Building, signing and releasing SIMKeeper

How the Android and iOS builds are made, how APKs are signed, and how a GitHub release is published.
Back to the [README](../README.md).

**Quick version:**
1. Bump `version:` in `pubspec.yaml` (`<version>+<build>`) and add a section to `CHANGELOG.md`, then push.
2. Run **Actions → Release** to create or update the release notes.
3. Run **Actions → Build** and attach its files to the release.

## 🤖 Automated builds (GitHub Actions)

[`.github/workflows/build.yml`](../.github/workflows/build.yml) analyses and tests the project, then builds:

| File | What it is |
|---|---|
| `SIMKeeper-v<version>-Universal.apk` | signed APK for every CPU type |
| `SIMKeeper-v<version>-arm64-v8a.apk` | signed APK for 64-bit ARM phones, which is nearly every current phone (smaller download) |
| `SIMKeeper-v<version>-armeabi-v7a.apk` | signed APK for older 32-bit phones |
| `SIMKeeper-v<version>-x86_64.apk` | signed APK for emulators and x86 devices |
| `SIMKeeper-v<version>-PlayStore.aab` | signed app bundle for Google Play |
| `SIMKeeper-v<version>-iOS.ipa` | **unsigned** iOS app; must be signed before installing |
| `SHA256SUMS-android.txt`, `SHA256SUMS-ios.txt` | checksums |

`<version>` comes from `version:` in `pubspec.yaml` (the part before `+`).

* **Run it:** GitHub → *Actions* → *Build* → *Run workflow*. It only runs when started by hand. The files are attached to the run as two artifacts (Android and iOS); download them and add them to the release.

## 🚀 Releases (GitHub Actions)

[`.github/workflows/release.yml`](../.github/workflows/release.yml) writes the release notes using [`.github/scripts/release_notes.sh`](../.github/scripts/release_notes.sh). It only runs when started by hand (*Actions → Release → Run workflow*) and doesn't build or attach files.

1. Bump `version:` in `pubspec.yaml` and add a `## [x.y.z] - YYYY-MM-DD` section at the top of [`CHANGELOG.md`](../CHANGELOG.md). Commit and push.
2. Run **Release**. For version `x.y.z` it creates tag `vx.y.z` on the latest commit and the release **SIMKeeper vx.y.z**.
3. Run **Build** and upload its files to the release (*Edit release → attach binaries*). The file names must match the downloads table in the notes, as **Build** names them.

The notes are laid out as:

| Section | Content |
|---|---|
| 🎉 Header | App icon, tagline, version, build number and date |
| ✨ What's new | The `CHANGELOG.md` section for that version (its `###` headings become `####`) |
| 📥 Downloads | Table of every file (`SIMKeeper-vx.y.z-arm64-v8a.apk`, `-Universal.apk`, `-armeabi-v7a.apk`, `-x86_64.apk`, `-PlayStore.aab`, `-iOS.ipa`, checksums) with what each one is for |
| 📲 How to install · 📋 Requirements | Android and iOS install steps; Android 7.0+, iOS 15+, no internet needed |
| 🔐 Verify your download | Collapsible checksum commands |
| 🛠️ Changes | Commits since the previous version (collapsible) and GitHub's generated notes (pull requests, new contributors, full-changelog link) |
| 💙 A note from the developer | Note from Arijeet Das: star the repo, report issues, share the app |

To add a **☕ Support development** link to the developer note, set a repository variable `SUPPORT_URL` (*Settings → Secrets and variables → Actions → Variables*) to your donation page. Without it the line is left out.

Running **Release** again for a version that already has a release (same tag) **updates** it instead of creating another. Every section is rebuilt (so CHANGELOG fixes and wording changes show up) except **🛠️ Changes**, which keeps what it had and gets only the commits added since the last run, under a dated *🔄 Update* heading with a compare link. The tag moves to the latest commit. Files you uploaded stay attached. Options when starting it: *draft* (new releases only) and *pre-release*.

The **Build** workflow's Android job **requires the signing secrets described below**. Without them it stops with an error instead of producing debug-signed APKs, and it checks that every APK is signed with your release key.

## 🔐 Release signing (Android)

Do steps 1–2 once and keep the keystore and passwords safe: Android only accepts updates signed with the **same key**. If the key is lost, users must uninstall the old version to install a new one.

1. **Create a keystore** (needs a JDK; `keytool` ships with it):
   ```bash
   keytool -genkeypair -v -keystore simkeeper-release.jks -storetype JKS \
     -keyalg RSA -keysize 4096 -validity 10000 -alias simkeeper
   ```
   It asks for a keystore password, your name/organisation and a key password. Store the `.jks` file and both passwords somewhere safe, outside the repository (a password manager is ideal).

2. **For local builds**, create `android/key.properties` (already in `.gitignore`):
   ```properties
   storeFile=/absolute/path/to/simkeeper-release.jks
   storePassword=<keystore password>
   keyAlias=simkeeper
   keyPassword=<key password>
   ```
   On Windows use forward slashes, e.g. `storeFile=C:/keys/simkeeper-release.jks`. Without this file, local release builds fall back to the **debug key**: fine for testing, never for publishing.

3. **For GitHub Actions**, base64-encode the keystore:
   ```bash
   base64 -w 0 simkeeper-release.jks > keystore.b64          # Linux
   base64 -i simkeeper-release.jks -o keystore.b64           # macOS
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("simkeeper-release.jks")) | Out-File -Encoding ascii keystore.b64   # Windows PowerShell
   ```
   Then in the repository go to *Settings → Secrets and variables → Actions → New repository secret* and add:

   | Secret | Value |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | the contents of `keystore.b64` |
   | `ANDROID_KEYSTORE_PASSWORD` | keystore password |
   | `ANDROID_KEY_ALIAS` | `simkeeper` (or the alias you chose) |
   | `ANDROID_KEY_PASSWORD` | key password |

   Delete `keystore.b64` afterwards. The workflow writes the keystore and `key.properties` only for the build and removes them when it finishes.

4. **Check a signed APK** (optional): `apksigner verify --print-certs SIMKeeper-v<version>-arm64-v8a.apk` (in the Android SDK `build-tools`) shows your certificate, not `CN=Android Debug`.

5. **Google Play** (optional): upload the `.aab`. With *Play App Signing*, Google re-signs downloads and your keystore becomes the *upload key*.

## 💻 Local builds

```bash
flutter build apk --release --split-per-abi   # per-ABI APKs
flutter build apk --release                   # universal APK
flutter build appbundle --release             # AAB for Google Play
```
Outputs: `build/app/outputs/flutter-apk/` and `build/app/outputs/bundle/release/`.

## 🍎 iOS

The workflow's IPA is built with `flutter build ios --no-codesign` and is **not signed**. iPhones only install signed apps, so to use it you can either:

* **Build signed on a Mac:** open `ios/Runner.xcworkspace` in Xcode, choose your team under *Signing & Capabilities* (bundle ID `com.arijeet.simkeeper`), then run `flutter build ipa --release` or use *Product → Archive*; or
* **Re-sign the unsigned IPA** with a signing tool and your Apple certificate and provisioning profile (for example AltStore/Sideloadly for personal devices, or `codesign` in a Mac build pipeline).

An optional Share Extension target would let users share SMS from Messages (see [LIMITATIONS.md](LIMITATIONS.md)).
