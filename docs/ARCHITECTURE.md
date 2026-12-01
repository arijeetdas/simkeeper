# SIMKeeper architecture

Flutter app for **Android and iOS only**. Feature-first layout; each feature separates
`data/` (repositories over Drift), `domain/` (pure Dart rules, unit-tested) and
`presentation/` (screens and widgets).

```
lib/
  main.dart                 bootstrap: shaders, DB, prefs, notifications, WorkManager, ProviderScope
  app/                      app.dart (MaterialApp.router + themes), router.dart, shell/, theme/
  core/
    database/               Drift tables, AppDatabase (schema 3, migrations, provider seeding)
    notifications/          NotificationService (OS wrapper), ReminderSync (DB → plan → OS)
    services/               Android background task, share-intent channel
    file_storage/           app-private file vault (attachments, owner photos, provider logos)
    utilities/              LocalDate, Money, phone utils (+ PhoneInputFormatter), formatters, ids
    widgets/                glass_ui (glass / Material adaptive controls and sheets), form_kit,
                            pickers, charts, visuals, common
  features/
    onboarding/ dashboard/ connections/ owners/ devices/ providers/ countries/
    recharge/ payments/ analytics/ reminders/ sms_import/ activity/
    attachments/ backup/ settings/
  shared/
    models/enums.dart       all persisted enums
    providers/providers.dart  Riverpod wiring
android/app/src/main/kotlin/…/MainActivity.kt   share / PROCESS_TEXT channel
tool/generate_assets.py     reproducible artwork (SVG + PNG, app icon layers)
.github/workflows/        build.yml (analyse, test, signed Android builds, unsigned iOS IPA),
                          release.yml (release notes from CHANGELOG.md + commits)
```

## Key decisions

| Area | Decision | Why |
|---|---|---|
| Material | `package:material_ui` (Flutter 3.50 split Material out; `flutter/material.dart` is deprecated and a *separate* type copy) | Riverpod 3, go_router 18 and dynamic_color already use material_ui; mixing would give incompatible `Theme` types |
| State | Riverpod 3 without codegen. `connectionRowsProvider` streams every relevant table; `ConnectionViewBuilder` derives statuses in pure Dart | Household data is small; reloading on change is simple and correct |
| Read model | `ConnectionView` (connection + details + owner/payer/device/provider + recharges/bills/payments + derived coverage, status, deadlines, estimate) | One place computes status, so lists, dashboard, reminders and tests agree |
| Dates | `LocalDate` with UTC-midnight arithmetic; expiry = **last valid day inclusive**; `ExpiryCalculator.compute` and its inverse `startFor` (recharge date from an expiry date) | No DST / time-zone off-by-one; month-end clamping; both entry modes agree (tested over a year of dates) |
| Validity | The most recent started recharge defines current validity; future-dated ones queue after it | Matches what the user just recorded (the toast, notification and screen agree) |
| Status | Stored `service_status` (user) vs derived recharge/billing status | An expired recharge never implies deactivation |
| First run | `/welcome` onboarding behind a router redirect on `settings.onboardingComplete`; the last page creates the Self owner | Every connection needs an owner; the app's user is that owner by default |
| People rules | `RelationshipRules` (pure) + `OwnerRepository` enforcement: one Self, single Father/Mother/Spouse, custom synonyms refused | Rules hold whatever screen or backup writes the data |
| SIM slots | `DeviceSlots` (pure): Dual SIM standby, physical and eSIM share the device's slots; used by pickers, forms and `ConnectionRepository` checks (`SimSlotException`) | Full devices and taken slots can't be chosen or saved |
| Important number | One per owner, enforced in `ConnectionRepository` (`ImportantNumberException`, explicit replace) | Banking, ID and OTP services use a single number |
| Auto-renew | `RechargeRepository.applyAutoRenewals` adds real recharge rows for expired auto-renewing plans when the app opens or resumes | Spending and history stay accurate; no hidden projections |
| Reminders | `ReminderPlanner` (pure) → stable FNV-1a IDs → `NotificationService.sync` cancels obsolete IDs and reschedules the rest | Idempotent: re-running never duplicates; any change re-plans everything |
| Sync triggers | Debounced listener on table updates and settings, app resume, after restore, Android WorkManager every 12 h, plugin boot receiver | Covers edits, time passing, reboots and time-zone changes |
| Glass | `liquid_glass_widgets`: `GlassScaffold` + `GlassTabBar.bottom`, header buttons, menus, dialogs, sheets, toasts, date picker. Content cards and forms are opaque Material 3 | Follows the package's "glass is a platter" guidance; keeps data readable |
| Glass on Android | The tab bar's native lens is off on Android and the selector gets a neutral frosted tint; the page underneath a full-screen route stays still during transitions | The lens shader smeared the selection on some Android GPUs; the default transition slid the bar away and back |
| Material mode | `useGlass()` is false when *Reduce transparency* or OS high-contrast is on. Every helper then renders Material 3: an **Expressive floating navigation bar** (selected tab = pill with icon and label), M3 dialogs, bottom sheets, list items and switches | Accessibility, and devices where shaders misbehave |
| Sheets | Shared adaptive parts (`SheetOptionRow`, `SheetSwitchRow`, `GlassWideButton`, top/bottom insets) used by Filter and sort and the Expenses period sheet | One design that is correct in both glass and Material |
| Forms | `form_kit` (`FormPage`, `FormSection`, `ChipChoice`, `MoreDetails`, `ToggleRow`, `ResultBanner`): essentials first, optional fields folded away | Simpler, consistent add/edit screens |
| Phone numbers | `phone_numbers_parser` (bundled libphonenumber metadata): validate, E.164, formats, masking; `PhoneInputFormatter` keeps digits only, caps the national length and drops a re-typed country code or trunk 0. Operator never inferred | Number portability; clean input |
| Providers | Bundled catalogue upserted in place on every launch; users can add providers and their own logo image | Catalogue updates ship with the app without touching user data |
| SMS | Rule-based offline parser with per-operator rules and per-field confidence; Android receives text via ACTION_SEND / PROCESS_TEXT (no SMS permission); iOS uses paste | Privacy and platform policy |
| Backup | `.simk` files (`kBackupExtension`; older `.json` backups are refused): versioned JSON content (schema 4) of all tables + settings (+ optional files incl. photos and logos); optional AES-256-GCM with a PBKDF2-HMAC-SHA256 key (150k iterations, background isolate); restore = validate → parse all (defaults for older columns) → one transaction (merge or replace) → write files → re-plan reminders | All-or-nothing; duplicates and single-entry people handled; never uploaded |
| Files | Copied into the app documents dir; DB stores *relative* paths | iOS container paths change between installs/restores |
| Expenses screen | Period, custom range, currency, grouping and filters are saved in preferences | The page reopens the way it was left |

