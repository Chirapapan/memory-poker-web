# Memory Poker: design summary (v1.43)

A snapshot of the game design as built. The full design document with the history behind every decision lives in Claude Docs ("Memory Poker: game design document"). When you change a rule, update this file in the same commit.

Made by Winever Games (Chirapapan Puangpai, Odense, Denmark).

- **App Store name:** Memory Poker: Brain Game (the name under the app icon stays "Memory Poker")
- **App id:** `com.chirapapan.memorypoker`
- **Studio site:** https://chirapapan.github.io/ (support: https://chirapapan.github.io/support.html, privacy policy: https://chirapapan.github.io/privacy.html), from the repository `Chirapapan/chirapapan.github.io`
- **Public web version:** https://chirapapan.github.io/memory-poker-web/

## First launch

The game opens straight on the home screen, with no rules pop-up (v1.43). The first tap on Streak shows three short rules, and the first tap on Score shows the Score intro. The full rules stay under ? on the home screen, with the button always visible while scrolling.

## The core hand (both modes)

1. **Memorize:** face-up cards are shown for a set time. Ready skips ahead.
2. **Flip:** the cards turn face down and 3 table cards appear.
3. **Pick:** choose 2 face-down cards before the pick timer runs out. The hand is the 3 table cards plus your 2.
4. **Reveal:** all cards flip up. If you missed, the best hand's 2 cards are outlined in green.

- **Perfect** means your hand is the best hand *type* the table allows. The exact cards don't need to match.
- **Hand ranking:** Royal flush, Straight flush, Four of a kind, Full house, Flush, Straight, Three of a kind, Two pair, Pair, High card.
- **The ♠ button** opens the hand guide and pauses the game.
- **The best hand is always findable but never everywhere.** At most 2 pairs of cards reach it; in Score mode, at most 4% of all pairs on big tables.

## Two modes

| | 🔥 Streak mode | 📈 Score mode |
|---|---|---|
| Tests | Precision: stay perfect | Capacity and judgement on growing tables |
| Lives | 3 hearts | 1 life |
| A hand counts when | You find the best hand type | Every pick scores 0–100 by closeness |
| Lose a life | Any pick that isn't perfect | A pick below the bust line |
| Tables | 4 → 6 → 9, then 6 → 9 → 12 every later loop | 4 → 6 → 9 → 12 → 16 → 20, then the timer shrinks |
| Between stages | Rest stop (helpers) | Stage banner only |
| Extras | Pair Hunt, coins, helpers, rank | Boosters before each run |

## Streak mode

**Stages:** 6 hands each. Loop 1 is 4 → 6 → 9 cards; every later loop is 6 → 9 → 12, a little faster each loop.

| Table | Memorize | Pick | Base points |
|---|---|---|---|
| 4 cards (2 × 2) | 5 s, −0.6 s per loop, min 3 s | 10 s, −1 s per loop, min 6 s | 10 |
| 6 cards (3 × 2) | 6 s, −0.6 s per loop, min 3.6 s | same | 20 |
| 9 cards (3 × 3) | 8 s, −0.6 s per loop, min 4.8 s | same | 30 |
| 12 cards (4 × 3) | 11 s, −0.6 s per loop | same + 2 s | 40 |

**Scoring:**
- **Perfect:** base + 5 × streak points, no cap. Streak +1, star meter +1.
- **Miss:** 0 points, streak back to 0, −1 heart, star meter emptied.
- **Miss with Shield on:** streak and stars kept, the heart is still lost.

**Hearts:** start with 3, maximum 3. The only way to win one back is clearing a whole Pair Hunt. Hearts are never sold.

**Star meter and Pair Hunt:** 5 perfect hands in a row fill the meter and start Pair Hunt, a separate bonus round. Streak, score and hearts are untouched by it.
- **Board:** 20 cards (10 pairs) in a 5 × 4 grid.
- **Time:** 25 s to find the pairs. Wrong guesses cost nothing.
- **Reward:** 1 coin per pair. All 10 pairs = +1 heart, or +1 Shield if hearts are full.
- **Hidden levels within a run** (never shown to the player):

