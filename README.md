# SIMKeeper — Personal Telecom Management

Offline-first **Android and iOS** app for managing the SIM cards, broadband and other telecom
connections of you, your family and anyone else you look after. It tracks who owns each
connection, who pays for it, which device it's in, when recharges expire or bills fall due, and
what it all costs. Everything stays on the phone: no account, no server, no analytics.

* **Onboarding:** a one-time introduction on first launch that ends with *About you*, which creates you as the app's owner ("Self").
* **People:** you plus family and friends. Self is unique and can't be removed; Father, Mother and Spouse can each be used once, and custom relationships that mean one of those ("Dad", "Wife"…) are refused.
* **Devices:** Android phones, iPhones, tablets, routers and hotspots with original artwork. SIM slots follow the **Dual SIM standby** rule: a device's slot count is how many SIMs it uses at once, in any mix of physical SIMs and eSIMs. Full devices and taken slots can't be chosen.
* **Connections:** mobile SIMs (physical/eSIM; voice + data, voice only, data only, IoT), broadband, fixed wireless, data and other services. One **Important** number per person (banking, ID, OTP). One filter-and-sort sheet, search and grouping.
* **Operators:** about 110 bundled providers, custom providers, and your own logo image for any of them.
* **Money:** prepaid recharges entered by **recharge date or expiry date** (the other is worked out), plan type (voice + data, voice & SMS only, data only, top-up), optional exact expiry time and **auto-renew** (the same plan is recorded again when it runs out). Broadband bills with partial payments, refunds and waivers. Recorded spending is kept apart from estimates, with per-currency totals.
* **Reminders:** local notifications 7/3/1/0 days before expiry, bill due dates and renewals, plus custom reminders.
* **SMS import:** share or paste a recharge SMS, review the parsed fields and save. The inbox is never read.
* **Timeline, documents, backup:** full history per connection, a local document vault, and JSON backup/restore with optional AES-256-GCM encryption.
* **Look:** Liquid Glass navigation, buttons and sheets, with a full Material 3 mode (*Settings → Reduce transparency*) that uses a Material 3 Expressive floating navigation bar.

Docs: [Architecture](docs/ARCHITECTURE.md) · [Database](docs/DATABASE.md) · [Feature checklist](docs/CHECKLIST.md) · [Known limitations](docs/LIMITATIONS.md) · [Test results](docs/TEST_RESULTS.md)

## Requirements

| Tool | Version used |
|---|---|
| Flutter | 3.50.1 stable (Dart 3.14.0) |
| Android | compileSdk 37, targetSdk = Flutter default, **minSdk 24 (Android 7.0)**; AGP 9.3.1, Gradle 9.5, JDK 17 |
| iOS | **iOS 15.0+** (required by `liquid_glass_widgets`), Xcode with Swift Package Manager (no CocoaPods) |

## Setup

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # regenerates app_database.g.dart (committed)
flutter run                                                 # on an Android device or iOS simulator/device
```

Regenerate artwork (optional): `python tool/generate_assets.py`, then
`dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.
The adaptive icon layers are already sized for the launcher safe zone, so `pubspec.yaml` sets
`adaptive_icon_foreground_inset: 0`.

## Tests

```bash
flutter test                                   # 144 unit + database + widget tests (host machine)
dart analyze lib test integration_test test_driver
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart --profile -d <device-id>   # end-to-end on a phone
```

See [docs/TEST_RESULTS.md](docs/TEST_RESULTS.md) for what each suite covers.

## Building

### Automated builds (GitHub Actions)

[`.github/workflows/build.yml`](.github/workflows/build.yml) analyses and tests the project, then builds:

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

### Releases (GitHub Actions)

[`.github/workflows/release.yml`](.github/workflows/release.yml) writes the release notes. It only runs when started by hand (*Actions → Release → Run workflow*) and doesn't build or attach files.

1. Bump `version:` in `pubspec.yaml` and add a `## [x.y.z] - YYYY-MM-DD` section at the top of [`CHANGELOG.md`](CHANGELOG.md). Commit and push.
2. Run **Release**. For version `x.y.z` it creates tag `vx.y.z` on the latest commit and the release **SIMKeeper vx.y.z** with:
   * the `CHANGELOG.md` section for that version,
   * the commits since the previous version,
   * GitHub's generated notes (merged pull requests, new contributors, full-changelog link).
3. Run **Build** and upload its files to the release (*Edit release → attach binaries*).

Running **Release** again for a version that already has a release (same tag) **updates** it instead of creating another: the `CHANGELOG.md` section is refreshed, only the commits added since the last run are appended under a dated *Update* heading, and the tag moves to the latest commit. Files you uploaded stay attached. Options when starting it: *draft* (new releases only) and *pre-release*.

The **Build** workflow's Android job **requires the signing secrets below**. Without them it stops with an error instead of producing debug-signed APKs, and it checks that every APK is signed with your release key.

### Release signing (Android)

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

4. **Check a signed APK** (optional): `apksigner verify --print-certs SIMKeeper-v1.0.0-arm64-v8a.apk` (in the Android SDK `build-tools`) shows your certificate, not `CN=Android Debug`.

5. **Google Play** (optional): upload the `.aab`. With *Play App Signing*, Google re-signs downloads and your keystore becomes the *upload key*.

### Local builds

```bash
flutter build apk --release --split-per-abi   # per-ABI APKs
flutter build apk --release                   # universal APK
flutter build appbundle --release             # AAB for Google Play
```
Outputs: `build/app/outputs/flutter-apk/` and `build/app/outputs/bundle/release/`.

### iOS

The workflow's IPA is built with `flutter build ios --no-codesign` and is **not signed**. iPhones only install signed apps, so to use it you can either:

* **Build signed on a Mac:** open `ios/Runner.xcworkspace` in Xcode, choose your team under *Signing & Capabilities* (bundle ID `com.arijeet.simkeeper`), then run `flutter build ipa --release` or use *Product → Archive*; or
* **Re-sign the unsigned IPA** with a signing tool and your Apple certificate and provisioning profile (for example AltStore/Sideloadly for personal devices, or `codesign` in a Mac build pipeline).

An optional Share Extension target would let users share SMS from Messages (see LIMITATIONS).

## Project layout

```
lib/app        router, shell (glass tab bar / Material 3 floating bar), theme
lib/core       database, notifications, background tasks, file storage, utilities, shared widgets
               (glass_ui adaptive components, form_kit, pickers, charts, visuals)
lib/features   onboarding, dashboard, connections, owners, devices, providers, countries,
               recharge, payments, analytics, reminders, sms_import, activity, attachments,
               backup, settings
lib/shared     enums, Riverpod providers
test/          unit/, database/, widget/, helpers/
integration_test/, test_driver/
tool/generate_assets.py
.github/workflows/   build.yml, release.yml
CHANGELOG.md
docs/
```

## Privacy

No INTERNET permission in the Android release manifest (WorkManager only adds network-*state*,
wake-lock and foreground-service permissions), Android cloud backup disabled, no SMS permissions,
no analytics or ads. Backups are files the user saves or shares themselves. Details are in the
in-app *Settings → Privacy* page and in [LIMITATIONS.md](docs/LIMITATIONS.md).
