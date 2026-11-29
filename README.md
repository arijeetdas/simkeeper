<div align="center">

<img src="docs/images/app_icon_rounded.png" alt="SIMKeeper app icon" width="128" height="128" />

# SIMKeeper

### Every SIM, broadband line and recharge for your whole family, in one private app. 📱✨

Know who owns each number, which phone it's in, when it runs out and what it all costs.
**No account. No internet. No tracking.** Everything stays on your phone.

[![Version](https://img.shields.io/badge/dynamic/yaml?url=https%3A%2F%2Fraw.githubusercontent.com%2Farijeetdas%2Fsimkeeper%2Fmain%2Fpubspec.yaml&query=%24.version&label=version&color=3D5AFE&logo=flutter&logoColor=white)](pubspec.yaml)
[![Build](https://github.com/arijeetdas/simkeeper/actions/workflows/build.yml/badge.svg)](https://github.com/arijeetdas/simkeeper/actions/workflows/build.yml)
[![Latest release](https://img.shields.io/github/v/release/arijeetdas/simkeeper?include_prereleases&label=release&color=3D5AFE)](https://github.com/arijeetdas/simkeeper/releases)
[![Downloads](https://img.shields.io/github/downloads/arijeetdas/simkeeper/total?color=00BFA5)](https://github.com/arijeetdas/simkeeper/releases)

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Android](https://img.shields.io/badge/Android-7.0%2B-3DDC84?logo=android&logoColor=white)](#-download)
[![iOS](https://img.shields.io/badge/iOS-15%2B-000000?logo=apple&logoColor=white)](#-download)

![Offline first](https://img.shields.io/badge/offline-first-00BFA5)
![No internet permission](https://img.shields.io/badge/internet%20permission-none-success)
![No tracking](https://img.shields.io/badge/tracking-none-success)
![Liquid Glass](https://img.shields.io/badge/UI-Liquid%20Glass%20%2B%20Material%203-8E63F5)

[**📥 Download**](#-download) · [**✨ Features**](#-features) · [**🔒 Privacy**](#-privacy-first) · [**🛠️ Build it**](#%EF%B8%8F-getting-started) · [**📚 Docs**](#-documentation) · [**📝 Changelog**](CHANGELOG.md)

</div>

---

## 💡 Why SIMKeeper?

A family can easily juggle a dozen numbers: your own SIMs, your parents' phones, a data SIM in the hotspot, the home fibre line. Recharges expire on different days, someone else pays for half of them, and the "which SIM is in which phone?" question never ends.

**SIMKeeper keeps all of it in one place.** It reminds you before anything runs out and shows exactly what you spend, all without sending a single byte anywhere.

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 👨‍👩‍👧 People and devices
- 👤 **You first:** a friendly onboarding sets you up as the owner.
- 👪 Family and friends, each with their numbers, spending and renewals.
- 🧭 Smart relationships: one *Father*, one *Mother*, one *Spouse*, and "Dad" can't sneak in twice.
- 📱 Android phones, iPhones, tablets, routers and hotspots, with their own artwork.
- 🔀 **Dual SIM aware:** any mix of physical SIMs and eSIMs. Full phones and taken slots can't be picked.

</td>
<td width="50%" valign="top">

### 📶 Connections
- 📲 Mobile SIMs: physical or eSIM; voice + data, **voice only**, data only, IoT.
- 🏠 Broadband, fixed wireless, data SIMs and more.
- ⭐ Favourites and one **Important** number per person (banking, ID, OTP).
- 🏷️ ~110 built-in operators, your own providers, and **your own logo** for any of them.
- 🔍 One beautiful filter-and-sort sheet, search and grouping.

</td>
</tr>
<tr>
<td valign="top">

### 💸 Recharges, bills and money
- ⚡ Add a recharge by its **recharge date or expiry date**: the other is worked out for you.
- 🔁 **Auto-renew:** the same plan is recorded again when it runs out.
- ⏰ Exact expiry time (like 23:59) when your operator gives one.
- 🧾 Broadband and postpaid bills with partial payments, refunds and waivers.
- 📊 Expenses with trends, breakdowns and upcoming costs, per currency.

</td>
<td valign="top">

### 🔔 Never miss a renewal
- ⏳ Reminders 7, 3 and 1 days before, and on the day.
- 📅 Bill due dates, plan renewals and your own custom reminders.
- 💬 **SMS import:** share or paste a recharge SMS and SIMKeeper reads the amount, validity and date.
- 🗂️ A document vault for receipts and bills.
- 💾 Encrypted backups you control.

</td>
</tr>
</table>

### 🎨 Designed to feel at home
- 🫧 **Liquid Glass** navigation, buttons and sheets.
- 🟣 **Material 3 Expressive** mode with a floating navigation bar (*Settings → Reduce transparency*).
- 🌗 Light and dark themes, Android wallpaper colours, and a themed app icon on Android 13+.
- ♿ Large-text friendly layouts and screen-reader labels.

## 🔒 Privacy first

| | |
|---|---|
| 🌐 **No internet permission** | The Android app can't go online at all. |
| 🙅 **No account, no ads, no analytics** | Nobody is watching. |
| 💬 **No SMS permission** | Messages are only read when *you* share or paste them. |
| 💾 **Your backups, your files** | Saved where you choose, optionally AES-256 encrypted. |
| ☁️ **No cloud sync** | Android cloud backup is off. Your data never leaves the device. |

## 📥 Download

Grab the latest build from **[Releases](https://github.com/arijeetdas/simkeeper/releases)**.

| ℹ️ App info | |
|---|---|
| 🏷️ **Version** | **1.0.0** |
| 🔢 **Build number** | **1** |
| 📦 **Package ID** | `com.arijeet.simkeeper` |
| 🤖 **Android** | 7.0 (API 24) or newer |
| 🍎 **iOS** | 15.0 or newer |

<sub>The version and build come from `version: 1.0.0+1` in [`pubspec.yaml`](pubspec.yaml) (`<version>+<build>`). The version badge at the top always shows the current value.</sub>

| File | Pick it if… |
|---|---|
| `SIMKeeper-v<version>-arm64-v8a.apk` | ✅ **Most people:** any modern Android phone |
| `SIMKeeper-v<version>-Universal.apk` | 🤷 You're not sure which one to pick |
| `SIMKeeper-v<version>-armeabi-v7a.apk` | 🕰️ Older 32-bit phones |
| `SIMKeeper-v<version>-x86_64.apk` | 🧪 Emulators |
| `SIMKeeper-v<version>-iOS.ipa` | 🍎 iPhone; unsigned, so sign it before installing ([how](docs/RELEASING.md#-ios)) |

> 📌 Android 7.0 or newer. On first install, allow installing from your browser or file manager when Android asks.

## 🛠️ Getting started

<details>
<summary><b>Requirements</b></summary>

| Tool | Version |
|---|---|
| Flutter | 3.50.1 stable (Dart 3.14) |
| Android | compileSdk 37, **minSdk 24 (Android 7.0)**, JDK 17 |
| iOS | **iOS 15.0+**, Xcode with Swift Package Manager |

</details>

```bash
git clone https://github.com/arijeetdas/simkeeper.git
cd simkeeper
flutter pub get
flutter run            # on an Android phone or the iOS simulator
```

🧪 **Tests:**

```bash
flutter test                                          # unit, database and widget tests
dart analyze lib test integration_test test_driver   # static analysis
```

🎨 **Artwork:** `python tool/generate_assets.py`, then `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.

📦 **Builds, signing and releases:** see **[docs/RELEASING.md](docs/RELEASING.md)**. The GitHub workflows build signed APKs, an app bundle and an iOS IPA, and write release notes from the [changelog](CHANGELOG.md).

## 🧱 Built with

<p>
  <img src="https://img.shields.io/badge/Riverpod-3-0F7FFF" alt="Riverpod" />
  <img src="https://img.shields.io/badge/go__router-18-02569B" alt="go_router" />
  <img src="https://img.shields.io/badge/Drift-SQLite-4479A1?logo=sqlite&logoColor=white" alt="Drift" />
  <img src="https://img.shields.io/badge/liquid__glass__widgets-1.22-8E63F5" alt="liquid_glass_widgets" />
  <img src="https://img.shields.io/badge/Material%203-Expressive-757575?logo=materialdesign&logoColor=white" alt="Material 3" />
  <img src="https://img.shields.io/badge/libphonenumber-offline-00BFA5" alt="phone numbers" />
</p>

<details>
<summary><b>🗺️ Project layout</b></summary>

```
lib/app        router, shell (glass tab bar / Material 3 floating bar), theme
lib/core       database, notifications, background tasks, file storage, utilities, shared widgets
lib/features   onboarding, dashboard, connections, owners, devices, providers, countries,
               recharge, payments, analytics, reminders, sms_import, activity, attachments,
               backup, settings
lib/shared     enums, Riverpod providers
test/          unit/, database/, widget/, helpers/
integration_test/, test_driver/
tool/generate_assets.py
.github/workflows/   build.yml, release.yml
```

</details>

## 📚 Documentation

| | |
|---|---|
| 🏗️ [Architecture](docs/ARCHITECTURE.md) | How the app is put together, and why |
| 🗄️ [Database](docs/DATABASE.md) | Every table, rule and migration |
| ✅ [Feature checklist](docs/CHECKLIST.md) | What's built and how it's tested |
| ⚠️ [Known limitations](docs/LIMITATIONS.md) | Platform limits and trade-offs |
| 🧪 [Test results](docs/TEST_RESULTS.md) | What was run and where |
| 📦 [Building and releasing](docs/RELEASING.md) | CI builds, APK signing, releases |
| 📝 [Changelog](CHANGELOG.md) | What's new in each version |

---

<div align="center">

Made with 💙 and Flutter · Your numbers, your phone, your business. 🔐

⭐ **If SIMKeeper helps you, star the repo!** ⭐

</div>
