# Design Doc (GDD) — My Favorite Fish in the Sea

_Type:_ Game (GDD)  _Size:_ Small  _Last updated:_ 2026-12-05
_Fish:_ **Gilligin** (goldfish).  _Deadline:_ Christmas — ship by **Dec 23** (Dec 24 buffer). Surprise gift for one player on iPhone.

## 1. Pitch & Fantasy
"It's a cozy pixel Tamagotchi where you care for a goldfish so that you feel like the best fish mom — and it pays you back in real rewards."
Origin: her own words — couldn't have a dragon, so "a goldfish that gives me money," and she'd "give it the best food and take the best care of it."

## 2. Pillars
1. **Cozy care** — checking on the fish feels warm, never like a chore.
2. **Real rewards** — coins become real coupons Dean fulfills.
3. **Personal** — inside jokes, her style, her colors; made for her alone.

## 3. Core Loop
Check in → feed + clean (daily needs) → fish happy → coins (idle + care + play) → buy better food / tank upgrade / coupon → Dean gets alerted → come back tomorrow.
Optional grind: physics-ball play, word mini-game rounds.

## 4. Risk Register (build top-down)
| # | Risk | U | I | Risk | How we'll prove it | Status |
|---|---|---|---|---|---|---|
| 1 | Godot 4 web export runs smoothly as iPhone home-screen app (load, touch, audio, FPS, storage) | 4 | 5 | 20 | Tiny Godot build with fish + ball physics + save → GitHub Pages → test on iPhone, Add to Home Screen | Untested |
| 2 | Coin pacing: rewards reachable but affordable for Dean | 4 | 4 | 16 | Spreadsheet sim of days-to-each-coupon; tuning panel | Untested |
| 3 | Discord alerts + save backups work from the web build without leaking the webhook | 3 | 4 | 12 | Test send from iPhone build; decide proxy vs. private hosting (see §14) | Untested |
| 4 | Care loop is cute enough to check daily | 3 | 4 | 12 | Greybox tank + feed/clean + ball; Dean plays 3 days | Untested |
| 5 | Progress never lost (Safari storage wipe) | 2 | 5 | 10 | Local save + Discord backup + hidden restore import | Untested |
| 6 | Two mini-games (word + peg) built in time | 4 | 2 | 8 | Build one first; second is first cut if behind | Untested |

## 5. Mechanics
- **Needs:** Hunger + Dirt meters decay over real time (tunable rates). Happiness derived from them.
- **Diegetic care (no care buttons):** feed = pick up the food box from the cottage shelf, drag over the water and shake (wiggle) to sprinkle; clean = tap junk items that spawn in the tank; ball = an object in the scene she grabs and drops in.
- **Coins:** idle rate × happiness × food multiplier × tank multiplier; plus care-action and play bonuses; word game payouts (daily puzzle + paid extra rounds).
- **Food shop:** tiers, top tier = "the best food." Better food → more happiness + coin multiplier.
- **Tank upgrades:** plastic bag → small bowl → big bowl → small tank → big tank → cottagecore tank. Raises coin rate, visible progress.
- **Physics ball:** tap/flick ball in tank, fish interacts → happiness + small coins.
- **Death & revive:** neglect too long → dies (alert Dean). Revive costs coins (% of coins and/or growing flat price, maybe tank/food tier loss — tunable). **Bought coupons are never lost.**
- **Coupon shop:** first coupon costs **1000 coins** (starting value); prices escalate per repeat purchase (tunable).
  attention → 1 picture → $5 → drugas → 1 spicy picture → whatever you want → something I don't want to do.
