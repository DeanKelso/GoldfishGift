# Devlog — <Project Name>

Newest at top. 5 minutes at the end of each session.

---

## 2026-12-06 — Room objects, death + revive, shop mockups
- **Goal today:** finish Wordle win-text polish, make the room editable, add death + revive, pick a shop design.
- **What we did:** win text lowered + smaller (board keeps 45 px tiles); room decor (window, shelf + books, plant, figurine) became @tool nodes Dean drags in the editor; death + revive (belly-up float, X eyes, tap him → revive card, costs 20% of coins, wakes him hungry); shop + coupons mockups A/B/C → Dean picked **D** (shop in the games book with B's now → next cards; coupons as tickets in the book), sized to the real book.
- **What surprised us / what broke:** the win screen shrank the tiles to 10 px because a wrapping label reports a huge height before it has a width (now a fixed reserve). Belly-up alone didn't read because the fish sprite looks almost the same upside down → X eyes.
- **Before → After:** `docs/media/screenshots/2026-12-05_word_after_lowered_*.png`, `2026-12-05_room_objects_tank.png`, `2026-12-06_death_revive_belly_up.png` → `_card.png` → `_revived.png`.
- **Numbers:** 206 tests, full suite ~9 s.
- **Next session:** build SHOP + COUPONS (Plan.md has every step; ask Dean the open questions first).
- **Content-worthy?** ☐ blog ☐ video segment ☑ short clip — angle: "Gilligin faints… tap to revive him".

## 2026-12-05 — M3 interview → care core
- **Goal today:** push M2, plan M3 with Dean, start the care + economy core.
- **What we did:** full M3 interview (economy split 60/30/10, coupons, cosmetics ladder, games); coin pacing sim; needs logic (hunger/dirt/happiness/faint, exact for any time jump); diegetic food box (drag + shake, flakes sink, Gilligin chases and eats); debug resets on F3; junk in the tank (grime, silly items, a present holding the Christmas hat); fixed the Wordle board shrinking on a win.
- **What surprised us / what broke:** Gilligin wouldn't eat at first — his mouth was ~21 px off his body target, and aiming the mouth made him circle; eating with mouth *or* middle fixed it. Screenshot runs were writing Dean's real save.
- **Before → After:** `docs/media/screenshots/2026-12-05_feeding_*.png`, `2026-12-05_junk_dirty.png` → `junk_cleaning.png` → `junk_present.png` (confetti).
- **Numbers:** 168 tests in ~9 s; pacing sim word-only ≈ 318 coins/day, ≈ 460 with all games.
- **Next session:** Dean playtests shake effort + junk; then idle coins + offline payout, care tips.
- **Content-worthy?** ☐ blog ☑ video segment ☑ short clip — angle: "shake the food box, the fish chases flakes" + opening the present.

## YYYY-MM-DD — Session #
- **Goal today:**
- **What we did:**
- **What surprised us / what broke:**
- **Before → After:** (screenshots/clips)
- **Numbers:** (FPS, load time, eval average, playtest minutes)
- **Next session:**
- **Content-worthy?** ☐ blog ☐ video segment ☐ short clip — angle:
