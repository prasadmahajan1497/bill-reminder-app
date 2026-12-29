# Bill Reminder App — Product Spec

> Saved from your original brief & screen flow. Keep this file as the single source of truth for what the app does.

## Goal
A simple Android app that reminds people to pay bills on time.
No coding knowledge required — explain every step in simple English.

## Screen Flow
```
Welcome (Allow notifications)
  └── Home (Upcoming and overdue bills)
        ├── Add / Edit Bill (Name, amount, date, repeat, remind, note)
        │     └── Reminder Alert (Tap opens that bill's Details)
        ├── Bill Details (All info, Mark as Paid, Edit, Delete)
        │     └── Mark as Paid ──> Moves to History (and creates next bill if repeating)
        ├── History (Paid bills grouped by month)
        └── Settings (Default reminder time 9:00 AM, dark mode, restore purchase)
```

## Tech Choice
- **Flutter (Android first)** — single clean codebase that builds fast Android APKs and Google Play App Bundles (`.aab`).
- **On-phone storage only** — no login, no server required for bill data.
- **Local notifications** — work offline and survive phone restarts.
- **Lifetime Paywall (after personalized onboarding)** — Google Play Billing via RevenueCat (free up to \$2,500/month revenue).

## Core Screens
1. **Welcome & Personalized Onboarding**: short intro, ask what bills user wants to track, preferred reminder time, ask notification permission.
2. **Hard Lifetime Paywall** *(Phase 2 — monetization)*: clear one-time lifetime unlock (no confusing recurring subscription), Restore Purchase button, transparent value.
3. **Home**: total due this month, overdue bills (red), upcoming bills, big `+` button.
4. **Add / Edit Bill**: name, amount (₹), due date, category, repeat (`once` / `monthly` / `yearly`), remind (`same day` / `1` / `3` days before), note.
5. **Bill Details**: all info, Mark as Paid, Edit, Delete.
6. **History**: paid bills grouped by month.
7. **Settings**: default reminder time (`9:00 AM`), dark mode, notification status / fix permission guide, Restore Purchase.

## Business Rules
- Name, amount, and due date are required; amount must be **above 0**.
- **Mark as Paid** moves the bill to History and cancels its reminder.
- Paying a **repeating bill** automatically creates the next occurrence.
- **Editing or deleting** a bill immediately updates or cancels its reminder.
- Reminders must **still work after the phone restarts**.
- For due dates like the **31st**, use the **last valid day** in shorter months (e.g. Feb 28/29, Apr 30).
- **Tapping a notification** opens that exact bill's Details screen.
- If **notification permission is denied**, show a simple friendly guide explaining how to turn it on in phone Settings.

## Design Direction
- Clean, calm, high-contrast layout
- Large readable text
- Big tap-friendly buttons
- One main brand colour (**Blue**) + red only for Overdue alerts + green for Paid confirmation
- Light and Dark mode support
