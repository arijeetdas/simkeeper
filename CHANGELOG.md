# 📝 Changelog

All the good stuff that lands in SIMKeeper, version by version. 🚀

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow
[Semantic Versioning](https://semver.org/). The **Release** workflow copies the section for the
version in `pubspec.yaml` straight into the GitHub release notes, so write each entry for the
people using the app.

<!--
  Add the next version above the newest one, keeping this heading format
  (the Release workflow looks for it):

  ## [x.y.z] - YYYY-MM-DD

  Handy section titles: ✨ New · 🎨 Improved · 🐛 Fixed · 🔒 Privacy & security · ⚠️ Heads-up
-->

## [1.1.0] - 2026-12-01

### 🎁 What's in the box

Fewer taps, sharper numbers and photos that look just right. Updating keeps all your data. 💾

### ✨ New

- 📋 **Plan presets:** save the plans you buy often (prepaid or postpaid, base price, calls, data, SMS and validity) and fill a recharge or bill in one tap. Only the dates are left for you! Find them in **Settings → Plan presets**.
- 🧮 **GST in one switch:** add 18% GST to a preset's base price and see the total straight away. It's on by default for postpaid plans.
- ✂️ **Crop profile photos:** pinch and drag to frame a face perfectly before it's saved, and adjust it again any time.
- 💾 **`.simk` backups:** backups now have SIMKeeper's very own file type, so they're easy to spot in your files. Plan presets are backed up too.
- 🔍 **See how estimates are worked out:** tap the monthly estimate to see what each connection adds, like *₹848 for 1 month* or *₹299 every 28 days*.

### 🐛 Fixed

- 🧾 **Monthly estimates add up:** a ₹848 monthly recharge now counts as ₹848 a month (not ₹878.37), and estimates are rounded to whole amounts.
- 🖼️ **Profile photos everywhere:** a person's photo now shows on every screen, including as the payer on a connection.
- 🔄 **"Port provider"** is the new, clearer name for recording a number port in a SIM's menu.
- 📊 Expenses no longer overflows when the change from the previous period is shown on small screens.

### ⚠️ Heads-up

- 💾 Backups from 1.0.0 (`.json` files) can't be restored in 1.1.0. Make a fresh backup after updating; it will be saved as a `.simk` file.

## [1.0.0] - 2026-11-29

### 🎉 Hello, SIMKeeper!

The very first release is here! Every SIM, broadband line and recharge for your whole family, in one beautiful app that **never leaves your phone**. 📱💙

### ✨ New

- 👋 **Welcome tour:** a quick, illustrated tour on first launch that ends by setting **you** up as the owner of your connections.
- 👨‍👩‍👧 **People:** add family and friends with photos, contact numbers and colours. One *Father*, one *Mother*, one *Spouse*, and no sneaky "Dad" duplicates. 😉
- 📱 **Devices:** Android phones, iPhones, tablets, routers and hotspots, each with fresh new artwork.
- 🔀 **Dual SIM smarts:** mix physical SIMs and eSIMs however your phone allows. Full phones and taken slots simply can't be picked.
- 📶 **Every kind of connection:** mobile SIMs (voice + data, **voice only**, data only, IoT), broadband, fixed wireless, data SIMs and more.
- ⭐ **Important number:** give each person's banking / ID / OTP number a shiny *Important* badge (one per person).
- 🏷️ **Operators your way:** ~110 built in, add your own, and use the **real logo** from an image on your phone.
- ⚡ **Smarter recharges:** enter the **recharge date or the expiry date** and the other is worked out for you. Pick the plan type and even the exact expiry time. ⏰
- 🔁 **Auto-renew:** turn it on and the same plan is recorded again automatically when the current one runs out. Set it and forget it!
- 🧾 **Bills and payments** for broadband and postpaid lines, with partial payments, refunds and waivers.
- 🔔 **Reminders** before recharges expire, bills fall due and plans renew, plus your own custom reminders.
- 📊 **Expenses:** totals, trends, breakdowns and what's coming up, in every currency you use. Your chosen period is remembered.
- 💬 **SMS import:** share or paste a recharge SMS and SIMKeeper fills in the details for you to check.
- 🗂️ **Document vault** for receipts and bills, plus 💾 **backups** you can lock with a password.

### 🎨 Designed to delight

- 🫧 **Liquid Glass** navigation, buttons and sheets that feel right at home.
- 🟣 **Material 3 Expressive** mode with a floating navigation bar for when you prefer solid surfaces.
- 🌗 Light and dark themes, Android wallpaper colours, and a themed app icon on Android 13+.

### 🔒 Privacy & security

- 🌐 **No internet permission**, no account, no ads and no analytics.
- 💬 **No SMS permission:** messages are only read when you share or paste them.
- 🔐 Optional **AES-256 encrypted** backups. Your data stays yours.