- **Skins:** Gilligin has multiple skins, starting with normal gold. (How she gets more — TBD.)
- **Alerts to Dean (Discord):** any purchase; coins nearing a big purchase (so he can prepare); level-ups / big upgrades (tank tier, food tier); fish died / revived; daily save backup.
- **Dragons (recurring theme):** she loves dragons — add *How to Train Your Dragon*-style nods **often**: dragon plush on the shelf, dragon tank ornament, dragon-fin fish skin, dragon-themed coupon art, "you can't ride a dragon" joke. Use our own original art (fan nods, not copied HTTYD assets).
- **Word game (Wordle-style, built first):** one free daily puzzle, big payout scaled by fewer guesses. Hint button at top reveals one letter — one purchase per day (coins). Fail → Gilligin looks sad + a very small consolation payout. Answers: hand-picked common-word list + **special words** (inside jokes like "drugas", dragon/fish/book/dog words) — any length, bonus coins + celebration + ping Dean. Valid guesses: large public-domain word list (e.g. ENABLE); special words always valid. Exactly **one puzzle per day** (no extra rounds). Guesses = word length + 1 (5→6, 6→7; tunable). New day unlocks at **4:00 AM** her local time (tunable). **Dean can schedule the next days' words manually** (schedule file date → word, plus a `tools/` script to set & publish).
  - **Games book (decided 2026-12-05):** PLAY opens a pixel book (layout C): book on top, keyboard on a wooden tray below, live tank strip at the bottom where Gilligin reacts. Contents page lists games (Daily Word, Peg Pop later); tapping one turns the page (smooth 3D turn from the spine, 380 ms, 100% curl shading, more curl than the mockup). Ribbons: red = back to contents, purple X = close. Tiles: high-contrast green/yellow/grey on paper. Mockup: `docs/mockups/word-book-mockup.html`.
  - **Word page header:** "?" (how to play) left · **Wordle** title centred, a bit lower · **Hint** button top right (40 coins, once a day, greys out after use). Stats button removed from the header (stats stay on the blue ribbon).
  - **After solving:** the finished board stays on the page with a "Next word in 6h 12m" countdown; reopening shows it until 4 AM.
  - **Special word celebration:** confetti in the book + Gilligin happy spin + a custom message per word (Dean writes them, e.g. "DRUGAS!! 🐉").
  - **Coins (starting values, tunable):** win = 120 + 40 per unused guess; loss = 10; hint costs 40; special word ×2.
- **Rotating compliments (this project only):** lots of little compliments that rotate, shown in free-text spots around the game (e.g. under the countdown, on the contents page, in Gilligin's bubbles). One list in `design/compliments.json`, picked at random without repeats until the list runs out. Dean decides which spots get them and writes or approves the lines.
- **Peg mini-game (Peggle-style):** aim & shoot a ball through a peg board for coins. Original version (our own art/board), fits the physics-ball theme. Added 2026-12-04 — with Christmas deadline, word game vs. peg game priority TBD.

## 6. Controls & Hotkeys
Touch-first (iPhone). Desktop hotkeys for Dean's testing: F1 tuning panel, R reset save, T time-skip, F3 FPS. Hidden on-phone admin gesture → tuning/restore.

## 7. Engagement
Daily: needs + daily word puzzle + idle coins waiting. Session: grind ball/word rounds toward next coupon. Long: tank tiers + top coupons. No dark patterns — death is recoverable, rewards are permanent.

## 8. World
One tank screen. 2D layout mockup in `docs/mockups/` before art.

## 9. UI Flow
Tank (main) → Food shop / Tank upgrades / Coupons / Word game. Details in `UI-Reference.md` after mockup variations.

## 10. Art & Audio
Medium-detail pixel art, cottagecore with slight alt edge, bookish + animal touches. Green palette, accent `#7FFF00`. Pipeline: placeholders at final size → free itch packs (Christmas build) → Dean's own art (post-Christmas update).

## 11. Tech
Godot 4 (Compatibility renderer, single-threaded web export, PWA) → GitHub Pages. Save: local (user://) + daily/event backup to Dean's Discord as a file; hidden restore import. Alerts: Discord webhook. Tuning: data file + reusable `_Studio/05-Library/godot` tuning panel.

## 12. Milestones
- **Wk 1 (Dec 4–10):** this doc, mockup, **iPhone test (risk 1)**, tank + feed/clean + coins + save + alerts.
- **Wk 2 (Dec 11–17):** food shop, tank upgrades, coupons, death/revive, ball, word game.
- **Wk 3 (Dec 18–23):** art packs, polish, tuning, playtest, buffer.
- **Post-Christmas:** Dean's custom art, maybe decorations.

## 13. Out of Scope
Multiple fish, fish growth stages, decorations (maybe later), extra mini-games, accounts, social, in-app real payments (Dean pays rewards manually).

## 14. Open Questions
- Webhook safety: GitHub Pages on a free account needs a **public** repo, and bots scrape Discord webhook URLs from public code. Options: tiny free Cloudflare Worker proxy holding the secret, or build-time injection with only the export published. Decide before risk 3.
- Coupon escalation curve; prices of coupons after the first.
- How skins are unlocked (buy with coins? milestone rewards?) and which skins.
- Dean's extra style ideas (coming later).