## Dependencies

| Package | Version | Use |
|---|---|---|
| material_ui | ^1.11.1 | Material 3 widgets |
| liquid_glass_widgets | ^1.22.0 | Liquid Glass surfaces (iOS 15+ minimum comes from this) |
| dynamic_color | ^2.1.0 | Android 12+ wallpaper colours |
| flutter_svg | ^2.5.1 | bundled device / provider artwork |
| flutter_riverpod | ^3.5.0 | state |
| go_router | ^18.1.4 | navigation (StatefulShellRoute, 5 tabs, onboarding redirect) |
| drift / drift_flutter | ^2.35.4 / ^0.3.1 | SQLite, migrations, streams (sqlite bundled through the `sqlite3` package) |
| shared_preferences | ^2.5.6 | settings |
| flutter_local_notifications | ^23.0.4 | local reminders (needs compileSdk 37 and core-library desugaring) |
| timezone, flutter_timezone | ^0.11.2, ^5.1.1 | zoned scheduling |
| workmanager | ^0.10.10 | Android periodic re-plan |
| phone_numbers_parser | ^9.2.3 | libphonenumber metadata (validation, lengths, prefixes) |
| intl, uuid, crypto, cryptography | | formatting, IDs, SHA-256, AES-GCM/PBKDF2 |
| url_launcher, file_picker, share_plus, package_info_plus, path_provider, path | | dialer, open/save files and images, share sheet, version |
| dev: drift_dev, build_runner, flutter_lints, flutter_launcher_icons, flutter_native_splash, integration_test | | |

None of these packages contacts a server. The release Android manifest has no INTERNET permission.

## Navigation

`/welcome` (onboarding) until it is completed, then five tabs (Home, Connections, People, Devices, Settings) in a `StatefulShellRoute.indexedStack`. Every create, edit and detail screen is a full-screen route on the root navigator (see `lib/app/router.dart`). Notification taps (`connection:<id>`) and shared SMS text are routed by `AppShell`, which also runs auto-renew on launch and resume.

## Continuous integration

Both workflows run only when started by hand.

* `.github/workflows/build.yml`: analyse and test, then in parallel a signed Android build (universal + per-ABI APKs and an AAB, renamed `SIMKeeper-v<version>-<type>`, signature checked) and an unsigned iOS IPA, attached to the run as artifacts. Signing setup is in [RELEASING.md](RELEASING.md).
* `.github/workflows/release.yml`: creates or updates the release `v<version>` titled *SIMKeeper v<version>* from the version's `CHANGELOG.md` section, the commits since the previous version and GitHub's generated notes. Running it again for the same version appends only the new commits and moves the tag. Builds are attached by hand.
