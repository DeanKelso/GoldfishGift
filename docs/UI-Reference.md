# UI Reference — My Favorite Fish in the Sea

## Games to look at (fill in "What I like")
Tip: search each on **gameuidatabase.com** or **interfaceingame.com** (UI screenshots by screen), or YouTube "<game> gameplay".

| Game | Why look | What I like | What to avoid |
|---|---|---|---|
| **Stardew Valley** | Gold standard wood + paper pixel UI; inventory, shop, menus | | |
| **Rusty's Retirement** | Idle pixel farm that lives in a small strip of screen; tiny, readable UI | | |
| **Chillquarium** | Idle aquarium/fish collecting; shop + tank upgrades | | |
| **AbyssRium (Tap Tap Fish)** | Mobile idle aquarium; tap-for-currency, upgrade buttons on a phone | | |
| **Neko Atsume** | Phone pet game; cozy yard view, minimal buttons, daily check-in | | |
| **Finch** | Self-care pet app; daily care, streaks, rewards, soft colors | | |
| **Tamagotchi (Uni / Pix)** | The original care loop; meters, care icons | | |
| **Littlewood** | Cozy pixel, wooden panels, clean shop screens | | |
| **Strange Horticulture** | Bookish, slightly witchy/alt plant shop; shelves, journal, labels | | |
| **Wytchwood** | Alt-cottagecore storybook UI, crafting pages | | |
| **Cozy Grove** | Mobile/Apple Arcade cozy daily game, journal + decorating | | |
| **Coffee Talk** | Moody pixel, phone/app menus inside the game | | |
| **Potion Craft** | Old book / parchment UI, tactile ingredients | | |

### Dean's picks (2026-12-04)
| Ref | What we take |
|---|---|
| **Pokémon Magikarp Jump** (screenshot) | Top info card (name, level bar, big currency); land scene on top / water with fish below; floating icon buttons; bottom bar with big center button + left/right round buttons; "Ready" badge |
| **Cadence of Hyrule** (gameuidatabase id=561) | Pixel-bordered panels, save-slot style cards (→ coupon cards), compact corner HUD |
| Keep | Cozy cottage vibe, leaning layout B (cottage room) |
| **Pixel settings book** (screenshot, 2026-12-05) + itch GIF https://img.itch.zone/aW1nLzE4NjAwOTIyLmdpZg==/original/70ax%2BG.gif | Games menu = open pixel book: parchment pages, brown cover, page-title plaques, list rows with green selected arrows, coloured ribbon tabs on the right edge (home / close), bookmark ribbon, page-flip to open a game |
| **Wordle (dark, screenshot)** | Word game page layout: header row (? · title · stats · settings), square tile grid, green/yellow/grey tiles, keyboard panel below with ENTER + backspace, keys coloured by result |

## References you DON'T like (and why)

## Extracted style
- Mood (3 words): cozy, cottagecore, slightly alt (draft)
- Layout pattern: **leaning B — Cottage room** (tank on wooden stand, book-spine shop nav)
- Typography: Pixelify Sans (placeholder)
- Color tokens: moss #2c4227 / leaf #5d8a3c / bark #5b3b26 / paper #f2ead3 / accent lime #7FFF00 (her favorite)
- Spacing scale: 4 / 8 / 12 / 16 / 24 / 32
- Corner radius:
- Motion:

## Screens
| Screen | Primary action | Hotkeys | Mockup variations | Chosen | Eval avg |
|---|---|---|---|---|---|
| Tank (main) | Feed / Clean | F C B W | A Cozy / B Cottage room / C Journal | leaning B | |
| Food shop | Buy food | | A book tab / B counter / C ladder / D book + B cards | **D** (2026-12-06) | |
| Tank upgrades | Upgrade | | (same as food shop) | **D** | |
| Coupons | Buy coupon | | A book page / B coupon box / C coupon book / D book + tickets | **D** | |
| Skins | Equip skin | | | | |
| Games book → Word game | Guess | letters, Enter, Backspace, Esc back | A single page / B sideways spread / C book + keyboard tray | **C** (2026-12-05) | |

## Mockup notes
Mockup: `docs/mockups/tank-screen-mockup.html` — https://claude.ai/artifact/59VZwcLHPGNtApnSDePWba
Variation A — Cozy: tank fills screen, round buttons.
Variation B — Cottage room: wood wall, tank on stand, book-spine nav.
Variation C — Journal: tank top, notebook page below.
Decision & why — leaning B (2026-12-04), pending UI references.

### Mockup v2 — Dean's saved layout (2026-12-04)
Editor: `docs/mockups/tank-screen-v2.html` — https://claude.ai/artifact/8iHhz6mjDYDWJtSkwcoiRQ (layout saved in its db, `layouts/current`)
- Positions (% of screen x,y,w,h): info card 9.5,2.5,82.5,8 · meters 10,11.5,40.5,4.5 · photo 64,12,9.5,4 · menu 76,12,15,3.5 · room -7,0.5,110,32.5 (≈ top third) · tank -6,31.5,105,62 (big, ≈ bottom two thirds) · dragon plush in room left 7.5,22 · ready badge 2.5,84,33,4 · bottom bar 2.5,91.5,95,7.5 (slimmer).
- **Removed:** care buttons, next-coupon pill, ball button.
- **Diegetic care (Dean's notes):** small fish-food box sits in the cottage room — pick it up and shake to feed. Junk spawns in the tank — tap junk to clean. Ball likewise becomes an object in the scene, not a button.

### Games book + word game (2026-12-05)
Mockup: `docs/mockups/word-book-mockup.html` — https://claude.ai/artifact/EYezPMCShiHLPcfTyX7fnH (v1 with A/B/C is in git history)
- **Chosen: C.** Book on top, keyboard on a wooden tray below it, a strip of the live tank at the bottom so Gilligin reacts in his water.
- Dean: "make it look more like a book" → v2 adds a thick cover with page-block strip, folder tabs on top (Play/Fish/Shop), ribbons sticking out the right edge, a hanging bookmark, a gutter shadow, stacked page edges, and paper speckle.
- **Page turn like the GIF:** the page lifts at the spine and turns over in 3D with curl shading (going back reverses it). Knobs: style smooth vs pixel frames (steps), turn time, frame count, curl shading → `tuning/ui.json` on F3.
- **Turn feel picked:** Smooth, 380 ms, 100% curl shading; needs more curl than the mockup (do it in Godot).
- **Tiles:** paper page, but more contrast: green #4fa832, yellow #f2b705, grey #8a7764, white letters with a drop shadow.
- **Header (Dean, 2026-12-05):** "?" left, title renamed **Wordle**, centred and a bit lower, Hint button top right; stats button dropped from the header.
- **UI must be editable scenes** Dean can drag and rename (see studio UI-UX rule).

### Book rework refs (Dean, 2026-12-05)
Files in `docs/Ref/`: `book-quests-spread.gif`, `book-empty-spread-metal.gif`, `book-tasks-calendar.png`,
`book-empty-spread-tabs.gif` (+ older `Book.png`, `Book.gif`, `book2.gif`, `book3.gif`).
**Style references only — not shipped.** We draw our own pixel book in this style: open 2-page spread,
parchment pages with corner ornaments, brown cover with stitched spine, coloured ribbon tabs on the right
edge, tabs on top, red bookmark at the bottom, title plaques, list rows with a selected arrow.
Structure: [book-and-room-structure.md](mockups/book-and-room-structure.md).

### Shop + coupons box (2026-12-06)
Mockup: `docs/mockups/shop-coupons-mockup.html` — https://claude.ai/artifact/AYEYYze1VpzYpoM9ZguyNg
- **A — Shop in the book:** the games book's Shop tab; Food/Tank toggle, all 6 tiers as rows (next lit, later greyed with price). Coupons = a ribbon page of rows + "Bought" tab.
- **B — Counter + coupon box:** a wooden sheet slides up; one card per track showing now → next with one big Buy + 6 progress pips. Coupons = a wooden box of perforated ticket cards (Cadence-style cards), "My coupons" tab.
- **C — Ladder + coupon book:** Food and Tank ladders side by side. Coupons = a tear-off coupon book, one big coupon per swipe; bought ones become stamps in an album.
- **Chosen: D = A's place + B's design (Dean 2026-12-06).** Shop lives in the games book (Shop tab). The Shop page stacks a Food card and a Tank card (now → next, 6 pips, one big Buy). Coupons are a page in the same book, drawn as B's ticket cards in a 2-column grid with Buy / My coupons tabs. The COUPONS button opens the book straight to that page.

### Meters + mood + murk (2026-12-06)
- **Murky water ref (Dean):** `docs/Ref/murky-water.png`. As the tank gets dirty the water turns **darker and greener, with some browns** mixed in (deep teal-green, dark edges, debris floating). Clean = today's bright aqua.
- Meter refs: coming from Dean (food, sponge, heart pixel meters on the info card).
