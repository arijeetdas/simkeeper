# Test results

Run on 1 Dec 2026 · Flutter 3.50.1 / Dart 3.14.0 · Windows 11 host.

## Static analysis and formatting

| Check | Result |
|---|---|
| `dart format lib test integration_test test_driver` | 90 files, 0 changed |
| `dart analyze lib test integration_test test_driver` | **No issues found** |

## Automated tests (host)

`flutter test` → **163 passed, 0 failed**

| Suite | Tests | Covers |
|---|---|---|
| `test/unit` | 77 | `LocalDate` (month ends, leap years, DST-proof day counts) · expiry calculation (day-1 counting, next-day counting, 28/84/365-day plans, month clamping, manual override, unlimited/no-expiry, invalid input) · **working back from an expiry date** (round trip for days and months across a year, both counting rules) · validity coverage (latest recharge defines validity, same-day ties, queued advance recharges, gaps, unlimited) · billing schedule and bill states · status precedence · reminder planner (7/3/1/0, stable IDs, iOS cap, custom reminders) · phone numbers (parsing, E.164, formats, masking; **typing rules**: digits only, country maximum length, re-typed `+91`/`0091`/`91` and trunk `0` dropped, formatter) · SMS parser (Jio, Airtel, Vi, BSNL, T-Mobile formats and edge cases) |
| `test/database` | 61 | In-memory SQLite through the real repositories: provider seeding, custom providers · SIM creation, duplicates, owner/payer/device changes with timeline · owner and device deletion · archive and permanent delete · recharges, bills, payments, refunds, waivers, expenses · reminder sync plans · backup round trips, encryption, validation, all-or-nothing restore · **people rules** (one Self, single Father/Mother/Spouse, custom synonyms, Self can't be deleted) · **Dual SIM slots** (shared physical/eSIM slots, full devices, labels, repository refusal, moving SIMs on device delete) · **operator survives an app restart** (reopening a file database; fails with the old `INSERT OR REPLACE` seeding) · **important numbers** (one per person, replace, transfer) · **auto-renew** (catch-up periods, copied plan details, idempotent, non-renewing left alone) · custom logos in backups · plan type round trip and schema-1 backups · merging a backup's Self |
| `test/widget` | 25 | Full app on an in-memory DB with glass off (Material mode, floating navigation bar): welcome guide and tabs · dashboard from the DB · Filter and sort (apply only on Apply) · adding a SIM · duplicate number · recording a recharge · editing a recharge keeps its saved date in the calendar · **entering a recharge by expiry date** (+ remembered mode) · adding yourself from People · *add your details first* guard · Father only once / Self never offered / "Papa" refused · device artwork · Expenses period remembered · theme setting · **onboarding** (no overflow at 320×568, 360×640, 412×915 and landscape with 1.3× text; first run creates Self and opens Home) |

## Full data and backup check (`test/database/full_data_backup_test.dart`)

A seed fills **every** backed-up table: people (two with photos), devices, custom and bundled operators (two custom logos, one hidden operator), five connections of every kind (one archived), recharges of every validity kind (auto-renew, exact time, voice-only, SMS-imported), bills (paid, partly paid, waived), payments and a refund, custom reminder offsets, custom reminders, attachments on a connection, recharge, bill and payment, and plan presets.

| Check | Result |
|---|---|
| Every table has rows; 8 media files (2 photos, 2 logos, 4 attachments) | ✅ |
| Close and reopen the database file (launch-time operator re-seeding): all rows identical, logo on a bundled operator kept, hidden operator still hidden, no connection loses its operator | ✅ |
| Upgrade from a **schema 1** database file to schema 4: no rows lost, new columns get their defaults, the primary owner becomes Self, the upgraded database works | ✅ |
| Backup **with media** → restore on a new phone: every table identical row by row, all 8 files byte-identical, no warnings | ✅ |
| Backup **without media** → restore: every table identical, no files written, attachments reported as missing; restoring a backup with media later adds the 8 files and no duplicate records | ✅ |
| **Password-protected** backup with media: wrong password refused, right one restores everything identically | ✅ |
| Restoring the same backup twice adds nothing | ✅ |

The SMS import log is deliberately not backed up (it only holds message hashes for duplicate detection).

## On-device (vivo I2221, Android 16 / API 36, arm64)

| What | How | Result |
|---|---|---|
| Glass tab bar on Android | Profile build; screenshots of the bar at rest on every tab and a burst of frames while switching Home → Settings | ✅ solid selector, no smear or duplicated tab (after turning the native lens off) |
| Filter and sort sheet | Screenshot of the redesigned sheet | ✅ (top spacing and gesture-bar overlap then fixed) |
| Mobile SIM form | Dial-code prefix in the phone field; typed `+919876543210` → `9876543210`; extra digits refused at 10 | ✅ |
| Earlier integration run | Added a person and a SIM, recorded a recharge, parsed a pasted SMS | ✅ up to the SIM-choice step (the phone backgrounded the app on later runs) |

Not yet re-checked on the phone after the latest changes: neutral tab selector colour, still page underneath during transitions, Dual SIM slot UI, important pill, recharge date modes and auto-renew, onboarding button bar, new app icon. The phone was disconnected.

Bugs found on the device and fixed include: the tab bar's lens glitch (and a squeezed-copy bug in the package's simple masking mode, now avoided), the Filter sheet's Apply button under the gesture bar, the operator being cleared on every launch, and onboarding overflows.

## How to rerun

```bash
flutter test                                    # 163 host tests
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart --profile -d <device-id>
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screens_tour_test.dart --profile -d <device-id>   # screenshots → docs/screenshots/
```
Keep the phone unlocked during integration runs.

## Not tested here
* iOS on a device (no macOS/Xcode on this machine; the CI workflow builds an unsigned IPA).
* The GitHub workflow itself (written and validated as YAML; it runs once pushed to GitHub with the signing secrets set).
* Real notification delivery over days, reboots, and OEM background restrictions.
* Android share-sheet / text-selection import from a messaging app.

## Release builds

Release artifacts are now produced by the GitHub workflow (`.github/workflows/build.yml`), signed with the release key from repository secrets. The last local release build (earlier on 29 Nov 2026, before the latest changes) was signed with the debug key and must not be published. Rebuild through the workflow, or locally with `android/key.properties`.

Release manifest (checked earlier with `aapt2 dump`): package `com.arijeet.simkeeper` 1.0.0 (1), minSdk 24, targetSdk 36, compileSdk 37. Permissions: POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, plus WAKE_LOCK, FOREGROUND_SERVICE(_SHORT_SERVICE) and ACCESS_NETWORK_STATE from AndroidX WorkManager. **No INTERNET and no SMS permissions.**
