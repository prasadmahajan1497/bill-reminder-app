# Play Store & Lifetime Billing Guide (Simple English)

Your app code is completely built and ready to connect to Google Play Billing whenever you are ready to launch. Follow these steps in order — do NOT pay any fee until you've tested the app and love how it works.

---

## Part 1: Make Your Vercel Privacy Policy Public (Free)
Google Play requires a public Privacy Policy link that opens **without** signing in.
1. Open https://vercel.com → open project **`bill-reminder-site`**.
2. Go to **Settings → Deployment Protection**.
3. Turn **Vercel Authentication** **OFF** (or attach your custom domain).
4. Test opening `https://bill-reminder-site-prasad-da86.vercel.app/privacy.html` in an **Incognito** browser window — confirm it loads immediately.
5. Before launch, replace the GitHub link inside `website/privacy.html` with your dedicated support email.

---

## Part 2: Build Your First Test APK (Share on Your Phone)
Once Android Studio has downloaded the Android SDK (first-time wizard):
```powershell
cd C:\Users\prasa\.gemini\antigravity\scratch\bill-reminder-app\app
flutter build apk --release
```
Your APK file will appear at:
`app\build\app\outputs\flutter-apk\app-release.apk`
Send it to your Android phone and install it to test **real notifications, tapping to open a bill, and phone restarts**!

---

## Part 3: Set Up Google Play Console (\$25 One-Time)
1. Go to https://play.google.com/console
2. Pay the **\$25 one-time fee** (~₹2,100–₹2,400) using a debit/credit card with **international transactions enabled** (UPI does not work for this fee).
3. Verify identity with PAN / Aadhaar / Passport / Voter ID.
   - **Personal Account rule:** Before publishing publicly, Google requires a **Closed Test with at least 12 testers for 14 continuous days**.
   - **Organization Account:** Skips the 12-tester rule (requires business registration + free D-U-N-S number).
4. Click **Create app** → Name: *Bill Reminder* (or your chosen final name) → Free app (because it uses an in-app lifetime unlock!).

---

## Part 4: Set Up Lifetime One-Time Billing (RevenueCat + Google Play)
**Why RevenueCat?** Free until your app makes **\$2,500/month** (~₹2.1 lakh/month). Only 1% after that. Google Play takes **15%** for developers under \$1M/year. Because it's a **one-time payment**, Indian users can pay easily with **UPI / cards / Play balance** (zero recurring e-mandate headaches!).

### A. In Google Play Console
1. Upload your first `.aab` to **Internal testing** so Google unlocks monetization settings.
2. Go to **Monetize → Products → One-time products → Create product**:
   - **Product ID:** `lifetime_access` (must match `BillingConfig.lifetimeProductId`)
   - **Name:** Lifetime Access
   - **Price:** e.g. **₹199** (or ₹149 / ₹299)
   - Click **Save → Activate**.
3. Under **Settings → License testing**, add your personal Gmail so you can test buying for **₹0 (free test card)**.

### B. In RevenueCat (https://app.revenuecat.com)
1. Create a free account → **New Project** → add **Google Play** app (`com.billreminder.app`).
2. Follow RevenueCat's guided wizard to upload your Google Play Service Account JSON key (**NEVER** commit this JSON file to GitHub!).
3. **Products → New:** add `lifetime_access`.
4. **Entitlements → New:** create `pro` → attach `lifetime_access`.
5. **Offerings → Default:** add a **Lifetime** package pointing to `lifetime_access`.
6. Copy your **Google Play Public API Key** (starts with `goog_...`).

### C. Paste 1 Line in Our App
Open `app/lib/config/billing_config.dart` and paste your key:
```dart
static const String revenueCatAndroidApiKey = 'goog_your_real_key_here';
```
The **"Preview Mode"** badge disappears automatically and the app switches to live Google Play Billing with your real ₹ price and Restore Purchases!

---

## Part 5: Sign & Build Your Play Store `.aab` File
> **CRITICAL:** Never commit `upload-keystore.jks` or `key.properties` to GitHub! Back them up safely in Google Drive / USB drive.

1. Generate your private signing key:
   ```powershell
   keytool -genkey -v -keystore C:\Users\prasa\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Build the Play Store bundle:
   ```powershell
   flutter build appbundle --release
   ```
3. Upload `app\build\app\outputs\bundle\release\app-release.aab` to Google Play Console along with:
   - App Icon (`512×512` PNG)
   - Feature Graphic (`1024×500` PNG)
   - 2–4 clean phone screenshots
   - Privacy Policy URL (`https://bill-reminder-site-prasad-da86.vercel.app/privacy.html`)
   - Data Safety declaration: bill data is **local-only (not collected)**; purchase entitlement handled by **Google Play Billing / RevenueCat**.
