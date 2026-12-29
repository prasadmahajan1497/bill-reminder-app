# Phase 03 — Master Build Plan (One Step at a Time)

Each step ends with: **I build → I run → I tell you how to test → I wait for your "OK"**.

## Step 0: Setup & Repo Foundation (Confirmed & In Progress)
- Confirmed: **Pure Flutter** (no Rust), **Public GitHub repo**, **Android Studio Emulator**.
- Connected GitHub (`prasadmahajan1497`) + Vercel (`infovisionmapcom-2191`); create GitHub repo + deploy Privacy Policy / Landing page (`website/`) on Vercel.
- Install Git, Flutter, Android Studio, and create an Android Emulator.

## Step 1: Design-First App with Sample Data (NO saving yet)
- Build all core screens in clean **Blue** Material 3 design (large text, big buttons, dark mode toggle):
  1. Welcome (intro + notification permission screen UI)
  2. Home (₹ total due this month, red Overdue section, Upcoming section, big `+` button)
  3. Add / Edit Bill screen
  4. Bill Details screen
  5. History screen (grouped by month)
  6. Settings screen (9:00 AM default, dark mode)
- Uses realistic hardcoded sample Indian bills so you can tap through everything and judge the look & feel first.

## Step 2: Real Add, Edit, Delete & On-Phone Saving
- Wire local database on the phone (no server, no login).
- Enforce validation: Name, Amount (> 0), Due Date required.
- Restarting the app keeps all your bills saved.

## Step 3: Paid Status, Repeating Bills & History
- Mark as Paid moves bill to History under the right month.
- Repeating bills (`monthly` / `yearly`) automatically spawn the next bill.
- Smart **31st / leap-year anchor day** logic (Jan 31 → Feb 28/29 → Mar 31 → Apr 30).

## Step 4: Real Local Notifications (Android 13–15 Reliable)
- Real notification permission request + friendly "how to turn it on" guide if denied.
- Remind same day / 1 day before / 3 days before at user's default reminder time.
- Editing/deleting/paying updates or cancels the alarm immediately.
- Tapping a notification opens that exact bill's Details screen.
- Survives phone restart (`RECEIVE_BOOT_COMPLETED`).

## Step 5: Personalized Onboarding + Hard Lifetime Paywall (No Gimmicks)
- Upgrade Welcome into a clean, personalized 3–4 screen onboarding:
  - Which bills do you want to track? (Rent, Electricity, Wi-Fi, Credit Card, EMI, Recharge)
  - When do you prefer reminders? (Morning 9 AM / Afternoon / Evening)
  - Notification permission primer (explains why clearly before Android popup)
  - Personalized mini summary ("Your ₹ reminders are ready")
- Add **Hard Lifetime Paywall** screen powered by **RevenueCat + Google Play Billing**:
  - Clear one-time lifetime price (₹), transparent feature list, **Restore Purchase**, Privacy & Terms links.
  - Note: Test in sandbox mode with zero real charges.

## Step 6: Testing, APK File & Google Play Store Launch
- Run automated tests (especially 31st date math & validation).
- Build shareable test **APK** (`flutter build apk --release`) for your phone.
- Build signed Play Store **`.aab`** (`flutter build appbundle --release`).
- Host live **Privacy Policy** on **Vercel**.
- Walk through Play Console upload, 12-tester/14-day closed test (if Personal account), and public launch!
