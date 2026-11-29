# Changelog

All notable changes to SIMKeeper. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/). The **Release** workflow copies the
section for the version in `pubspec.yaml` into the GitHub release notes, so
write each entry for people using the app.

<!-- Add the next version above this line as: ## [x.y.z] - YYYY-MM-DD -->

## [1.0.0] - 2026-11-29

First release.

### Added
- **Onboarding** on first launch: a short tour of the main features, ending with *About you*, which adds you as the owner of the app's connections.
- **People:** you plus family and friends, with photos, contact numbers and colours. You can't be removed; Father, Mother and Spouse can each be added once, and custom relationships that mean one of those are refused.
- **Devices:** phones, tablets, routers and hotspots with Android and iPhone artwork. SIM slots follow Dual SIM standby: a device's slots take any mix of physical SIMs and eSIMs, and full devices or taken slots can't be chosen.
- **Connections:** mobile SIMs (physical or eSIM; voice + data, voice only, data only, IoT), broadband, fixed wireless, data and other services, with one filter-and-sort sheet, search and grouping.
- **Important number:** a highlighted *Important* pill, one per person (for banking, ID and OTP services).
- **Operators:** about 110 bundled providers, your own providers, and your own logo image for any of them.
- **Recharges:** enter by recharge date or by expiry date (the other is worked out), plan type, optional exact expiry time, and **auto-renew** that records the next period of the same plan when the current one ends.
- **Bills and payments** for broadband and postpaid lines, with partial payments, refunds and waivers.
- **Reminders** before recharges expire, bills fall due and plans renew, plus custom reminders.
- **Expenses:** totals per currency, trends, breakdowns and upcoming costs; the chosen period is remembered.
- **SMS import:** share or paste a recharge SMS and review the details before saving. The inbox is never read.
- **Backup and restore** to a file, optionally encrypted with a password; a document vault for receipts and bills.
- **Design:** Liquid Glass navigation, buttons and sheets, or Material 3 with an Expressive floating navigation bar when *Reduce transparency* is on.

### Privacy
- Everything stays on the phone: no account, no internet permission, no analytics and no SMS permissions.
