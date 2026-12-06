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
