# Decision Log — GoldfishGift

Newest at top. Especially log reversals ("we changed our mind") — these are the best devlog/blog stories and interview answers.

---

## 2026-12-05 — Page curl built as a shader on SubViewports (Claude's call — review)
- **Decision:** Each book page is its own scene drawn into a SubViewport; a page-curl shader rolls it around a cylinder (fold sweeps from the outer edge to the spine, back of the paper shows, soft shadow on the next page). Going back plays it in reverse.
- **Starting values (yours to tune):** turn 380 ms, shade 1.0 (Dean's), curl radius 0.16 page heights, fold tilt 14° (bottom corner lifts first), shadow 0.08.
- **Small calls:** P opens the book on desktop; back ribbon shows "<" (the "≡" glyph is missing from the font); tank strip between book and nav stays undimmed for Gilligin's reactions.
- **Why:** pages stay normal editable scenes; the curl is one reusable component (candidate for `_Studio/05-Library`).
- **Reversed?** no

## 2026-12-05 — GitHub repo + Pages hosting (Claude's call — review)
- **Decision:** Public repo `DeanKelso/GoldfishGift`; Pages serves a `gh-pages` branch that `tools/deploy.sh` force-pushes with just the web build (master stays source-only, build stays gitignored).
- **Why:** Free Pages needs a public repo; separate branch keeps 40 MB wasm out of master history.
- **Alternatives considered:** private repo (needs paid plan); GitHub Actions build (needs Godot in CI — slower to set up).
- **Reversed?** no

## 2026-12-05 — Layout moved from data file to editable scene (reversal)
- **Context:** Screen was built in code from `design/ui/layout.json` (Dean's layout-editor save). Dean wants to move UI himself in the Godot editor.
- **Decision / change:** Rebuilt as real nodes in `src/main.tscn` with anchor-based (%) positions + shared `src/ui/theme.tres` (PaperPanel, DarkPanel, LimeButton, LightLabel, CoinLabel). Room, dragon and tank are `@tool` so they draw in the editor. Removed layout.json/Layout/Hud.
- **Alternatives considered:** keep JSON + in-game drag editor.
- **Result:** Fixed Photo/MENU overlap and right-side tank gap at the same time.
- **Reversed?** yes — data-file layout replaced by scene layout.
- **Media:** docs/media/screenshots/2026-12-05-scene-nodes-layout.png


## 2026-12-04 — Kickoff decisions
- **Context:** Christmas surprise Tamagotchi-style goldfish game for girlfriend (iPhone).
- **Decision / change:** Godot 4 web export as home-screen PWA on GitHub Pages; rewards are coupons Dean fulfills manually (no in-app payments); Discord for alerts + save backups; fish can die, revive costs coins, coupons never lost; tank upgrades replace fish growth; one mini-game (word game) + physics ball; art = placeholder → free packs → Dean's own.
- **Alternatives considered:** native iOS/TestFlight (needs Mac + $99/yr), plain web stack (loses Godot library), ntfy alerts, itch.io hosting, gentle no-death neglect.
- **Result:** pending risk 1 (iPhone test).
- **Reversed?** no
- **Claude's call — review:** project folder name `GoldfishGift` (working title).

---

## YYYY-MM-DD — <Short title>
- **Context:** what we were trying to do
- **Decision / change:** what we did
- **Alternatives considered:**
- **Result:** worked / didn't — evidence (scores, FPS numbers, playtest quotes)
- **Reversed?** yes/no — if yes, why and what replaced it
- **Media:** screenshots/clips paths
- **Content idea:** blog/video angle (optional)

## 2026-12-05 — Book playtest fixes round 1
- **Decision / change:** Back ribbon replaced by a page caret (bottom-right, game pages only); Close ribbon kept. Top tabs become wide rounded bookmark tabs like `docs/Ref/book.png`. Click off the book closes it. Debug reset of today's Wordle lives on F3 and keeps coins.
- **Claude's call — review:** hold-repeat 350 ms delay / 45 ms rate; delete anim 120 ms; tray slides with the book raise timing (250 ms); clicking the keyboard tray does *not* close the book; tooltips get the dark theme from `main.tscn` (project-wide theme tried and reverted: it restyled the F3 tuning panel badly).
- **Reversed?** no

## 2026-12-05 — Wordle open order
- **Decision / change:** the page turn finishes first, then the book rises and the keyboard slides in together (Dean). Going back is unchanged: keyboard down + book lower + turn all at once (Claude's call — review).
- **Reversed?** no

## 2026-12-05 — Studio test kit installed
- **Decision / change:** replaced the simple `tools/test.sh` + pre-commit with the studio Test Kit (`_Studio/05-Library/godot/test_kit`). Pre-commit = quick checks + tests that use what changed; pre-push = planner-picked tests. `tools/test.sh <name>` still runs single files.
- **Claude's call — review:** `USE_GDTOOLKIT=false` (turning it on means reformatting every script once); no rules guard yet (logic and nodes share `src/` folders).
- **Result:** 98/98 pass. Full run 6.4 s vs 1.9 s before: ~4 s is fixed startup cost (planner + results launches), so it only pays off as the suite grows.
- **Reversed?** no

## 2026-12-05 — M2 finish: hint, help, finish flow, compliments
- **Decision / change (Dean):** hint = faint ghost letter in its column on every unguessed row; "?" = small paper card over the page; finishing = bounce + "+N" flies to the coins, then the book closes and Gilligin reacts (hop / sad droop / spin + confetti for special words); compliments under the countdown, on the contents page, after the win/lose line. Claude drafted 40 starter compliments.
- **Claude's call — review:** "Hint 40" shows the price on the button; tooltips explain why it's grey; compliments' seen-list is saved so no repeats across days; one compliment label serves both "after the message" and "under the countdown"; special-word messages are placeholders without emoji (the pixel font has none); typing closes the help card; countdown doesn't auto-load the next word at 4 AM while the page is open (reopen the book).
- **Knobs added:** `word/finish_close_ms` 2200, `word/ghost_alpha` 0.3, `word/win_bounce_px` 10, `fish/hop_px` 14, `fish/react_secs` 1.2, `fish/sad_secs` 2.5, `fish/sad_tilt` 0.4, `fx/coin_fly_ms` 700, `fx/confetti_amount` 90.
- **Reversed?** no

## 2026-12-05 — Page fit fix, keyboard knob, snapshot tool, lighter hooks
- **Bug:** Wordle page header + bottom cut off. Cause: the page grows both ways past its viewport when content is too tall, and the board sized itself from that grown page, and tile letters had a fixed 24 px font so tiles couldn't shrink. **Fix:** board sizes from the page *area* (viewport), letters scale with tiles (`word/letter_scale` 0.5), min tile 10 px. Regression test `test_word_page_fit` tries 5 book sizes / word lengths / countdown on.
- **Dean:** keyboard a bit lower → `book/tray_drop_px` (Claude's starting value 20 px; applies next time it slides in).
- **Dean:** stop running tests constantly: pre-commit = quick checks only; tests at push, or earlier for big/risky changes (Testing.md §7, library default changed too).
- **Tool:** `sh tools/snap.sh <scenario>` + `tools/scenarios/` (home, book_turn, word_game) replaces the throwaway snap scripts; copied into the studio test kit.
- **Claude's call — review:** hint ghost letters clear once the word is done.
- **Reversed?** PRE_COMMIT_TESTS=true default from earlier today → false.

## 2026-12-05 — M3 interview: care loop + economy rules
- **Decision / change (Dean):** check-ins ~2×/day (hunger ~12 h, dirt ~24 h); income games 60% / care 30% / idle 10%; a coupon every ~3–5 days, big ones need saving; each coupon has its own price, +~25% per repeat buy; soft death (faints after ~24 h at zero hunger, revive ~20% of coins, no tiers lost); offline idle capped ~12 h; games = one big daily win + small repeat wins; care pays only when needed; more games before Christmas; upgrades give coins + unlocks + cosmetic space; tank ladder draft accepted (ball at small bowl); **full cosmetics + skins shop in for Christmas** (was out of scope); shops open from SHOP + coupons box; Claude proposes shop mockups (no refs); wiggle to sprinkle; uneaten flakes become junk; 6 food tiers; junk = grime + rare silly items; ball = flick, Gilligin bonks it; meters on info card + fish mood.
- **Claude's call — review:** the starting numbers (12 h / 24 h / 20% / 25% / tank multipliers ×1.0–×2.5) are guesses for the pacing sim to check.
- **Reversed?** "Decorations — maybe later" (Out of Scope) → in.

## 2026-12-05 — Coupons + cosmetics
- **Decision / change (Dean):** coupon prices accepted as a starting point; cheap everyday coupons added (compliment, attention made cheap, snack, back rub, something Dean makes, dragon movie night). Skins: normal gold, dragon-fin (solve a dragon special word); accessories over any skin: Christmas hat (from a present that spawns as rare junk), crown (everything maxed). All earned, none bought → wardrobe, no skins shop. Rare junk can hold unlocks. Decorations: fixed spots per tank, bought ~150–600; dragon/castle, plants + rocks, book nook, lights + bubbles. Milestone dates removed; only the Dec 23 ship deadline stays.
- **Claude's call — review:** prices compliment 300, attention 400, snack 500, back rub 600, something Dean makes 700, dragon movie night 800.
- **Reversed?** "skins shop" → wardrobe of earned skins; attention 1,000 → 400.

## 2026-12-05 — More games + plan re-cut
- **Decision / change (Dean):** Peg Pop, Word search and Andrix (his own web game) go in before Christmas. Coin pacing sim comes first in M3a. M3 re-cut into M3a / M3b / M3c in Plan.md.
- **Reversed?** Peg game moved from the parking lot into M3c.

## 2026-12-05 — Andrix slot → original area-capture game
- **Decision / change (Dean):** Andrix itself is a port of Sprakelsoft's 2013 game (decompiled code + original art), so it is not brought in. Instead: our own original area-capture game with its own name, art and rules, plus top-10 highscores on Dean's Cloudflare Worker.
- **Reversed?** "Andrix in the games book" → original game in the same genre.
- **Follow-up (Dean):** theme = a dragon claiming the sky (storm clouds as enemies); highscores local only, no backend.

## 2026-12-05 — Pacing sim, first pass
- **Result:** word only 2 visits = 318/day (63/28/9 split, on target); busy 1 visit = 279/day, never faints. Spend-when-I-can buys a coupon every ~2 days.
- **Decision (Dean):** smaller coupons every ~2 days is fine; prices unchanged. Extra games' daily wins shrunk (Dragon Sky 35, Word Search 30, Peg Pop 35; repeats 4–5) so all games ≈ +45% income (460/day), not double.
- **Claude's call — review:** at top tiers care + idle overtake games (games 31% word-only at tier 6). Kept, since upgrades are meant to pay more.
- **Reversed?** extra games 60–80 daily → 30–35.

## 2026-12-05 — Needs logic
- **Built:** hunger/dirt fall in straight lines, worked out exactly for any time jump (a frame or a night offline); happiness = 0.6 full + 0.4 clean; faint after 24 h at zero; junk due grows with dirt; catch-up on launch. Numbers read live from `design/economy` (F3 changes apply).
- **Claude's call — review:** debug time skip is **F4** (T would fire while typing in the Wordle); "Feed + clean" debug command; offline happiness-seconds are worked out but not paid yet (idle coins piece); mood label shows "fainted".
- **Reversed?** no

## 2026-12-05 — Food box + debug resets + devlog screenshots
- **Built:** food box on the shelf (real node in `main.tscn`, sub-scene `src/care/food_box.tscn`): press, drag, wiggle; each real side-to-side turn drops a pinch; flakes sink, Gilligin chases and eats until `full_at`, leftovers rot into junk. F3 → Needs: hunger/clean/everything to 0, faint now, feed + clean, skip 1 h (F4).
- **Dean:** Claude takes devlog screenshots itself (`tools/devshot.sh`, saved to `docs/media/screenshots/`); added to the studio rules.
- **Claude's call — review:** box tips to 135° while held; a stroke must travel 14 px to count; 3 flakes per shake; 4 hunger per flake (~25 flakes to fill); flakes sink 18 px/s and rot after 25 s; leftover flake = 0.25 junk; he swims 1.6× faster when chasing food and eats with mouth or middle (mouth-only made him circle); flakes can be dropped from up to 90 px above the water; feeding pays no coins yet (care tips piece). Box sits right of the books, partly under the meters panel — move it in the editor.
- **Bug fixed:** screenshot runs used the real save (a scenario could change coins/hunger); they now use a throwaway `user://snap_save.json`.
- **Reversed?** no

## 2026-12-05 — Shake effort, Wordle shrink fix, junk
- **Change (Dean):** "Need to shake much more for food to come out" → stroke must travel 30 px (was 14), 2 flakes per shake (was 3), and the first 3 shakes after picking the box up drop nothing (new knob `food/warm_up_shakes`).
- **Bug (Dean):** "When you win why does it make the wordle thing so small" → the countdown + compliment that appear on a win took room from the board. Their room (countdown + 2 compliment lines) is now always kept, so the board stays the same size; it's a little smaller while playing than before.
- **Built:** junk in the tank. Dirt makes junk (8 items clean → fully dirty, plus rotted flakes); items lie on the sand, tap one to clean it: bubble pop, coins fly up from the spot, clean +12.5. Kinds in `design/economy/junk.json`: poop/algae/old flakes (common, 5 coins), sock/boot (3×), tiny dragon toy (5×), present (2×, holds the Christmas hat, spins Gilligin + confetti, never spawns again once found). Tank coin_mult scales junk pay.
- **Claude's call — review:** max 12 junk in the tank (rest waits); weights 40/30/20/3/3/2/1.5; placeholder pixel art in code (`JunkArt`, ids match junk.json); junk art 4 px per pixel, tap radius 22 px, lies within 12 px of the sand top (deeper went under the bottom buttons); debug "Clean to 0" now also drops the junk that dirt would make; "Feed + clean" clears junk. The present can sit under the "Daily word ready" badge at the far left.
- **Reversed?** shake 14 px / 3 flakes → 30 px / 2 flakes + warm-up.

## 2026-12-05 — Junk spread + idle coin presentation
- **Change (Dean):** junk shouldn't all sit on the bottom → spread through the water, bobbing gently (`junk/top_gap_px`, `junk/bob_px`, `junk/bob_speed`).
- **Decision (Dean):** away coins = **coin bubbles only, drifting around** until popped (never lost); **coin piles = rare bonus**; live idle coins pop a small "+1".
- **Claude's call — review:** ~5 coins per bubble, max 12 bubbles (bigger value if more); pile chance 15% per away payout, bonus = 50% of the payout (min 10). All in `care.json`.
- **Reversed?** "while you were away" card idea → bubbles in the tank.

## 2026-12-05 — Idle coins built
- **Built:** `src/economy/idle.gd` (13 tests). Away coins → coin bubbles drifting through the water (tap to pop, coins fly up, saved until popped); rare bonus pile on the sand; live idle coins pop "+N" from Gilligin.
- **Claude's call — review:** a fainted Gilligin earns no live idle coins; bubbles 14 px radius and wander 30 px (`idle/*` knobs); the pile is drawn 2× and kept out of the left 30% of the tank (badge); away coins are worked out with the 12 h cap by scaling happiness evenly over the time away.
- **Reversed?** no

## 2026-12-05 — Gold poop, junk pay, collection list, book rework, placement
- **Decision (Dean):** Gilligin **poops gold** after eating; gold poop is junk that pays when tapped (replaces "feeding pays by hunger"). Only gold poop + rare items pay; grime only keeps the tank clean/happy.
- **Decision (Dean):** **collection list** of very rare finds; finding X of a thing unlocks something (10 dragon plushes → dragon decoration). M3b; finds counted from now.
- **Decision (Dean):** max junk depends on tank size → `tanks.json` max_junk 13/15/18/22/26/32 (Claude's call — review; bag = Dean's tuned 13).
- **Decision (Dean):** **book redesign**: everything locked/anchored to one main that controls positions, so moving the book moves everything; the art is an open 2-page book and only the right page is used (left page hidden off screen).
- **Decision (Dean):** food box + shelf things must be placeable by Dean anywhere in the Godot editor.
- **Bug fixed:** "Daily word ready" badge stayed on: after F3 → Wipe save the games book kept the old state, so the word was solved into a state nobody saved.
- **Reversed?** feeding tips → gold poop; grime pay 5 → 0.

## 2026-12-05 — Gold poop built
- **Built:** `GoldPoop` (9 tests) + junk changes (gold nuggets pay their value, aren't dirt, ignore the tank limit; zero-weight kinds never spawn; collectable finds counted in `found`). Grime pays 0; sock/boot/dragon toy marked `collect`.
- **Claude's call — review:** poop comes 4 s after he stops eating, a nugget every 1.2 s, up to 5 coins each; nuggets sink at 120 px/s and are drawn 1.5× bigger; gold = feed_pay_full (30) × share of hunger filled × food tier. With food_per_flake at 1.0 a full meal is ~25 flakes → ~7–8 gold.
- **Reversed?** no

## 2026-12-05 — Book rebuilt
- **Decision (Dean):** book art code-drawn for now (refs in docs/Ref are style only).
- **Built:** GamesBook → `BookRig` (only node that moves; drag it to set the resting spot) → `Spread` (anchors −1..1 of the rig: the left page hangs off screen) → `BookArt` (pixel cover, pages, border, corner marks, spine notch; Inspector: art_px, cover_*), `LeftPage` (empty), `RightPage` (PageTurner + back caret), Tabs / Ribbons / Bookmark anchored to the Spread. 4 layout tests at 3 screen sizes.
- **Claude's call — review:** rig rests at 0.06–0.9 × 0.2–0.74 of the screen (close to where you had it); tabs 80 px wide; close ribbon 34×30 hugging the right edge; the page scenes still draw their own parchment panel on top of the art (the curl needs a page image), so the art's page border mostly shows around the edges.
- **Reversed?** Cover/Stack/Gutter panels → one BookArt.

## 2026-12-05 — Book folded open + Wordle centring
- **Change (Dean):** no page off screen → the book is folded open on one page; the other page's edges show as a stack along the left, binding behind. Book centred (rig 0.05–0.91, a little taller: bottom 0.76).
- **Bug (Dean):** "Wordle" title wasn't centred ("?" narrower than "Hint 20", page padding 16 left / 12 right) → header is now a plain box with ? pinned left, Hint pinned right, title in the true centre; padding 14/14.
- **Change (Dean):** tiles too small → row gap 10 → 6 and taller book: tiles 34 → 39 px. The rest of the space is the room kept for the countdown + compliment (open question to Dean).
- **Reversed?** page off screen → folded behind.

## 2026-12-05 — Wordle win text lowered + smaller
- Dean: "lower it and make the text slightly smaller". The countdown + compliment now sit at the bottom of the page (After pushed down with size flags), at 12 px, with the empty CaretSpace gone. Tiles are about 45 px both while playing and after a win.
- Fix along the way: the board's room for the after-text is now always a fixed reserve (countdown + 2 compliment lines). It no longer measures the wrapping label, which reported a huge height and shrank the tiles to 10 px on win. Screenshots: `2026-12-05_word_after_lowered_*.png`.

## 2026-12-05 — Room decor became real nodes
- Window, Shelf (with Books as its child), Plant and Figurine are now @tool nodes under `Main/Room`, sharing a `RoomObject` base (DragonPlush uses it too). RoomView only paints the wall and the desk edge. They sit exactly where they were painted before (screenshot `2026-12-05_room_objects_tank.png`). FoodBox already took its home from its position.
- **Claude's call — review:** objects are anchored inside Room (like DragonPlush/FoodBox), not free pixel positions, so they stay put relative to the wall on wider phones. Dragging in the editor works either way. Plant and Figurine are direct children of Room, not of Shelf, so moving the shelf doesn't carry them: reparent them under Shelf if you want that.

## 2026-12-06 — Death + revive
- Dean: tapping fainted Gilligin opens a card ("Revive · N coins"). He wakes **hungry** (care.json `revive_wake_hunger` 25), so feeding him is the first thing she does. Cost = round(coins × `revive_coin_share` 0.2), so with 0 coins it's free. Tiers, coupons and unlocks are never touched (`src/care/revive.gd`, tests in test_revive.gd).
- **Claude's call — review:** the fainted look is belly-up near the surface, slightly pale, slow bob, with **X eyes**. The flip alone barely read, because the sprite looks almost the same upside down. Knobs: `faint/float_px, drift_speed, bob_*, flip_speed, pale, tap_radius`. Taps elsewhere in the water do nothing while he's fainted. Junk and bubbles still work. Enter = Revive, Esc = Not yet.
- Card is its own sub-scene (`src/care/revive_card.tscn`): edit the text in the Inspector. The Revive button text is a template, and `%d` becomes the cost.
- Ping to Dean on faint/revive comes with M4 alerts.

## 2026-12-06 — Shop + coupons: D (book + B cards)
- Dean: "I kinda like the shop in the book but with the design of B." Shop = the games book's Shop tab, with the Food and Tank cards stacked on one page (now → next, 6 pips, one big Buy). Coupons = a page in the same book, as ticket cards in a 2-column grid (Buy / My coupons). The COUPONS button opens the book to that page. Mockup D: https://claude.ai/artifact/AYEYYze1VpzYpoM9ZguyNg
- Follow-up (Dean): the book stays at its current in-game size (BookRig anchors 0.05–0.91 × 0.2–0.76). The shop cards and coupon tickets shrink to fit inside it: both cards fit on the Shop page, and 10 tickets fit on the Coupons page before it scrolls.

## 2026-12-06 — Shop build answers
- Dean: coupons need a confirm; tiers buy on tap. Every buy = confetti + spin + coins flying out of the counter. No pip-tapping for now. My coupons shows dates (bought list stores `{name, unix}`). The build plan is approved as written.
- **Claude's call — review:** a maxed track shows "All done ✓" in place of Buy.

## 2026-12-06 — Shop + coupons built
- Rules in `src/economy/shop.gd` (tests: test_shop.gd); card text in `src/shop/shop_text.gd`; scenes in `src/shop/ui/` (shop_page, upgrade_card, coupons_page, coupon_ticket, confirm_card). S = shop, C = coupons, tabs Play/Shop on the book are clickable. Old saves' plain-name coupons migrate to `{name, unix: 0}`.
- **Claude's call — review:** the shop page footer line is gone, because the page was 406 px tall and the iPhone SE book page is ~365 px. Hotkeys show in the nav button + tab tooltips instead. Buy buttons are 32 px tall and the gaps are smaller.
- **Claude's call — review:** tickets have a solid tan border, not a dashed one (StyleBoxFlat can't dash). The date reads "Dec 6, 2026", and buys from before dates existed say "long ago". The Back caret on the shop pages goes to the games list.
- Gilligin's buy spin happens behind the book, so it's mostly hidden. Confetti + the "-N" coins carry the feedback. Should the spin wait until the book closes, like the word game's reaction? (Ask Dean.)
- Dean (follow-up): Gilligin's buy spin waits until the book closes (confetti + "-N" still happen right away). The confirm card sits lower, in the middle of the page (anchor 0.55). The top tabs are now **Shop / Games / Coupons** and open those pages.
- **Claude's call — review:** the tabs are drawn as ribbon bookmarks like the side ribbons in `docs/Ref/Book.png` (V notch, outline): Shop red, Games green, Coupons blue. The open page's bookmark sits 10 px higher and brighter. Colours, notch, sink and text are Inspector knobs on each tab (`src/book/bookmark_tab.gd`). The tabs are 88 px wide, the most that fits on a 360 px screen. The old Fish tab is gone.

## 2026-12-06 — Ball
- Dean: the ball is always in the tank once the Small Bowl is bought. Gilligin chases and bonks it on his own, and she can swipe it to flick it. Physics sit between buoyant and full bounce: it floats up, but bonks and flicks knock it underwater and off the glass and sand. Happiness gets a **play** part (weight 0.3, +8 per bonk, fades over 8 h, counts only once the ball is unlocked). Placeholder art: a red/white beach ball.
- Rules: `src/tank/ball_motion.gd` (buoyancy grows with how much of the ball is under water, plus extra "settle" damping at the surface, because simple on/off floating bobbed forever), `src/care/ball_tips.gd`, `src/economy/unlocks.gd`, play in `needs.gd`.
- **Claude's call — review:** the ball's water line is 26 px below the tank's top edge (`ball/surface_y`), because the tank clips anything above its edge. A plain tap on the ball pokes it up. Play starts full, so buying the bowl never drops his mood. The ball drops in with a splash once the book closes after the purchase.
