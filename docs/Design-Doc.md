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
- **Needs (decided 2026-12-05):** she checks in **~2× a day**. Hunger lasts ~12 h at basic food, dirt builds slower (~24 h). Happiness comes from hunger + dirt + ball play. Shown as 3 small pixel meters on the info card (food, sponge, heart) **plus** Gilligin's mood/motion and water murkiness.
- **Diegetic care (no care buttons):** feed = pick up the food box from the cottage shelf, drag over the water, **wiggle side to side** — each direction change over water drops a pinch (knobs: sensitivity, flakes per shake, sink speed). Gilligin eats until full; **uneaten flakes sink and become junk**. Clean = tap junk: mostly grime (poop, algae, old flakes) that pays nothing but keeps him happy, + rare silly items (sock, boot, tiny dragon toy) that pay a bonus; spawn tied to dirt; junk drifts through the water; max junk grows with the tank. **Gold poop (Dean 2026-12-05):** a little after eating, Gilligin poops gold nuggets that sink to the sand; tapping one pays its coins (more food eaten = more gold). Ball = an object she grabs and drops in.
- **Coins — income mix (Dean):** **games ~60% · care ~30% · idle ~10%**. Target ≈ 330 coins/day from a normal day of play (word ≈ 200) → a cheap coupon every ~3–5 days, big ones need saving.
  - **Games:** each game pays **one big win per day**, then a small payout for every later win.
  - **Care:** pays only when needed — feeding pays through **gold poop** by how much he ate (full fish = 0); only gold poop + rare junk pay; ball bonks pay a tiny tip with a daily cap.
  - **Idle:** rate × happiness × food × tank multipliers; **earns offline, capped at ~12 h**; away coins wait in the tank as **coin bubbles that drift around** until she taps to pop them (never lost); now and then a **coin pile** lies on the sand as a rare bonus. While she's playing, idle coins pop a small "+1" from Gilligin up to the counter (Dean, 2026-12-05).
- **Food shop:** **6 tiers, matching the tanks**; top tier = "the best food." Better food → hunger lasts longer, feeding pays more, more happiness.
- **Tank upgrades (do all three: coins + unlocks + space for cosmetics):** starting ladder, all in a data file —
  bag (feed + clean) ×1.0 → small bowl (**ball**) ×1.2 → big bowl (1 decor spot) ×1.4 → small tank (+2 decor spots) ×1.7 → big tank (2nd toy / skins) ×2.0 → cottagecore tank ×2.5. Bigger tank = dirt builds slower + idle pays more.
- **Physics ball (Dean 2026-12-06):** always floating in the tank once the Small Bowl is bought. Gilligin chases and nose-bonks it on his own; she can swipe it to flick it. Floats up and bobs, but bonks/flicks knock it underwater and off the glass/sand (between buoyant and full bounce, tunable). Bonks raise a **play** meter (part of happiness, fades over hours) and pay tiny tips (2/bonk, 20/day cap).
- **Death & revive (soft):** after ~24 h at zero hunger he **faints** (belly-up). Revive ≈ 20% of her coins; **no tiers lost**; Dean is pinged. **Bought coupons are never lost.**
- **Cosmetics (in for Christmas, Dean 2026-12-05):** placeholder art, swappable IDs.
  - **Decorations:** **fixed spots per tank tier** (tap a spot → pick an item); bought with coins, **~150–600** each. Kinds: dragon ornament / castle · plants + rocks · book/reading-nook items (tiny sunken bookshelf, teacup) · lights + bubbles.
  - **Skins (fish body) + accessories (worn on top of any skin)** — **all earned, none bought**; equipped in a **wardrobe** (no skins shop):
    - Normal gold — default skin
    - Dragon-fin — skin, earned by **solving a dragon special word** (Dean schedules it)
    - Christmas hat — accessory, found in a **wrapped present that spawns as rare junk**; tap to open
    - Crown ("royal") — accessory, earned when **everything is maxed** (top tank + top food)
  - **Rare junk can hold unlocks** (presents etc.), so cleaning sometimes gives cosmetics.
  - **Collection list (Dean 2026-12-05):** very rare finds are counted in a collection list she can open; finding X of one thing unlocks something (e.g. 10 dragon plushes → a dragon decoration). Finds are counted from now; list + rewards come in M3b.
- **Shop entry:** **SHOP** button (left of PLAY) and the **coupons box** (right of PLAY). Mockups: Claude proposes 2–4 variations (no refs).
- **Coupon shop:** each coupon has **its own base price**; each repeat buy raises that coupon's price **~25%** (tunable). Starting prices (Dean 2026-12-05, pacing sim to check; ~330 coins/day):
  - Everyday (1–2 days): compliment 300 · attention 400 · snack of her choice 500 · back rub (10 min) 600 · something Dean makes for her 700 · dragon movie night 800
  - Saving (4–30 days): 1 picture 1,300 · $5 1,700 · drugas 2,500 · 1 spicy picture 3,500 · whatever you want 7,000 · something I don't want to do 10,000
- **Skins:** see Cosmetics above.
- **Alerts to Dean (Discord):** any purchase; coins nearing a big purchase (so he can prepare); level-ups / big upgrades (tank tier, food tier); fish died / revived; daily save backup.
- **Dragons (recurring theme):** she loves dragons — add *How to Train Your Dragon*-style nods **often**: dragon plush on the shelf, dragon tank ornament, dragon-fin fish skin, dragon-themed coupon art, "you can't ride a dragon" joke. Use our own original art (fan nods, not copied HTTYD assets).
- **Word game (Wordle-style, built first):** one free daily puzzle, big payout scaled by fewer guesses. Hint button at top reveals one letter — one purchase per day (coins). Fail → Gilligin looks sad + a very small consolation payout. Answers: hand-picked common-word list + **special words** (inside jokes like "drugas", dragon/fish/book/dog words) — any length, bonus coins + celebration + ping Dean. Valid guesses: large public-domain word list (e.g. ENABLE); special words always valid. Exactly **one puzzle per day** (no extra rounds). Guesses = word length + 1 (5→6, 6→7; tunable). New day unlocks at **4:00 AM** her local time (tunable). **Dean can schedule the next days' words manually** (schedule file date → word, plus a `tools/` script to set & publish).
  - **Games book (decided 2026-12-05):** PLAY opens a pixel book (layout C): book on top, keyboard on a wooden tray below, live tank strip at the bottom where Gilligin reacts. Contents page lists games (Daily Word, Peg Pop later); tapping one turns the page (smooth 3D turn from the spine, 380 ms, 100% curl shading, more curl than the mockup). Ribbons: red = back to contents, purple X = close. Tiles: high-contrast green/yellow/grey on paper. Mockup: `docs/mockups/word-book-mockup.html`.
  - **Word page header:** "?" (how to play) left · **Wordle** title centred, a bit lower · **Hint** button top right (40 coins, once a day, greys out after use). Stats button removed from the header (stats stay on the blue ribbon).
  - **After solving:** the finished board stays on the page with a "Next word in 6h 12m" countdown; reopening shows it until 4 AM.
  - **Special word celebration:** confetti in the book + Gilligin happy spin + a custom message per word (Dean writes them, e.g. "DRUGAS!! 🐉").
  - **Coins (starting values, tunable):** win = 120 + 40 per unused guess; loss = 10; hint costs 40; special word ×2.
- **Rotating compliments (this project only):** lots of little compliments that rotate, shown in free-text spots around the game (e.g. under the countdown, on the contents page, in Gilligin's bubbles). One list in `design/compliments.json`, picked at random without repeats until the list runs out. Dean decides which spots get them and writes or approves the lines.
- **More games before Christmas (Dean 2026-12-05):** Peg Pop (original peg-board shooter), Word search (themed words from our lists), and a **dragon sky game** — original area-capture (Andrix's genre, our own name/art/rules): a little dragon flies lines across a cloudy sky to claim it, storm clouds are enemies; **local** top-10 highscores (no backend). Each pays one big daily win + small repeat wins.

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
- **Order:** M0 design → M1 iPhone proof → M2 word game → M3a care + economy → M3b cosmetics + skins → M3c more games → M4 alerts + safety → M5 art + polish → M6 ship. No milestone dates; only the Christmas ship deadline.
- **Post-Christmas:** Dean's custom art, maybe decorations.

## 13. Out of Scope
Multiple fish, fish growth stages, accounts, social, in-app real payments (Dean pays rewards manually).

## 14. Open Questions
- Webhook safety: GitHub Pages on a free account needs a **public** repo, and bots scrape Discord webhook URLs from public code. Options: tiny free Cloudflare Worker proxy holding the secret, or build-time injection with only the export published. Decide before risk 3.
- Coupon escalation curve; prices of coupons after the first.

- Dean's extra style ideas (coming later).