| Pair Hunt in the run | Memorize | Where the 2 cards of a pair lie |
|---|---|---|
| 1st | 8 s | within 2 steps of each other (easy) |
| 2nd | 7 s | random |
| 3rd | 6 s | never side by side |
| 4th and later | 5 s, then 4 s | at least 3 steps apart |

**Coins:** only from Pair Hunt. Coins left at the end of a run are saved. At the rest stop, coins from the current run are spent first.

**Helpers (rest stop, after every stage):**

| Helper | Coins | Ads | Effect | When |
|---|---|---|---|---|
| 👁 Peek | 5 | 1 | Flip one face-down card for 1 s | While picking, several per hand |
| ✋ Fold | 12 | 1 | Dims cards not in any best pair: 1 on 4 cards, 2 on 6, 3 on 9, 4 on 12 | While picking, once per hand |
| 🛡️ Shield | 25 | 2 | Switch on before picking: a miss keeps streak and stars | While picking, once per hand, used up either way |

- **Helpers last one run only.** The leaderboard reward bank is planned (see below).
- **Ads at the rest stop only**, never during a hand. Ads can earn at most 2 Shields per run; Peek and Fold have no ad limit.
- **Read the table and Flop preview were cut** in v1.26: they gave away the core skills.

**Keep your stars:** after a miss with 3–4 stars, "▶ Keep N ⭐" restores the stars for one ad. The streak always resets: a lost streak can't be bought back.

**Autosave:** the run is saved after every hand, at the rest stop and when the app goes to the background. "Continue your run" on reopening. Leaving mid-hand counts that hand as a miss.

**Rank:** score from every Streak run adds up to a lifetime rank:

| Rank | Total score |
|---|---|
| Rookie | 0 |
| Card Spotter | 1,600 |
| Sharp Eye | 5,000 |
| Memory Keeper | 12,000 |
| Card Whisperer | 25,000 |
| Memory Ace | 50,000 |
| Legend | 100,000 |

## Score mode

| Stage | Cards | Hands | Memorize | Pick | Multiplier | Bust below |
|---|---|---|---|---|---|---|
| 1 | 4 | 4 | 5 s | 10 s | ×1 | 15 |
| 2 | 6 | 6 | 6 s | 10 s | ×1.5 | 20 |
| 3 | 9 | 8 | 8 s | 10 s | ×2 | 25 |
| 4 | 12 | 6 | 10 s | 12 s | ×2.5 | 25 |
| 5 | 16 | 6 | 13 s | 14 s | ×3 | 30 |
| 6 | 20 | 4 | 16 s | 15 s | ×4 | 35 |
| 7+ | 20 | 4 | −2 s per stage, min 8 s | 15 s | ×4 | +3 per stage, max 55 |

**Closeness score (0–100):**
- The best hand type scores 100.
- Each poker rank between the table's worst possible hand and the best is one step down. Example: best Flush, worst High card: Straight ≈ 72, Three of a kind 54, Two pair 36, Pair 18.
- Kickers lift a pick a little within its type, never into the next type.

**Points:** closeness × multiplier × speed bonus.
- **Speed bonus:** up to +25% for the share of pick time left.
- **No bonus for big hands.** The deal decides those, so they get a celebration instead of points.

**Bust:** a pick below the bust line, or no pick in time, ends the run. A red zone on the score bar shows the line.

**Hand mix:** weighted towards Straights, Flushes and Full houses.
- From stage 7, Four of a kind, Straight flush and Royal flush get 10% more likely per stage.
- Bad-luck protection: each hand without one of those adds 15%.

**Boosters (booster screen before every run):**

| Booster | Effect |
|---|---|
| 🚀 Head start | ×1.2 points in stages 1–3 |
| ⏱️ +1 s | +1 s on every memorize timer (gives no points itself) |
| ⚡ Speed ×1.5 | Speed bonus up to +37.5% |

