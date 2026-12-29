# Phase 02 — Setup Checklist (Simple English)

> Do NOT install anything huge until we confirm our plan. Once you say **"OK"**, we will go through these one by one.

## A. Connect GitHub & Vercel (in Antigravity)
1. Click **Add** on the **GitHub** plugin card in chat to connect your GitHub account.
2. Click **Add** on the **Vercel** plugin card in chat to connect your Vercel account (for hosting our landing page + required Privacy Policy URL).
3. After signing in, I can create the GitHub repo and connect a clean website folder to Vercel.

## B. Install Android Tools on Windows (once you say OK)
Your PC has **15.7 GB RAM** and **212 GB free space**, which is plenty!
1. **Git**: `winget install --id Git.Git -e`
2. **Android Studio** (includes Android SDK, Emulator, and Java): `winget install --id Google.AndroidStudio -e`
   - Open Android Studio once -> accept licenses -> install default Android SDK + SDK Command-line Tools.
   - Inside Android Studio -> **Device Manager** -> Create a virtual phone (e.g., Pixel 7/8, Android 14/15).
3. **Flutter SDK**: Download Flutter Windows stable zip (or via `winget install --id Google.Flutter -e` if available, or extract to `C:\src\flutter` and add `C:\src\flutter\bin` to PATH).
4. Verify everything works with one command: `flutter doctor`

> **Shortcut tip:** Testing on your **real Android phone via USB cable** (with Developer Options -> USB Debugging ON) is even faster than an emulator — especially for testing real notifications and phone restarts!

## C. Play Store & Lifetime Billing Setup (Later — Step 6)
You do NOT need to pay the \$25 Play Store fee on Day 1. Wait until our app works on your phone!
1. Pay **\$25 one-time** to create a **Google Play Console** account (international card needed).
2. Create a free **RevenueCat** account (free up to \$2,500/month revenue).
3. In Google Play Console -> **Monetize -> Products -> One-time products**: create `lifetime_access` (e.g. ₹199 or ₹299 one-time).
4. Connect Google Play Console service account JSON key to RevenueCat (never put this key in GitHub!).
5. In RevenueCat: create Entitlement `pro`, attach `lifetime_access`, create Default Offering -> Lifetime package.
6. Add `purchases_flutter` to our Flutter app and test with a free License Tester Gmail account.
