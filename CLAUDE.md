# Memory Poker: notes for Claude

Read `DESIGN.md` before changing any rule, number or screen. It's the design as built, with every number and the reasons behind recent decisions. When you change a rule, update `DESIGN.md` in the same change.

## About the project

- **The game:** Memory Poker, a mobile memory + poker game by Winever Games (Chira, Chirapapan Puangpai). On the App Store it's called "Memory Poker: Brain Game"; inside the game and under the icon it's "Memory Poker". Two modes: 🔥 Streak and 📈 Score.
- **Code:** the whole game is one file, `www/index.html` (HTML, CSS and plain JavaScript, no framework, no build step). It runs in a browser and is wrapped for iOS/Android with Capacitor 7.
- **Purpose:** this is also Chira's product-management portfolio piece. Keep changes clean, deliberate and documented.

## Where things live

| What | Where |
|---|---|
| Online settings (Supabase URL + publishable key, AdMob ad unit ids, `testing`) | `CONFIG` at the top of the script in `www/index.html` |
| Streak mode tuning | `RULES` and `SIZES` |
| Score mode tuning | `SCORE` (and the `ENG` engine) |
| Ranks | `RANKS` |
| Daily leaderboard rewards | `LB_REWARDS` (helpers for Streak, boosters for Score); reward bank in `localStorage` key `mp5e_helperBank` |
| Version | `APP_VERSION` in `www/index.html`, the version line in Settings (`Memory Poker · v1.42 · Winever Games`) and the cache name in `www/sw.js` (`memory-poker-vNN`): bump all three for every release |
| Leaderboard database | `supabase/leaderboard.sql` (full setup). Schema changes also get their own small file, e.g. `supabase/update-v1.38-daily.sql`, for Chira to run in the Supabase SQL editor |
| AdMob native setup | `native/ios-Info.plist-additions.xml`, `native/android-admob.md` |
| Release steps (Supabase, AdMob, Xcode, App Store Connect) | `APP-SETUP.md` |
| Privacy policy, support page, studio homepage | In the **separate repository** `Chirapapan/chirapapan.github.io` (https://chirapapan.github.io/privacy.html, /support.html). These URLs are in App Store Connect. Update the privacy policy there if the game starts collecting anything new. `www/privacy.html` and `www/support.html` in this repo only forward to them. app-ads.txt for AdMob also goes in that repository. |

## Rules for changes

- **Never commit secrets.** The Supabase *publishable* key is meant to be in the app. The *secret* key (`sb_secret_…`) and the database password must never be in the repo.
- **Saved data:** `localStorage` keys use the prefix `mp5e_` (the `store` helper). Don't rename existing keys, or players lose their progress.
- **Ads:**
  - Rewarded only, and only at the rest stop and booster screen, never during a hand (a design decision: ads must not carry a run).
  - Streak mode can earn at most 2 Shields from ads per run.
  - `playAd()` shows the real AdMob ad in the app and a 3 s placeholder in the browser.
- **Leaderboard:** the app talks to Supabase only through the RPC functions (`submit_score`, `get_leaderboard`, `set_name`, `get_winners`, `claim_rewards`, `delete_player`). The tables are closed to the public. Keep it that way.
- **Look and feel:**
  - Soft pastel style, rounded font.
  - Round buttons with a small count badge on the upper-right edge (booster screen, helper bar, rest stop).
  - Check new UI on a 390 × 844 and a 360 × 640 phone screen.
- **Writing:** player-facing text is short and plain English. Explain new features in the How to play sheet.
- **Workflow:** Chira commits and pushes herself (GitHub Desktop). Pushing to `main` updates the public GitHub Pages site within minutes, so only push working versions.

## Testing

There's no test suite in the repo. Before handing over a change:
- Open `www/index.html` in a browser (or `npx serve www`) and play the affected flow on a phone-sized window.
- For iOS: `npx cap sync ios`, then run from Xcode on a device.
- Check that the browser console has no errors.
