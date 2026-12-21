# Memory Poker: from code to App Store

Everything in the game code is ready. These are the accounts and clicks that only you can do.
Do the parts in order. Anything marked **send me** is something I put into the code for you.

App ID (bundle ID): `com.chirapapan.memorypoker`. If you already registered a different one in App Store Connect, send it to me and I'll change it in `capacitor.config.json`.

---

## 1. Supabase leaderboard (about 10 minutes)

1. Go to supabase.com → sign in with GitHub → **New project**.
   - Name: `memory-poker`
   - Region: **Central EU (Frankfurt)** (your players' data stays in the EU)
   - Database password: generate one and save it in your password manager (the game never needs it)
2. When the project is ready: left menu **SQL Editor** → **New query** → paste everything from `supabase/leaderboard.sql` → **Run**. It should say "Success. No rows returned".
3. Left menu **Project Settings → API Keys**. If you only see "anon" and "service_role", open the **Publishable and secret API keys** tab and click **Create new API keys**.
4. **Send me** the **Project URL** (looks like `https://abcdefgh.supabase.co`) and the **Publishable key** (starts with `sb_publishable_`).
   - The publishable key is meant to be inside the app, so it's fine to send.
   - **Never** send or share the **secret** key (`sb_secret_`) or the database password.

Security is already set up: nobody can read or change the tables directly. The app can only call two functions:
- submit a score (with checks for impossible scores and a 5-second limit per phone)
- read the leaderboard

## 2. AdMob ads (about 20 minutes)

1. Go to admob.google.com → sign in with your Google account → finish sign-up (country Denmark, payment info later).
2. **Apps → Add app → iOS**. Answer "No" to "Is the app listed on a supported app store?" for now (you link it after release).
3. In the new app: **Ad units → Add ad unit → Rewarded**. Name it `Rewarded helpers`. Leave the reward settings as they are.
4. **Send me**:
   - the **App ID** (with a `~`, like `ca-app-pub-1234567890123456~1234567890`)
   - the **Rewarded ad unit ID** (with a `/`, like `ca-app-pub-1234567890123456/1234567890`)
5. **Privacy & messaging → European regulations (GDPR)**: create a message, select the iOS app, and **Publish** it. This is the consent form EU players see. An unpublished message never shows.
   - Also create an **IDFA explainer** message there, so players see a short explanation before Apple's "Allow tracking?" prompt.
6. Until you send the IDs, the app uses Google's official test ads. They show "Test Ad" and never pay, but everything else works.

## 3. Build on your Mac (about 30 minutes the first time)

You need **Xcode** (App Store, free) and **Node.js** (nodejs.org, LTS version).

```bash
cd ~/Downloads/memory-poker-app
npm install
npx cap add ios          # only the first time: creates the ios/ folder
npm run assets           # app icon + splash screen
npx cap sync ios
npx cap open ios         # opens Xcode
```

In Xcode:
1. Open `App/App/Info.plist` → right-click → **Open As → Source Code**. Paste the contents of `native/ios-Info.plist-additions.xml` inside the outermost `<dict>`. Copy Google's full SKAdNetwork list from the link in that file.
2. Click the blue **App** project → **Signing & Capabilities**:
   - Team: your developer account
   - Bundle Identifier: `com.chirapapan.memorypoker`
3. Pick your iPhone at the top → **Run** (▶). The game opens on your phone with test ads, the consent form and the tracking prompt.

After every change I make, you only need: `npx cap sync ios`, then Run again in Xcode.

## 4. App Store Connect

1. **Apps → + → New App**: iOS, name "Memory Poker: Brain Game", language English, bundle ID `com.chirapapan.memorypoker`, SKU `memorypoker`.
2. **App Information**:
   - **Category:** Games → Puzzle (secondary: Card)
   - **Age rating questionnaire:** answer **None** for Simulated Gambling. There is no betting or wagering in the game, only poker hand rankings. Answer "Yes" for advertising, if it asks.
3. **App Privacy**:
   - **Privacy Policy URL:** `https://chirapapan.github.io/privacy.html`
   - **Data types**, following Google's AdMob guide (https://developers.google.com/admob/ios/privacy/data-disclosure):
     - Identifiers → Device ID (third-party advertising, used for tracking)
     - Usage Data → Product Interaction and Advertising Data (third-party advertising)
     - Diagnostics → Crash and Performance Data
     - Location → Coarse Location (from IP)
     - Plus for the leaderboard: **User Content → Other** (leaderboard name and scores, App Functionality, not linked to identity, no tracking)
4. **Version page**:
   - 6.7" or 6.9" iPhone screenshots (I can make these)
   - description, keywords, support URL (`https://chirapapan.github.io/support.html`)
   - **Marketing URL:** `https://chirapapan.github.io` (needed for app-ads.txt, step 5)
5. In Xcode: **Product → Archive → Distribute App → App Store Connect → Upload**. Test it in TestFlight on your phone, then **Add for Review**.

**Before you submit for review**, send me the real AdMob IDs. I'll switch `testing` to `false`, put in your IDs and bump the version.

## 5. app-ads.txt (after the app is live)

AdMob looks for an `app-ads.txt` file at the root of your developer website. Your website is the Marketing URL from step 4.

1. The repository `chirapapan.github.io` already exists (homepage, support, privacy).
2. Add `app-ads.txt` there with your AdMob publisher ID.
3. After the app is live, link it in AdMob (**Apps → App settings → Link**). Within about 24 hours AdMob shows app-ads.txt as verified.

## Still to fill in

| What | Where | Status |
|---|---|---|
| Supabase URL + publishable key | `www/index.html` → `CONFIG` | done |
| AdMob app ID | Info.plist (`GADApplicationIdentifier`) | done: ca-app-pub-1960293417516577~7116657704 |
| AdMob rewarded ad unit ID, `testing:false` | `www/index.html` → `CONFIG.admob` | iOS unit id done (ca-app-pub-1960293417516577/2812424492); `testing:false` right before the store build |
| Privacy policy + support page | repository `chirapapan.github.io` | done |
