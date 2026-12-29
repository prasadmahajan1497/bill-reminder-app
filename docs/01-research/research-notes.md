# Phase 01 — Research Findings

Date checked: 2026-12-29

## 1. Your Windows PC Check (Live Results)
| Item | Status | Notes |
| --- | --- | --- |
| Windows OS | Windows 11 Home | Ready |
| RAM | **15.7 GB** | Good for Android Studio + Emulator |
| Free Disk (`C:`) | **212.7 GB free** / 475.2 GB | Plenty of space (Flutter + Android Studio + Emulator need ~15–20 GB) |
| Node.js / npm | Installed | Useful for Vercel CLI if needed |
| `winget` | Installed | Makes installing Git, Flutter, Android Studio super easy |
| GitHub Desktop | Installed | Good sign — you likely already have a GitHub account |
| `git` / `gh` CLI | Not in PATH | Needs installing (or connect GitHub plugin) |
| `flutter` / `dart` | Not installed | Needs installing |
| Android Studio / SDK / `adb` | Not installed | Needs installing |
| `rustc` / `cargo` (Rust) | Not installed | **Clarify first:** do you really want Rust, or pure Flutter (recommended)? |
| `vercel` CLI | Not installed | Best used for a simple landing page + **Privacy Policy URL** (Play Store requires one!) |

## 2. Best Platform for Lifetime One-Time Billing (India + Play Store)
- **Use Google Play Billing + RevenueCat (`purchases_flutter`)**.
  - **Why RevenueCat?**
    - **Free up to \$2,500/month** in gross revenue (1% flat fee only after you pass \$2,500/month).
    - Handles Google Play receipt verification, Restore Purchases, non-consumable lifetime entitlements, and Paywall analytics out of the box.
    - No backend server needed!
  - **Google Play fee:** Typically **15%** for developers earning under \$1M/year (so on a ₹299 lifetime unlock, Google takes ~₹45 and you keep ~₹254 before taxes).
  - **Huge India advantage:** Because **Lifetime** is a **one-time purchase** (not an auto-renewing subscription), users pay easily with **UPI / cards / Play balance** without RBI recurring e-mandate failures.
  - **Important SDK note:** Use RevenueCat SDK **>= 7.11.0** (current 9.x) so Android one-time products are treated properly as non-consumables and never accidentally consumed twice.

## 3. Google Play Store Requirements (India)
- **Registration fee:** One-time **\$25 USD** (~₹2,100–₹2,400). Requires a card enabled for **international transactions** (UPI won't work for the Play Console fee itself).
- **Personal Account:** Needs valid Govt ID (PAN / Aadhaar / Passport / Voter ID) + phone number.
  - **Crucial rule:** New Personal accounts must run a **Closed Test with at least 12 testers for 14 continuous days** before applying for Production access.
- **Organization Account:** Needs business registration + free D-U-N-S number, **skips** the 12-tester / 14-day rule.
- **Required Store Assets:**
  - `.aab` file (Android App Bundle, signed with a private keystore)
  - App icon (`512x512` PNG), Feature Graphic (`1024x500`), phone screenshots
  - **Live Privacy Policy URL** (Vercel can host this for free in 2 minutes!)
  - Data Safety & Content Rating forms

## 4. Android 14/15 Notification Reliability Rules
- Must declare `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `SCHEDULE_EXACT_ALARM`, `WAKE_LOCK`.
- Android 14+ does NOT auto-grant exact alarms by default — check `canScheduleExactNotifications()` and safely fall back to `inexactAllowWhileIdle` if denied.
- Note on `USE_EXACT_ALARM`: restricted by Google Play strictly to clock/calendar/reminder core apps. Safer to review eligibility right before Play Store submission.
- Battery killers on Xiaomi/Vivo/Realme/Samsung/OnePlus can suppress alarms — include a simple help tip inside Settings.

## 5. Where Vercel Fits (Honest Co-Founder Advice)
- **Android apps do NOT run on Vercel** — they run on users' phones and are distributed via APK / Google Play Store.
- **Where Vercel IS awesome for this project:** Hosting a clean 1-page **marketing site + Privacy Policy + Terms of Use + Support page** (mandatory for Play Store & RevenueCat!).
