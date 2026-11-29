# Known platform limitations

## Notifications
* **Android may delay reminders.** By default SIMKeeper uses inexact, Doze-friendly alarms. Users can turn on *Settings → Notifications → Precise reminder timing*, which requests the `SCHEDULE_EXACT_ALARM` permission (denied by default on Android 14+). `USE_EXACT_ALARM` is deliberately not used because Google Play restricts it to alarm and calendar apps.
* **Some manufacturers kill background work** (Xiaomi, Huawei, vivo, some Samsung and Oppo builds). Scheduled alarms usually survive, but the 12-hourly WorkManager refresh may not run. Users may need to allow SIMKeeper to run in the background. See dontkillmyapp.com.
* **Reboots:** handled by the notification plugin's boot receiver (Android). After an app update, alarms are restored on `MY_PACKAGE_REPLACED`.
* **iOS keeps at most 64 pending notifications per app.** SIMKeeper schedules the soonest 60 and tops them up whenever the app is opened or resumed. iOS has no reliable periodic background execution, so a user who doesn't open the app for months may eventually miss the furthest-out reminders.
* **Exact expiry time** (e.g. 18:56) is shown on screen but reminders still go out at the connection's reminder time on the reminder days.
* Delivery is never guaranteed to the minute on either platform, and the app says so in its settings.

## Recharges
* **Auto-renew runs when the app is opened or brought back**, not in the background. If the app isn't opened for a while, the missed periods are all added (one per period) the next time it is.
* Auto-renew assumes the same price and validity every time. If the operator changes the plan, edit the latest recharge or turn auto-renew off.
* Entering a recharge by its **expiry date** needs a validity in days or months; for a specific date or unlimited validity, enter the recharge date instead.

## SMS
* **Android:** SIMKeeper does **not** request `READ_SMS`/`RECEIVE_SMS`. Google Play only allows these for default SMS apps and a few exceptions. Text arrives only when the user shares it or uses the text-selection "SIMKeeper" action.
* **iOS:** third-party apps cannot read Messages. Users copy the SMS and paste it into *Import SMS*. Receiving text through the iOS Share sheet would need a **Share Extension** target, which must be added and signed in Xcode. The Flutter side (`ShareIntentService`) is ready if an extension is added later.
* The parser is rule-based. It handles common formats from Jio, Airtel, Vi, BSNL, MTNL and the US/UK/CA/AU carriers, flags uncertain fields and never saves without review. New formats can be added in `lib/features/sms_import/domain/operator_sms_rules.dart`.

## iOS build
* Development happened on **Windows with no Xcode**. The GitHub workflow builds an **unsigned** IPA on macOS, but the app has not been run on an iPhone. The iOS project is configured: bundle ID `com.arijeet.simkeeper`, deployment target iOS 15.0 (required by `liquid_glass_widgets`), app icons, launch screen, notification delegate, photo-library usage string. Swift Package Manager is used, so there is no Podfile.
* The unsigned IPA cannot be installed as is; it must be signed with an Apple certificate and provisioning profile (see [RELEASING.md](RELEASING.md#-ios)).
* WorkManager is not registered on iOS (no BGTaskScheduler identifiers are configured). iOS relies on schedules made while the app is open.
* iOS device backups (iCloud/Finder) include app data according to the user's iOS settings; SIMKeeper itself never uploads anything.

## Liquid Glass and Material
* `liquid_glass_widgets` renders best on Impeller (Metal on iOS, Vulkan on Android). Older Android devices fall back to OpenGLES Impeller, where some effects are simplified. Users can switch to Material 3 surfaces with *Reduce transparency*, which the app also follows when the OS high-contrast setting is on.
* On Android the tab bar's "native lens" effect is turned off, because its shader smeared and duplicated the selected tab on some GPUs (seen on a vivo I2221). The selector is the regular glass pill with a neutral tint. iOS keeps the lens.
* Widget tests run with glass turned off (the headless test VM has no GPU shaders). Glass rendering was checked on the physical Android phone.

## Data and money
* **No currency conversion.** Totals are shown per currency (e.g. "₹1,200 + $15"); charts show one currency at a time.
* The **estimated monthly cost** is a projection from plan prices or the last recharge, not recorded spending, and is labelled that way.
* Expiry assumes the recharge day counts as day 1 (Indian operators). This can be switched in Settings, and every recharge can override its expiry.
* Bundled operator **badges** are monograms drawn for the app, not official trademarks. Users can pick the real logo from an image on their phone (stored locally, included in backups); SIMKeeper never downloads logos.
* Devices can be set to at most **3 SIMs at once** (the slot model has SIM 1–3).

## Build environment notes (development machine)
* `android/gradle.properties` sets `kotlin.incremental=false` because the project (D:) and the pub cache (C:) are on different drives, which breaks Kotlin incremental caches on Windows.
* The Gradle heap is set to 3 GB to fit an 8 GB machine; GitHub runners have more memory and work with the same setting.
* `workmanager_android` 0.9.x still applies the Kotlin Gradle Plugin, and Flutter prints a deprecation warning. It builds today; upgrade when the plugin migrates to built-in Kotlin.
* No home-screen widget (optional in the spec): a reliable implementation needs separate native Android (Glance/RemoteViews) and iOS (WidgetKit extension) code.
