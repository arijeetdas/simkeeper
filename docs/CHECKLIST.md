# Feature checklist (master specification)

Legend: ✅ implemented · 🧪 covered by automated tests · 📱 checked on an Android device or emulator · ⚠️ partial or platform-limited (see [LIMITATIONS.md](LIMITATIONS.md))

## Foundation
| Item | Status |
|---|---|
| Flutter 3.50.1 / Dart 3.14, Android + iOS only (no web/desktop folders) | ✅ |
| Material 3 (`material_ui`), light/dark/system theme, accent colours, Android 12+ dynamic colour | ✅ 🧪 |
| Liquid Glass: tab bar, header buttons, menus, dialogs, sheets, toasts, date picker; content stays opaque | ✅ 📱 |
| Android tab bar: native lens off (GPU glitch), neutral selector tint; page underneath stays still during transitions | ✅ 📱 (tab bar checked on a vivo I2221) |
| Reduce-transparency setting + OS high-contrast → Material 3 fallbacks, incl. an Expressive floating navigation bar (selected tab = icon + label pill) | ✅ 🧪 (widget tests run in this mode) |
| Adaptive sheet parts (option rows, switches, buttons) designed for both glass and Material | ✅ |
| Onboarding: one-time, four illustrated feature pages, *About you* creates Self; fits small screens and large text | ✅ 🧪 |
| Riverpod, GoRouter (5 tabs + full-screen routes), Drift/SQLite, SharedPreferences | ✅ 🧪 |
| App icon (adaptive + themed monochrome with cut-out details, iOS), splash (light/dark, Android 12) | ✅ |
| Original device artwork (redesigned Android phone and iPhone), other phone, tablet, router, hotspot, broadband/fiber | ✅ 🧪 (semantics labels) |
| Simplified add/edit forms (shared form kit: essentials first, optional fields under *More details*) | ✅ 🧪 |

