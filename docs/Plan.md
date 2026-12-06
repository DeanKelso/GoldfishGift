# Plan — My Favorite Fish in the Sea

Living checklist. Small pieces (≈ 15–60 min, one clear result). `[x]` done & checked by Dean · `[~]` in progress · (Claude) / (Dean) / (Both).
Design: [Design-Doc.md](Design-Doc.md) · UI: [UI-Reference.md](UI-Reference.md) · Decisions: [Decision-Log.md](Decision-Log.md)
Deadline: **ship Dec 23** (Dec 24 buffer).

**Now:** Meters + mood + murk (waiting on Dean's meter refs) · Dean playtests SHOP + COUPONS (S / C, F3 → Shop/+1000 coins) · Dean playtests the new book · Dean drags room objects where he wants them · Dean playtests idle + junk · Dean's open M2 items (compliments, special words, phone save test)
**Next up:** iPhone test (Dean) · needs logic + sprinkle feel

## Mockups
| Mockup | What | Link |
|---|---|---|
| v1 tank screen (3 layouts) | First layout options A/B/C | [file](mockups/tank-screen-mockup.html) · [live](https://claude.ai/artifact/59VZwcLHPGNtApnSDePWba) |
| **v2 layout editor (current)** | Magikarp split + cottage room; Dean's saved layout | [file](mockups/tank-screen-v2.html) · [live](https://claude.ai/artifact/8iHhz6mjDYDWJtSkwcoiRQ) |
| **Games book + word game (C chosen)** | Book menu, page turn, word page + keyboard tray | [file](mockups/word-book-mockup.html) · [live](https://claude.ai/artifact/EYezPMCShiHLPcfTyX7fnH) |
| **Shop + coupons box (A/B/C)** | Book shop tab / counter + coupon box / ladder + coupon book | [file](mockups/shop-coupons-mockup.html) · [live](https://claude.ai/artifact/AYEYYze1VpzYpoM9ZguyNg) |

---

## M0 — Design (done)
- [x] (Both) Interview + 1-page design doc + risk register
- [x] (Claude) v1 + v2 mockups; (Dean) saved layout v2
- [x] (Both) Word game rules decided

## M1 — Prove it runs on iPhone (risk 1)
Mockup: v2 layout (greybox only, no art)
- [x] (Claude) Godot 4.7 project skeleton, feature folders, `.gitignore` — done when: opens in editor, runs empty scene
- [x] (Claude) `git init` + first commit + pre-commit hook running quick tests — done when: commit blocked on a failing test
- [x] (Claude) GUT tests + `tools/test.sh` copied from studio library — done when: suite runs < 10 s
- [~] (Claude) Install tuning panel from library (enabled in project.godot) — done when: F3 opens it
- [ ] (Dean) Open project in Godot, press F3 — confirm panel opens
- [x] (Claude) Word logic test-first: guess scoring (green/yellow/gray, repeated letters) — done when: tests pass
- [x] (Claude) Word logic: any length, guesses = length + 1, win/lose state
- [x] (Claude) Day logic: 4 AM rollover, one puzzle per day, schedule (date → word) + random fallback
- [x] (Claude) Load schedule from `design/words/schedule.json`
- [x] (Claude) Hint logic: reveal one letter, once per day; payout by guesses + tiny fail payout (tunable)
- [x] (Claude) Word lists: 166 hand-picked answers + ENABLE valid guesses (80k, 3–8 letters) + special words — rebuild with `python tools/build_words.py <enable1.txt>`
- [x] (Dean) Review `design/words/answers.txt` (cut any you dislike) and add sayings to `special.json`
- [x] (Claude) Minimal tank scene: Gilligin greybox swimming in v2 layout (tap water to call him; fish knobs on F3)
- [x] (Dean) Run it in Godot (F5), tap the water, press F3 and try the `fish/*` knobs
- [x] (Claude) Screen rebuilt as real nodes in `src/main.tscn` + `src/ui/theme.tres` (drag in editor; room/tank/dragon preview live)
- [x] (Claude) Fix: Photo/MENU overlap, tank gap on right
- [ ] (Dean) Open `src/main.tscn`, move things around, F5 to check
- [x] (Claude) Save/load to `user://` + survives reload (autosave 10 s + on app hide, `.bak` fallback)
- [x] (Claude) Web export preset (Compatibility, no threads, PWA, word files included) — `sh tools/export_web.sh`; runs in browser, no errors
- [x] (Dean) Approve creating GitHub repo + GitHub Pages — repo: https://github.com/DeanKelso/GoldfishGift (public)
- [x] (Claude) Deploy to GitHub Pages (`sh tools/deploy.sh`) — live: https://deankelso.github.io/GoldfishGift/
- [x] (Dean) Test on your Android: load time, FPS, touch, reload keeps save — works (2026-12-05); save looks OK but not really testable yet (recheck once coins exist in M2)
- [ ] (Dean) Test on an iPhone: Safari + Add to Home Screen, FPS, touch, audio, save after closing
- [ ] (Both) Gate: iPhone OK → continue · not OK → rethink platform

## M2 — Word game playable
Mockup: [games book v2, layout C](mockups/word-book-mockup.html) · Design: Design-Doc §5 Word game · All UI as editable scenes (studio UI-UX rule)
Riskiest first: the page curl (shader + speed on phone), then the scenes.
- [x] (Claude) Games book mockups A/B/C → (Dean) picked C; v2 book look + page turn; tile contrast up
- [x] (Claude) Coins in save + coin counter on the info card (test-first) — `Wallet` earn/spend done; coins start flowing once the board is hooked up
- [ ] (Dean) Save test on your phone: earn coins, close the app, reopen, coins still there
- [x] (Claude) Word + book tuning knobs on F3 (word/* show up once the board uses them): `word/win_base` 120, `word/bonus_per_spare` 40, `word/loss_payout` 10, `word/hint_cost` 40, `word/special_mult` 2, `book/turn_ms` 380, `book/curl_shade` 1.0, `book/curl_amount` — done when: change on F3 applies instantly
- [~] (Claude) **Page-curl spike** (risk) — built: `src/book/page_curl.gdshader` + `page_turner.tscn`, stills look right (`godot -s tools/snap_book.gd`); waiting on your Android check: page rendered in a SubViewport, curl shader with curl/shade knobs — done when: smooth turn both ways at 60 FPS on your Android
- [ ] (Dean) Tune the curl on F3 until it feels like the GIF
- [~] (Claude) Games book scene `src/book/games_book.tscn` (first version in: PLAY / P opens it, ribbons, tabs, contents page; book polish still to do) (cover, tabs, ribbons, bookmark, page) + `contents_page.tscn` with `game_row.tscn` rows; opens from PLAY, closes with X / Esc — done when: you can drag/rename everything in the editor
- [x] (Claude) Word page `src/word/ui/word_page.tscn` + `tile.tscn`: tiles sized to word length (3–8), flip reveal, shake on bad word, colours from `theme.tres`
- [x] (Claude) Keyboard tray `keyboard_tray.tscn` + `key.tscn`: keys coloured by result, physical keyboard (letters, Enter, Backspace, Esc)
- [x] (Claude) Page header: "?" left, **Wordle** title centred, Hint button top right: costs coins, once per day, greyed when used/can't afford
  - Hint (Dean 2026-12-05): **ghost letter** shows faintly in its column on every row not yet guessed; you still type it. Button reads "Hint 40"
  - "?" (Dean): **small paper card** over the page, 3–4 lines + colour key, tap anywhere / Esc to dismiss (`help_card.tscn`)
- [x] (Claude) Hook up to today's puzzle: resume mid-game after reload, finished state, 4 AM new day (+ coins paid once, saved)
- [x] (Claude) Win/lose: coins pop, Gilligin happy hop / sad tilt in the tank strip; special word = bigger celebration
  - Order (Dean): tiles bounce + "+N" flies to the coin counter + message → after `word/finish_close_ms` (2200) the **book closes** → Gilligin hops / tilts sad / spins (special: + confetti). Special message from `special.json` `message` field
- [x] (Claude) Solved state: finished board + "Next word in …" countdown until 4 AM
- [x] (Claude) Compliments system: `design/compliments.json` + picker (no repeats until all shown, seen list saved) + a `ComplimentLabel` node you can drop into any scene
  - Spots (Dean): under the countdown, contents page footer, after the win/lose message. Claude drafts ~40 starter lines
- [ ] (Dean) Edit `design/compliments.json` (Claude drafted 40) + rewrite the `message` lines in `design/words/special.json` (placeholders)
- [x] (Claude) "Daily word ready!" badge on PLAY
- [x] (Claude) `tools/set-word.ps1 <date> <word>` — schedule a word and publish
- [ ] (Dean) Open the book/word scenes, move + rename things, F5 to check
- [ ] (Dean) Write special words list (sayings, dragon/fish/book/dog words)
- [ ] (Dean) Play 3 daily puzzles → eval scorecard
- [x] (Claude) **Playtest fixes round 1** (Dean's notes 2026-12-05):
  - [x] Back ribbon → small caret bottom-right of the page (hidden on games list); Close ribbon stays
  - [x] Top tabs → bigger, wider bookmark tabs with rounded tops, tucked behind the page (ref `docs/Ref/book.png`)
  - [x] Click anywhere off the book (and off the keyboard) closes it
  - [x] Hold Backspace to keep deleting (physical + on-screen; `word/repeat_delay_ms`, `word/repeat_rate_ms`)
  - [x] Delete animation: little shake on that tile, letter shrinks + fades (`word/delete_ms`)
  - [x] Keyboard slides up from the bottom (and back down) (`book/tray_slide_ms`)
  - [x] Bug: spamming Enter walked the tiles out of frame (shakes stacked)
  - [x] Tooltips dark grey with white text
  - [x] F3 → Debug → "Reset today's Wordle" (keeps coins)
  - [x] (Dean) Playtest the fixes in Godot

## M3a — Care loop + economy core
Design: Design-Doc §5 (interview 2026-12-05). Riskiest first: pacing (risk 2), then sprinkle feel, then the rest.
- [x] (Claude) **Coin pacing sim** (risk 2): `design/economy/*.json` (income, coupons, food, tanks) + `tools/pacing_sim` prints days-to-each-coupon for a "2 visits + daily word" player — report in [Pacing.md](Pacing.md); run `python tools/pacing_sim.py`
- [x] (Dean) Review pacing table, adjust prices/rates (extra games shrunk; coupons kept)
- [x] (Claude) Needs logic test-first: hunger (~12 h), dirt (~24 h), happiness, fainting, junk due, offline catch-up (`src/care/needs.gd`, live from `design/economy`; F4 skips 1 h, F3 → Debug → Feed + clean)
- [ ] (Dean) F5, press F4 a few times: meters fall, mood goes okay → sad; Feed + clean resets
- [ ] **NEXT: Meters + mood + murk** (finishes M3a) — UI-Reference "Meters + mood + murk"
  - [ ] (Dean) Send meter references (pixel meters / HUD styles you like)
  - [x] (Dean) Murk ref: `docs/Ref/murky-water.png`, dirty water = **darker, more green, some browns** (2026-12-06)
  - [ ] (Claude) 2–4 mockup variations: info-card meters (food, sponge, heart icons; Play bar becomes the heart) + clean → dirty water strip at 0/50/100% dirt → Dean picks
  - [ ] (Claude) Murk test-first: water colour from `clean` (palette tokens for clean / murky green / brown, curve + strength knobs `murk/*` on F3), drawn in tank_view
  - [ ] (Claude) Mood in motion: sad = slower, droopier swim; happy = perkier (knobs `mood/*`), from Needs.happiness
  - [ ] (Claude) Meters as editable scenes (`src/ui/meter.tscn`), shared Theme, swappable icon art
  - [ ] (Dean) Playtest: F3 → Needs → Clean to 0 / Everything to 0 / Ball → Play to 0
- [x] (Claude) Food box: pick up from shelf, drag over water, wiggle to sprinkle; Gilligin chases + eats until full; leftovers rot → junk (`src/care/`, knobs under `food/` on F3, `care.json` food_per_flake / full_at / junk_per_leftover_flake)
- [ ] (Dean) Tune sprinkle feel on F3
- [x] (Claude) Junk: grime + rare silly items (+ rare unlock junk, e.g. present), spawn tied to dirt, tap to clean, pays once — `src/care/junk.gd`, `design/economy/junk.json`
- [ ] (Dean) Playtest junk: F3 → Junk → Spawn 5 / Spawn a present, tap them; tune `junk/*` knobs + weights in junk.json
- [x] (Claude) Fix: Wordle board shrank on win (Dean's note) — room for countdown + compliment always kept
- [x] (Claude) Idle coins + offline earnings (cap ~12 h) — Design-Doc §5 (Dean 2026-12-05):
  - [x] Rules test-first (`src/economy/idle.gd`): rate × happiness × food × tank; offline capped 12 h; away coins split into bubbles (~5 each, max 12); rare pile bonus (chance + size in `care.json`)
  - [x] Coin bubbles drift through the water, tap to pop → coins fly up; saved until popped
  - [x] Rare coin pile on the sand, tap to collect
  - [x] Live idle: whole coins pop "+1" from Gilligin to the counter
  - [x] F3 debug: "Away 8 hours" (makes bubbles), knobs under `idle/`
- [ ] (Dean) Playtest idle: F3 → Idle → Away 8 hours / Coin pile now, pop bubbles; tune `idle/*` knobs + care.json bubble/pile numbers
- [x] (Claude) Fix: "Daily word ready" stuck on after Wipe save (book kept the old state)
- [x] (Claude) Max junk per tank tier (`tanks.json` max_junk)
- [x] (Claude) **Gold poop** (replaces feed tips): after eating he poops gold nuggets that sink; tap = coins. Grime pays 0; rare items + gold poop pay. Count rare finds for the collection list
- [ ] (Dean) Playtest gold poop: feed him (or F3 → Gold → Poop a full meal now), tap nuggets; tune care.json feed_pay_full / poop_delay_secs / nugget_value + `junk/gold_*`
- [ ] **Book rework** — structure: [book-and-room-structure.md](mockups/book-and-room-structure.md)
  - [x] (Claude) Structure plan: BookRig (only thing that moves) → Spread (2 pages, left hangs off screen) → RightPage holds all content
  - [x] (Dean) Book art: code-drawn for now (`src/book/book_art.gd`, refs are style only)
  - [x] (Claude) Regression test first (`test_book_layout.gd`): parts move together on raise; right page on screen, left page off; ribbons/tabs on the edges at 3 screen sizes
  - [x] (Claude) Rebuild GamesBook to the structure; raise = BookRig only
  - [ ] (Dean) Playtest the book
- [x] (Claude) Room objects as real nodes Dean can drag in the editor: Window, Shelf (+Books), Plant, Figurine (now drawn in code); FoodBox home = wherever it's dropped
  - [ ] (Dean) Drag/resize them in main.tscn (Room > Window, Shelf > Books, Plant, Figurine, DragonPlush, FoodBox)
- [ ] (Claude) Games payout rule: one big daily win + small repeat wins (shared helper for all games)
- [x] (Claude) Death (faint after ~24 h at zero hunger) + revive (~20% coins, nothing lost) — Dean 2026-12-06:
  - [x] Faint rule (already in `needs.gd`)
  - [x] Revive rules test-first (`src/care/revive.gd`): cost = round(coins × revive_coin_share), 0 coins = free; wakes with hunger revive_wake_hunger (25); tiers/coupons/unlocks untouched
  - [x] Fainted look: belly-up near the surface, X eyes, pale, slow bob (knobs `faint/*`)
  - [x] Tap him → revive card ("Revive for N coins") → he flips back, hungry, she feeds him
  - [ ] (Dean) Playtest: F3 → Needs → Faint now, tap him, revive, feed
- [x] (Claude) SHOP + coupons box mockups (3 variations) — [live](https://claude.ai/artifact/AYEYYze1VpzYpoM9ZguyNg)
  - [x] (Dean) Picked **D**: shop in the book (Shop tab) with B's cards; coupons page in the book as ticket cards
- [~] **SHOP + COUPONS build (mockup D)** — built 2026-12-06, waiting on Dean's playtest: [live](https://claude.ai/artifact/AYEYYze1VpzYpoM9ZguyNg) · `docs/mockups/shop-coupons-mockup.html` · UI-Reference "Shop + coupons box". Shop and coupons live **inside the games book** at its current size (BookRig anchors 0.05–0.91 × 0.2–0.76, don't resize it); compact insides.
  - [x] (Dean) Answers (2026-12-06):
    - **Coupons need a confirm** ("Buy *Dragon movie night* for 800?" Yes / No). **Tiers buy straight away** on tap.
    - Feedback on every buy: **confetti + Gilligin spin + coins fly *out* of the counter** to the card.
    - **No pip-tapping** for now (pips just show progress).
    - **My coupons shows the date** each was bought (so store `{name, unix}`; approved).
    - Maxed track (Dean didn't specify, so **Claude's call — review**): the card shows the top tier with "All done ✓" in place of the Buy button.
  - [x] (Claude) **Rules test-first** `src/economy/shop.gd` (plain static class, data built in tests, never the live JSON):
    - `next_tier(tiers, at) -> Dictionary` (empty when maxed); `buy_food(g, tiers)` / `buy_tank(g, tiers)` → spends price via `Wallet.spend`, tier += 1, returns `{ok, reason}` (`"poor"`, `"maxed"`); never skips a tier, never goes negative
    - `coupon_price(base, times_bought, rise)` = round(base × (1 + rise)^n) (Compliment 300 → 375 → 469)
    - `buy_coupon(g, name, coupons_cfg)` → spends, appends to `g.coupons_bought`, returns `{ok, price, reason}`; `times_bought(g, name)`
    - Bought coupons are never removed (revive + wipe-tests already assume this). Store each buy as `{name, unix}` (Dean OK'd) so My coupons can show dates (old saves have none, so it's safe; migrate plain strings in `from_dict`)
    - Save round-trip test for tiers + bought list
  - [x] (Claude) After a tier buy: `main._reload_economy()` so needs/idle/junk/gold use the new multipliers at once (tank art change waits for M5)
  - [x] (Claude) **Shop page** `src/shop/ui/shop_page.tscn` (editable scene, shared Theme): plaque "Shop", then two `upgrade_card.tscn` instances (Food, Tank) stacked
    - `upgrade_card.tscn`: header (name + 6 pips), now-box → next-box (name + effect lines from the tier data: food "hunger ×, gold ×"; tank "coins ×" + unlocks/decor spots), big lime Buy · price (greyed when she can't afford it). Text editable in the Inspector; effect lines built from data
  - [x] (Claude) **Coupons page** `src/shop/ui/coupons_page.tscn`: plaque "Coupons", Buy / My coupons toggle, 2-column grid of `coupon_ticket.tscn` (dashed paper ticket: name, price, Buy; "×N" chip when bought before; far-off ones faded), scrolls past ~10. My coupons = everything ever bought, kept forever
  - [x] (Claude) **Book wiring**: book tab "Shop" opens the Shop page. SHOP nav button = `GamesBook.open_to("shop")`, COUPONS nav button = `open_to("coupons")` (`main._on_nav` currently only prints). Page turn like the games pages, Back/Close ribbons work. Hotkeys: S = shop, C = coupons (shown in the UI per Controls-Hotkeys). Esc closes
  - [x] (Claude) Layout regression test (like `test_book_layout.gd` / `test_word_page_fit.gd`): both cards fit the page, and ≥ 8 tickets fit before scrolling, at 3 screen sizes
  - [x] (Claude) F3 debug: "Shop/+1000 coins", "Shop/Reset tiers + coupons". Snap scenario `tools/scenarios/shop.gd` + devshots (shop page, coupons page, after a buy)
  - [x] (Claude) Coupon buy → note for the M4 Discord ping (hook point only, no network yet)
  - Claude's calls — review: shop page footer dropped to fit iPhone SE height (hotkeys are in the nav/tab tooltips); tickets have a solid border, not dashed; My coupons date reads "Dec 6, 2026", old buys say "long ago"; book tabs are Shop / Games / Coupons ribbon bookmarks (Dean), open page pulled up; buy spin waits for the book to close; Back caret on shop pages goes to the games list
  - [ ] (Dean) Playtest: buy food/tank tiers, buy coupons, check the prices rise 25%, check the text reads on the phone
- [x] **Ball** (unlocks at Small Bowl) — built 2026-12-06, Dean OK'd (added F3 Ball/Play to 0) — Dean 2026-12-06 · Design-Doc §5 Physics ball
  - Decided: ball is **always in the tank** once the Small Bowl is bought (drops in with a splash at the buy). **Gilligin chases it on his own** now and then and nose-bonks it; **swiping the ball flicks it** (tap elsewhere still calls him). Physics **between buoyant and full bounce**: floats up to the surface and bobs, but bonks/flicks knock it underwater, off the glass and sand (floatiness = a knob). Happiness gets a new **play** part (heart meter). Tips: care.json `ball_tip` 2 per bonk, `ball_daily_cap` 20/day, resets at the 4 AM day.
  - [x] (Claude) **Play rules test-first** (`needs.gd` + needs.json): `play` 0..100 in the save, +`play_per_bonk` (8) per bonk, fades to 0 over `play_fade_hours` (8) incl. offline catch-up; happiness = hunger + clean + play weighted (`happy_weight_play` 0.3), play only counts once the ball is unlocked (bag tank isn't punished)
  - [x] (Claude) **Ball tips test-first** (`src/care/ball_tips.gd`): bonk pays `ball_tip` × tank coin_mult until `ball_daily_cap` that day; new day (4 AM) resets; saved
  - [x] (Claude) **Ball motion test-first** (`src/tank/ball_motion.gd`, plain class, sim step): buoyancy pulls up when under the surface, water drag, bounce off glass/sand/surface, surface bob; never leaves the water rect; `kick(v)` for bonks + flicks. Knobs `ball/*` on F3: buoyancy, drag, bounce, bob_px, bonk_force, flick_mult, radius
  - [x] (Claude) **Gilligin chase**: when idle (not eating, no flakes, not fainted) he heads for the ball every `ball/chase_gap_secs` (6–14 s random) or right after a flick; touching it = bonk (kick away from his nose) → tip "+2" pops, play +8. Food always wins over the ball
  - [x] (Claude) **Flick**: swipe that starts on the ball throws it with the swipe speed × `ball/flick_mult`
  - [x] (Claude) Placeholder ball art (code-drawn, size/pivot match final; swappable via asset id)
  - [x] (Claude) Heart meter: a third bar "Play" on the info card next to Hunger/Clean (hidden until unlocked; proper pixel meters come with the meters task)
  - [x] (Claude) F3: "Ball/Unlock (small bowl)", "Ball/Kick it", "Ball/Reset today's tips"; snap scenario `ball` + devshots
  - Claude's calls — review: ball's water line is 26 px below the tank top (`ball/surface_y`) because the tank clips its top edge; he bonks it from just under that line (`ball/bonk_reach` 24); a plain tap on the ball pokes it up; the ball drops in once the book closes after buying the Small Bowl; play starts full (100) so unlocking never drops his mood
  - [x] (Dean) Playtest + tune `ball/*` knobs and play numbers: F3 → Ball → Unlock (small bowl), swipe the ball, watch him bonk it
- [ ] (Dean) Playtest M3a

## M3b — Cosmetics
- [ ] (Claude) Decoration spots per tank tier + decorations in SHOP (~150–600): dragon/castle, plants + rocks, book nook, lights + bubbles
- [ ] (Claude) Wardrobe: skins (gold, dragon-fin) + accessories (Christmas hat, crown) layered
- [ ] (Claude) Collection list: very rare finds counted, tap to see; X of a thing unlocks something (10 dragon plushes → dragon decoration)
- [ ] (Claude) Unlocks: dragon-fin from a dragon special word, hat from present junk, crown when everything is maxed
- [ ] (Dean) Playtest M3b

## M3c — More games
Each pays one big daily win + small repeat wins.
- [ ] (Claude) **Dragon sky game** (original area-capture: a little dragon flies lines across a cloudy sky to claim it, storm clouds as enemies) + **local** top-10 highscores — rules/feel interview first
- [ ] (Claude) Word search (themed words, reuses word lists)
- [ ] (Claude) Peg Pop (original peg-board shooter)
- [ ] (Dean) Playtest M3c

## M4 — Alerts + safety (risks 3 & 5)
- [ ] (Both) Decide webhook safety: Cloudflare Worker proxy vs. hidden injection
- [ ] (Dean) Make private Discord server + webhook
- [ ] (Claude) Alerts: purchase, near big purchase, level-up/big upgrade, died/revived, special word solved
- [ ] (Claude) Daily save backup to Discord + hidden restore import
- [ ] (Dean) Test alerts arrive on your phone

## M5 — Art + polish
- [ ] (Both) Find free itch.io packs (cottagecore, aquarium, pixel UI)
- [ ] (Claude) Asset manifest + swap placeholders for packs
- [ ] (Claude) Gilligin gold skin + skins system (1 skin for launch)
- [ ] (Claude) Dragon nods: shelf plush, tank ornament
- [ ] (Claude) Juice: splashes, coin pops, sounds
- [ ] (Claude) Home-screen icon + splash "Your goldfish is waiting"

## M6 — Ship
- [ ] (Dean) Full playtest on iPhone, 2 days of real play
- [ ] (Claude) Fix list from playtest
- [ ] (Dean) Schedule first 7 days of words
- [ ] (Dean) Make the QR code gift card
- [ ] (Both) Final deploy 🎁

## Parking lot
- Dean's custom pixel art update
- More skins (dragon-fin skin!), tank decorations
- Fish name/skin choices for her
