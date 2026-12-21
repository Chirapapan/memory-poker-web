# Memory Poker

**▶ Play it: https://chirapapan.github.io/memory-poker-web/** (best on a phone; add it to your home screen to play offline)

Remember the cards, then build the best poker hand. A mobile web game designed and produced by Chirapapan Puangpai.

- **🔥 Streak mode:** 3 hearts, find the perfect hand again and again. Tables grow 4 → 6 → 9 → 12 cards, a Pair Hunt bonus round every 5 perfect hands, helpers bought at the rest stop with coins or rewarded ads, and an online leaderboard.
- **📈 Score mode:** 1 life, every pick scores 0–100 for how close it is to the best hand, tables grow to 20 cards, a bust zone that rises, a speed bonus and pre-run boosters.

---

## App package (v1.36)

The game is one file, `www/index.html`. It works offline and keeps progress on the device.
Online extras, both switched on in the `CONFIG` block at the top of the game's script:
- **Daily leaderboard** (Supabase): Streak and Score mode, resets every day; the top 3 win helpers (Streak) or boosters (Score).
- **Rewarded ads** (Google AdMob) in the iOS/Android app, with the EU consent form and Apple's tracking prompt.
  In a web browser the game shows a 3-second placeholder instead.

**Release steps (accounts, Xcode, App Store Connect): see `APP-SETUP.md`.**

```
www/                  the game (this folder is what ships)
  index.html          game (CONFIG at the top of the script)
  privacy.html, support.html   forward to https://chirapapan.github.io/ (the real pages live in that repository)
  manifest.webmanifest, sw.js, icons/   installable web app + offline
supabase/leaderboard.sql   leaderboard database: paste into the Supabase SQL editor
native/               Info.plist lines for AdMob, Android notes
assets/               icon.svg, icon-1024.png (store icon), splash.png
capacitor.config.json native app settings (app id com.chirapapan.memorypoker)
package.json          build scripts + plugins (Capacitor 7, AdMob)
APP-SETUP.md          step-by-step: Supabase, AdMob, Xcode, App Store Connect
```

## 1. Try it on your phone now (web app)
Host the `www` folder on any static host (GitHub Pages, Netlify drop, itch.io as an HTML game).
Open it on the phone → Share → **Add to Home Screen** (iPhone) or **Install app** (Android).
It opens full screen with the icon, and keeps working with no connection.

Web game portals (itch.io, CrazyGames, Poki) take a zip of `www/` as-is.

## 2. Build the real iOS / Android apps
You need Node 20+, and Xcode (Mac) for iOS and/or Android Studio for Android.

```bash
npm install
npx cap add ios
npx cap add android
npm run assets        # makes every icon + splash size from assets/
npx cap sync
npm run ios           # opens Xcode → pick your team → Run / Archive
npm run android       # opens Android Studio → Run / Build > Generate Signed Bundle
```

Before you submit:
- Change `appId` in `capacitor.config.json` to your own reverse domain (e.g. `dk.yourname.memorypoker`). It can't be changed after the first store upload.
- Lock to portrait: Xcode → target → General → Device Orientation → Portrait only.
  Android: in `android/app/src/main/AndroidManifest.xml` add `android:screenOrientation="portrait"` to the `<activity>`.
- Vibration uses the Capacitor Haptics plugin when it's installed (it is, via package.json), so it works on iPhone too.
- After any change to `www/`, run `npx cap sync` again.

## 3. Store checklist
- **Apple**: Apple Developer Program ($99/yr). Screenshots 6.9" (1320×2868) and 6.5". Privacy: "Data Not Collected" (the game stores nothing off-device).
- **Google Play**: one-time $25. Upload the `.aab`. New personal accounts must run a closed test with 12 testers for 14 days before production.
- Age rating: there's no betting and no real money, so answer the questionnaire that way. Poker themes still sometimes land at 12+/Teen; don't be surprised.
- Icon: `assets/icon-1024.png` (no transparency, as Apple requires).

## Modes
- **Streak**: 3 hearts, only perfect hands count, tables go 4 → 6 → 9, then 6 → 9 → 12 on every later loop (12 cards: 11 s memorize, 12 s pick, 40 points). 5 perfect hands in a row (a miss empties the star meter) start the Pair Hunt bonus round:
  memorize 10 pairs, find them in 25 s; 1 coin per pair, a heart for all 10 (a Streak shield if hearts are full). It never changes streak or score.
  Coins only come from the Pair Hunt. Helpers can also be earned by watching an ad (1 ad; Streak shield 2 ads, at most 2 Shields from ads per run),
  at the rest stop only (never mid-run). A lost streak stays lost, but after a miss with 3-4 stars on the meter one ad keeps
  the stars. The run autosaves after every hand; reopening offers "Continue your run" (leaving mid-hand counts as a miss).
  Rest stop sells 3 helpers (no hearts): Peek 5, Fold 12, Streak shield 25 (switched on during a hand; used up either way). No limits.
- **Score**: 1 life, every pick scores 0–100 by how close it is to the best hand type on the table (each poker rank
  below the best costs points; kickers matter a little) × table multiplier × speed bonus (up to +25% for the share of pick
  time left). No bonus for big hands (they get a celebration).
  Before each Score run, a booster screen: Head start (×1.2 points in stages 1–3), +1 s memorize, Speed ×1.5; each once per run.
  New players get one of each; more from a placeholder "watch ad" screen until an ad service is connected.
  Tables grow 4 → 6 → 9 → 12 → 16 → 20 cards with 4, 6, 8, 6, 6, then 4 hands per stage; after stage 6 memorize time drops 2 s per
  stage to 8 s. A pick below the bust line ends the run: 15, 20, 25, 25, 30, 35, then +3 per stage up to 55.

## Tuning
- Streak balance: the `RULES` object in `index.html` (hearts, stage length, bonus seconds, shop prices).
- Score balance: the `SCORE` object (times, multipliers, bonuses, how often each best hand appears,
  depth boost and bad-luck protection). These values were tuned in simulation; change them in small steps.