## People, devices, connections
| Item | Status |
|---|---|
| Owners: Self/Father/…/Other + custom relationship, local photo, contact, notes, colour | ✅ 🧪 |
| One Self (created in onboarding, primary, can't be removed); single Father/Mother/Spouse; custom synonyms ("Dad", "Wife"…) refused | ✅ 🧪 |
| A connection needs an owner; adding one asks you to add your details first if missing | ✅ 🧪 |
| Owner detail: connections owned and paid for, spending, upcoming renewals/payments | ✅ |
| Payer separate from owner (connection payer + per-recharge/payment payer) | ✅ 🧪 |
| Owner deletion → reassign or explicit unassign; logged in timeline | ✅ 🧪 |
| Devices: Android/Apple/other phones, tablets, routers, hotspots, dongles; SIM-slot overview | ✅ 🧪 |
| Dual SIM standby: slot count = SIMs at once, any mix of physical and eSIM; full devices and taken slots can't be chosen or saved; free slots named "Physical SIM 2" / "eSIM 2" | ✅ 🧪 |
| Device deletion → move (respecting free slots) or unassign; history kept | ✅ 🧪 |
| Unified Connection model + SIM / line / billing detail tables | ✅ 🧪 |
| Kinds: mobile SIM, broadband, fixed wireless, data connection, other | ✅ 🧪 |
| SIM types (nano/micro/standard/eSIM/other) × usage (voice+data/voice only/data-only/IoT/other) | ✅ 🧪 |
| Registration date, ICCID suffix, favourite, category, colour, notes | ✅ |
| Important number: filled "Important" pill; one per person, with an explicit replace | ✅ 🧪 |
| Phone input: digits only, country's maximum length, re-typed country code / trunk 0 dropped; dial-code prefix in the field | ✅ 🧪 📱 |
| E.164 storage, national/international display, copy (3 formats), dialer, validation, *unverified* numbers allowed | ✅ 🧪 |
| Operator never inferred from the number (chosen by the user) | ✅ |
| Duplicate number detection (DB UNIQUE + form message with "Open") | ✅ 🧪 |
| Service status (active/suspended/deactivated/pending/unknown) separate from recharge status | ✅ 🧪 |
| Number portability notes + "record port" (provider change logged) | ✅ 🧪 |
| Archive (soft delete) / restore; permanent delete only from archive, explicit, no FK cascade of money | ✅ 🧪 |
| Exclude connection from expense summaries | ✅ 🧪 |

## Lists and filters
| Item | Status |
|---|---|
| Category tabs: All, SIMs, Broadband, Fixed wireless, Data, Other | ✅ 🧪 |
| SIM tabs: All, Active, Expiring, Expired recharge, Suspended, Deactivated, Unknown | ✅ 🧪 |
| Broadband tabs: All, Active, Due soon, Overdue, Inactive | ✅ |
| One Filter and sort sheet: categories on the left, options on the right, Reset at the top, Apply at the bottom; changes apply only on Apply | ✅ 🧪 |
| Filters: country, owner, device, operator, SIM type, slot, favourite, service status, recharge status | ✅ 🧪 |
| Search (name, number digits, owner, account, address…), sort (deadline/name/provider/recent), group (owner/device/country/provider) | ✅ |

## Catalogues
| Item | Status |
|---|---|
| ~190 countries offline, flags, calling codes from libphonenumber metadata, India first | ✅ 🧪 |
| ~110 providers (India first; US, UK, CA, AU, EU, Middle East, South/East Asia, Africa, LatAm), mobile + broadband ISPs | ✅ 🧪 |
| Bundled badges (monograms, not trademarked logos), generic fallback icons, no remote assets | ✅ |
| Custom providers (also from the operator picker); archive (hide) bundled ones | ✅ 🧪 |
| Your own logo image for any provider, kept in backups | ✅ 🧪 |
| Operator kept across app restarts (provider seeding is an in-place upsert) | ✅ 🧪 |

## Money
| Item | Status |
|---|---|
| Recharges: amount/currency, date, days/months/specific date/unlimited/no-expiry, computed expiry + manual override, plan and benefits, txn ref, payer, source | ✅ 🧪 |
| Expiry rules explicit and tested (recharge day counts as day 1, configurable; month-end clamp; leap years; DST-proof) | ✅ 🧪 |
| Enter by recharge date **or** expiry date (the other is worked out); optional "remember how I enter recharges" setting | ✅ 🧪 |
| Plan type (voice + data, voice & SMS only, data only, top-up) | ✅ 🧪 |
| Optional exact expiry time; optional auto-renew (next period recorded automatically) | ✅ 🧪 |
| Latest recharge defines current validity (screen, toast and notification agree) | ✅ 🧪 |
| Advance (queued) recharges chain validity; history never overwritten | ✅ 🧪 |
| Duplicate recharge / payment warnings (date+amount or reference) | ✅ 🧪 |
| Broadband billing plan: amount estimate, monthly/2-monthly/quarterly/half-yearly/annual/custom, bill lead days, due date, renewal, auto-pay | ✅ 🧪 |
| Bills: period, bill date, due date, waived; derived paid/partial/pending/overdue; recording a bill advances the next due date | ✅ 🧪 |
| Payments and refunds, linked to a bill or not; partial payments | ✅ 🧪 |
| Expense rules: recharges + payments − refunds; waived = 0; no double counting; per-currency, never converted | ✅ 🧪 |

## Dashboard and analytics
| Item | Status |
|---|---|
| Stats: connections, SIMs, broadband, fixed wireless, other, people, devices, active, expiring, expired recharges, payments due, overdue bills | ✅ 🧪 |
| Financial: recorded (range), estimated monthly and annual, this month, SIM vs broadband, by payer/owner/provider/country | ✅ |
| Date ranges: this month, 3 months, 12 months, this year; custom range and all time on the Expenses screen; the choice is remembered | ✅ 🧪 |
| Home: minimal, responsive; equal-size *At a glance* tiles; welcome steps tick off as you complete them | ✅ 🧪 |
| Unified upcoming timeline (expiry, bill due, renewal, custom reminders) | ✅ 🧪 |
| Quick actions (SIM, broadband, recharge, payment, person, device, other, SMS) | ✅ |
| Charts: monthly trend (with table view), status split, type/provider/country/owner distributions | ✅ |
| Recent activity feed + full activity screen | ✅ |

## Reminders
| Item | Status |
|---|---|
| Default 7/3/1/0 days; custom offsets and time; per-connection enable; repeat daily after expiry/overdue | ✅ 🧪 |
| Expiry, bill due, plan renewal and custom (one-off/monthly/yearly) reminders | ✅ 🧪 |
| Stable IDs, obsolete cancelled, no duplicates; re-plan on any change, resume, restore | ✅ 🧪 |
| Android 13+ permission prompt, optional exact alarms with inexact fallback, reboot receiver, WorkManager refresh | ✅ 📱 (WorkManager worker ran: `Worker result SUCCESS`) |
| iOS authorization, 64-pending cap handled (soonest 60) | ✅ ⚠️ not run on an iPhone |
| Masked numbers on the lock screen (setting), confirmation notifications, test notification | ✅ 🧪 |

## SMS import
| Item | Status |
|---|---|
| Android Share and text-selection "SIMKeeper" (no SMS permission) | ✅ (native code compiled into the APK) |
| Paste (Android + iOS); iOS never reads messages | ✅ |
| Offline parser: amount, dates (dd/mm vs mm/dd per operator), validity, expiry, operator, benefits, txn, masked/full number hints, confidence per field, warnings | ✅ 🧪 |
| Candidate SIM ranking, explicit choice, review form, never overwrites | ✅ 🧪 (integration test) |
| Duplicate SMS detection (hash), message text not retained, feature can be disabled | ✅ 🧪 |

## Files and backup
| Item | Status |
|---|---|
| Document vault: attach to connection/recharge/bill/payment, view images, open/share others, rename, delete, missing-file handling | ✅ 🧪 |
| Backup to a `.simk` file (all tables + settings + optional files), save or share; `.json` backups from earlier builds are no longer accepted | ✅ 🧪 |
| Validation (format, schema version, rows, unsafe paths), all-or-nothing restore, merge/replace, duplicate handling, relationship repair | ✅ 🧪 |
| Password protection: AES-256-GCM + PBKDF2-HMAC-SHA256 (150k), wrong password/tamper detected | ✅ 🧪 |
| Reminders rebuilt after restore | ✅ |

## Privacy
| Item | Status |
|---|---|
| No account, server, analytics or ads; no INTERNET permission in release; Android cloud backup disabled | ✅ |
| Privacy screen, clear SMS log, erase all data | ✅ |

## Release
| Item | Status |
|---|---|
| GitHub Actions *Build* (manual): analyse + test, signed universal and per-ABI APKs and AAB named `SIMKeeper-v<version>-<type>`, unsigned `SIMKeeper-v<version>-iOS.ipa` | ✅ (written; not yet run on GitHub) |
| GitHub Actions *Release* (manual): tag `v<version>`, title *SIMKeeper v<version>*, notes from `CHANGELOG.md` + commits + GitHub's generated notes; reruns for the same version append only new commits | ✅ (logic dry-run locally; not yet run on GitHub) |
| Signed with a release key | ✅ in CI via repository secrets (required; signature checked). Local builds use `android/key.properties`, else the debug key |
| iOS archive / IPA | ⚠️ unsigned IPA from CI; signing needs an Apple certificate (see [RELEASING.md](RELEASING.md#-ios)) |
| Physical device testing | ⚠️ Android: vivo I2221 / Android 16, partial (see TEST_RESULTS). iPhone: not done |
| Home-screen widget | not implemented (optional in the spec) |
