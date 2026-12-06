# Book rework + room placement: node structure (plan, 2026-12-05)

## Why things drift today
- **Book:** `GamesBook/Book` gets its `offset_top/bottom` tweened to raise it, while the keyboard
  tray, dim strips and back button are positioned separately. Cover, Stack, Gutter, Tabs, Ribbons
  and Bookmark each have their own hand-set anchors/offsets, so a change to one doesn't carry the others.
- **Room:** the window, shelf, books, plant and figurine are drawn in code (`room_view.gd`), so
  they can't be dragged in the editor. Only FoodBox and DragonPlush are real nodes.

## Book: one root owns every position
```
GamesBook (Control, full screen)           ← dims + input only
├─ Dim                                     (ColorRect, full screen)
├─ BookRig (Control)                       ← THE ONLY THING THAT MOVES (raise/lower/slide in)
│  └─ Spread (Control, full 2-page size)   ← the open book, art = Book.png-style spread
│     │   left half hangs off the left edge of the screen; right page centred on phone
│     ├─ SpreadArt   (NinePatch/TextureRect or code-drawn, fills Spread)
│     ├─ LeftPage    (Control, anchors 0–0.5)    ← off screen, kept for later (2-page on wide screens?)
│     ├─ RightPage   (Control, anchors 0.5–1, inner margins)  ← ALL page content goes here
│     │  └─ PageTurner → ContentsPage / WordPage / future games
│     ├─ Tabs        (anchored to Spread top edge)
│     ├─ Ribbons     (anchored to Spread right edge: home / close)
│     └─ Bookmark    (anchored to Spread bottom edge)
└─ KeyboardTray                            (anchored to screen bottom, slides on its own)
```
Rules:
- Children only use **anchors relative to their parent** (no hand-tuned pixel offsets).
- Raising the book = tween **BookRig.position.y** only; everything inside comes along.
- Page content fits `RightPage` (the Wordle fit code already measures its parent area).
- A `book/*` knob set on F3: raise px, slide ms, how far the spread hangs left.
- Regression test: after raise/lower and at 3 screen sizes, every child rect stays inside Spread and
  page content stays inside RightPage.

## Room: every object a real node
```
Room (Control)
├─ Wall        (code-drawn stripes, fills Room)
├─ Window      (@tool Control, draws itself)    ← drag/resize in editor
├─ Shelf       (@tool Control)
│  └─ Books    (@tool Control)                  ← moves with the shelf
├─ Plant, Figurine, DragonPlush (@tool Controls)
└─ FoodBox     (already a node; home = wherever Dean drops it)
```
- Each object is anchored inside Room (built 2026-12-05: anchors match the old painted spots), so it
  keeps its place if the screen is wider (stretch aspect = expand). Dragging in the 2D view just works
  and the game uses exactly that spot. Art stays swappable (each node can later hold a sprite).
- Room itself stays anchored to the screen; objects inside keep their relative spots.