- Each booster kind can be used once per run.
- New players get one of each. More come from ads.
- Boosters carry over between runs.

## Ads (Google AdMob, rewarded only)

- **In the iOS/Android app:** real rewarded ads.
  - Google's consent form (EU/UK) runs first, then Apple's tracking prompt.
  - If no ad is ready, the game says so.
  - Closing an ad early gives no reward.
- **In a web browser:** a 3-second placeholder.
- **IDs:** real iOS IDs in `CONFIG.admob` and Info.plist, `testing:false` since v1.40. Test on a phone registered as an AdMob test device (it gets test ads from the real unit). Android still has Google test IDs.

## Daily leaderboard (Supabase)

- **Daily only:** one leaderboard per mode, for the current UTC day. It resets at midnight UTC (01:00 Danish time in winter) for everyone at once, and a countdown shows the time left.
- **Players:** no login. Each device has a secret random id and gets a random poker-style name (e.g. WittyQueen47), which they can shuffle any time (v1.43). Names can't be typed, so players never publish their own text and no reporting or blocking is needed. The server turns any other name into a random one. A new name shows on old scores straight away.
- **Ranking:** each player's best run of the day counts. Streak mode ranks by best streak, then score; Score mode ranks by score.
- **Ties:** players with the same result share the place.
- **Results screen:** shows "🏆 #N today", and tapping it opens the leaderboard.
- **Yesterday's winners** are shown under the list.

**Top 3 win rewards** (no reward for just taking part):

| | 🔥 Streak mode (helpers) | 📈 Score mode (boosters) |
|---|---|---|
| 🥇 1st | 1 Shield + 2 Fold + 2 Peek | Head start + +1 s + Speed |
| 🥈 2nd | 1 Shield + 1 Peek | +1 s + Speed |
| 🥉 3rd | 1 Fold + 1 Peek | Speed |

- **Why it's small:** rewards stay small so winning doesn't snowball. That's why 1st place gets only 1 Shield, the helper that protects the streak the leaderboard ranks by.
- **Collecting:** the next time a winner opens the game, the server finds their top-3 places from the last 7 finished days that they haven't collected yet. The game adds the rewards and shows a "🎁 Leaderboard reward!" pop-up. It never interrupts a run: if a run is going, the pop-up waits for the home screen.
- **Reward bank:** Streak helpers go into a bank, shown under the Streak button ("🎁 1🛡️ 1👁 next run"). They join the next new Streak run automatically ("🎁 Starting with …"). Score boosters are added to the booster stock.
- **Offline:** finished runs queue on the device and are sent later.
- **Server:**
  - Public functions: `submit_score`, `get_leaderboard`, `set_name`, `get_winners`, `claim_rewards` and `delete_player`. Each reward is collected once per device, mode and day.
  - Impossible scores are rejected, and each device can submit at most once per 5 s.
  - The tables are closed to direct access.
- **Delete my data (Settings, v1.42):** deletes the player's name, scores and reward history from the server, then everything the game saved on the phone, and starts the game like new. A confirmation sheet comes first. If the server can't be reached, nothing is deleted and the player is told. "Reset all progress" is separate: it only clears stats, coins and bests on the phone.
- **Later:** LiveOps tools (analytics, remote tuning, A/B tests) are planned for the Unity rebuild.

## Open ideas (not decided)

- **Milestone bonuses** for long streaks (5: +100, 10: +250, 15: +500, 20: +1,000).
- **Rising helper prices** within a run, if strong players end up with too many coins.
- **Trophy shelf:** one slot per hand type, filled on your first perfect find.
- **Decoy tables in Score mode:** tables that look like a Flush or Straight but aren't, so players must remember the face-down cards.
- **More boosters:**
  - Calm start: table shown while memorizing in stage 1
  - Second chance: first bust forgiven
  - Wider margin: bust line 5 lower
- **Custom icons** instead of emoji, which look different on iPhone and Android.
- **A guided first run** for players who don't know poker hands.
