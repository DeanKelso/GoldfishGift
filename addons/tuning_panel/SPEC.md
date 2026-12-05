# Tuning Panel — Spec (v1 draft, for review)

A Godot 4.7+ (GDScript) addon that drops into any project and lets you tune every feel/balance value **live while playing**, plus run debug commands, all from one **F3** dev panel. It replaces the Blood Farmer panel and later the 1v1 Me Bro one.

Status: **v1 built (2026-12-04)** — approved spec, 58 logic tests passing, UI smoke-tested. Waiting on hands-on feel feedback.
Items marked _(Claude's call — review)_ are small decisions I made; change any of them.

---

## 1. Where settings come from (decided: both)

### a) One line in code (fast prototyping)
```gdscript
var jump_height: float = Tune.number("player/jump_height", 4.0, {min = 0.0, max = 20.0, unit = "m", desc = "How high the player jumps at the peak."})
var air_jumps: int     = Tune.whole("player/air_jumps", 1)
var shake_on: bool     = Tune.yes_no("camera/shake_enabled", true)
var mode: String       = Tune.choice("camera/mode", "follow", ["follow", "fixed", "lead"])
```
- Read every frame is fine (a dictionary lookup). Or listen with `Tune.changed.connect(func(path): ...)`.
- Changed values save to `res://tuning/code_values.json`. A saved value wins over the code default; the panel marks values that differ from the code default.

### b) Data files (balance/content)
- Any JSON files in the folders listed in Project Settings → `tuning_panel/data_folders` (default `res://design`).
- Every number, whole number and yes/no in them becomes a setting. Keys starting with `_` are skipped.
- **Saving changes only those values in the file text**; layout, comments-as-keys and key order stay exactly the same (like Blood Farmer).
- Optional `res://tuning/meta.json` gives ranges, steps and descriptions by key or wildcard, e.g. `"enemies/*.json|speed": {"min": 0, "soft_max": 12}`. _(Claude's call — review: one meta file instead of Blood Farmer's big field map, so it works with zero setup.)_

Both kinds show in the same tree.

## 2. Panel layout (kept from Blood Farmer)
- Tree: **folder > file > group > setting**, with **Fold all / Open all**.
- Search bar (`Ctrl+F`): matches file, key and description.
- Filters: **Changed only**, **Pinned only**.
- Changed values and their groups marked `*` in yellow; Save button shows the count.
- `Ctrl+S` save, **Revert file**, **Revert all**.
- Picks up edits made outside the game (VS Code) within ~1 s.
- Tabs: **Tuning** (this section), **Debug** (section 4b), **Keys** (section 4c).

## 2b. Descriptions & hover pop-ups (required)
- **Hovering any setting shows a pop-up** that says what it does in plain words, with its unit, e.g.
  > **walk_speed** — Controls how fast the player walks. **m/s**
  > Saved: 4.5 · Range: 0–20
- The unit is also shown next to the value in the row (`4.5 m/s`).
- Description and unit come from: the code line (`desc`, `unit`), `meta.json`, or a `"description"` / `"unit"` next to the value in the data file.
- **Claude always writes a description + unit when adding a setting.** Settings without one show a small `?` mark, and a **Missing descriptions** filter lists them so none slip through.
- Debug commands get hover pop-ups too.

## 3. Editing values (the fixes)
- **A slider on every number row** — drag right away, no selecting first.
- **Soft range vs hard limits:** the slider covers a sensible *soft range*; hard min/max are only the absolute limits. Typing can go anywhere inside the hard limits.
  - Soft range from meta/code if given; otherwise auto: positive values `0.25× → 3×` the saved value, `0` → `0 → 1`, negatives mirror that. _(Claude's call — review)_
  - **Re-center** (button, or `R` on a hovered row) rebuilds the soft range around the current value.
- **Precise control:** drag normal; **Shift** = fine (×0.1); **Ctrl** = coarse (×10). Mouse wheel or ←/→ on a hovered row nudges one step with the same modifiers. Default step = 1% of the soft range; whole numbers step 1.
- **Click the number to type** it. **Double-click** a row to reset it to the saved value.
- **Pins:** star a setting to keep it at the top in a "Pinned" group. Pins remember per project.

## 4. Window & game while open (decided)
- **F3** opens/closes the panel (decided — it's the studio's dev panel key). **Esc** also closes it.
- **Two modes, switch with Shift+F3** _(Claude's call — review)_:
  - **Side panel** over the game (resizable width) — for fullscreen first-person games.
  - **Separate window** — for a second monitor / mobile-style games. Remembers its size and position.
- **Default: game keeps running.** Opening frees the mouse (first-person games) and closing gives it back the way it was.
- **Hold Alt:** gives the mouse back to the game for a quick test without closing the panel.
- Panel options (remembered per project):
  - **Pause while open** (on/off).
  - **Slow-mo**: game speed slider (sets the game's real time scale), with a reset-to-1× button.

## 4b. Debug tab (commands & cheats)
Like Blood Farmer's Cheats tab and F-key commands (skip 60 s, add resources, show FPS), but any project can add its own with one line:
```gdscript
Tune.command("Time/Skip 60 seconds", func(): world.skip(60.0), KEY_F4, "Jumps the game clock forward 60 seconds.")
Tune.command("Resources/+1000 blood", func(): state.add_blood(1000), KEY_F1)
Tune.toggle("Debug/God mode", func(on): player.invincible = on, KEY_NONE, "Player takes no damage.")
```
- Commands show as buttons in **folding sections** with a search bar; each button shows its hotkey, e.g. `Skip 60 seconds [F4]`.
- Hotkeys work **while playing, with the panel closed** (debug builds only).
- **Built-in commands** every project gets: FPS & frame-time overlay (default **F9**, like Blood Farmer), Pause, Game speed (0×, 0.25×, 0.5×, 1×, 2×, 5×), Restart scene, Reload data, Screenshot to `docs/media/screenshots/`.

## 4c. Keys tab (everything rebindable)
- Every panel key and every debug command key can be **rebound**: click the key, press the new one. Shows conflicts in red.
- Defaults live in the addon (`default_keys.json`), so changing the master copy changes the defaults for every project. Your rebinds are saved per project and override them. **Reset to defaults** button.
- Default panel keys: **F3** panel, **Shift+F3** side/window, **;** (the `;` / `:` key) A/B flip, **Ctrl+S** save, **Ctrl+F** search, hold **Alt** mouse to game, **F9** FPS.

## 5. A/B testing (decided)
1. Click **Start A/B Test**. The current values (including unsaved changes) are saved as **A**, and a copy becomes **B**. B is now active.
2. Change whatever you want — changes go to the **active** profile.
3. Play. Press **;** (the `;` / `:` key, rebindable) to flip between A and B instantly. A small corner badge shows **A** or **B** so you always know which one you're feeling.
4. The A/B bar shows how many values differ and a **Differences** list (value in A vs B).
5. Finish with one of:
   - **Save current** — writes the active profile's values to the files/code values and ends the test.
   - **Save as preset…** — stores the active profile under a name.
   - **Cancel** — puts everything back to A.
- A and B are kept in `user://tuning_panel/ab_session.json`, so a crash doesn't lose them; reopening offers to continue.

## 6. Presets
- **Save preset as…** (name) and **Load preset** from a list (`res://tuning/presets/<name>.json`).
- Loading a preset applies its values as unsaved changes (Save to keep them).
- A/B can start from a preset too: load it, then Start A/B Test.

## 7. Release builds
- In non-debug builds the panel and file watching are off. `Tune.*` still returns the saved values, so the game plays exactly as tuned.

## 8. Code layout (small files)
```
addons/tuning_panel/
  plugin.cfg, plugin.gd          # registers the Tune autoload
  core/                          # pure logic, fully tested, no UI
    tune.gd                      # the Tune autoload (public API)
    setting.gd                   # one value: type, value, saved value, limits, soft range
    registry.gd                  # all settings, from code + data
    json_source.gd               # reads/writes data files, keeps layout
    code_values_source.gd        # code_values.json
    meta.gd                      # meta.json ranges/descriptions
    slider_math.gd               # soft range, steps, nudge, re-center
    ab_session.gd                # A/B profiles, flip, diff, finish
    presets.gd
    panel_state.gd               # open/close, mouse, Alt, pause, slow-mo
    filter.gd                    # search + changed/pinned/missing-description filters
    commands.gd                  # debug commands & toggles
    key_bindings.gd              # defaults + rebinds + conflicts
  default_keys.json
  ui/                            # the panel itself (tested by hand)
    panel.gd, panel.tscn, tuning_tab.gd, debug_tab.gd, keys_tab.gd,
    value_row.gd, hover_tip.gd, ab_bar.gd, badge.gd, fps_overlay.gd, window_host.gd
  SPEC.md, README.md
```
Library host project for development and tests: `_Studio/05-Library/godot/` (has `project.godot`, GUT, a small demo scene with a character to tune).

## 9. Tests (GUT, written before the code)
Pure logic only — UI and feel are tested by hand. **Whole quick suite target: under 10 s.** Reuses Blood Farmer's GUT setup and test scripts.

**Code settings**
1. `Tune.number` returns the default when nothing is saved.
2. It returns the saved value from `code_values.json` when present.
3. Registering the same path twice gives the same setting (no duplicate).
4. Setting a value clamps to hard limits; whole numbers round; a choice rejects unknown words.
5. `changed` fires with the path on every change.

**Data files**
6. Lists every number/whole/yes-no in the configured folders; skips `_` keys.
7. Changing a value updates memory only; the file is untouched until save.
8. Save writes only the changed values; the rest of the file text is byte-identical.
9. Revert file and Revert all restore the values on disk.
10. A file edited outside the game is detected and reloaded.
11. Broken JSON gives a readable error, doesn't crash, other files still load.
12. `meta.json` ranges and descriptions apply by exact key and by wildcard.

**Slider math**
13. Auto soft range: positive → 0.25×–3×; zero → 0–1; negative → mirrored.
14. Soft range always stays inside the hard limits.
15. Re-center rebuilds the range around the current value.
16. Nudge step = 1% of range; Shift ×0.1; Ctrl ×10; whole numbers never step below 1.

**A/B**
17. Start: A and B both equal the current values; B is active.
18. Changes go to the active profile only.
19. Flip applies the other profile's values live and fires `changed` for each differing value.
20. Differences lists only the values that differ.
21. Save current writes the active profile and ends the test.
22. Cancel restores A exactly.
23. The session is saved to `user://` and restores after a restart.
24. Starting a new test while one runs is refused (nothing lost).

**Presets, pins, filter**
25. Save a preset then load it → same values, shown as unsaved changes.
26. A preset with unknown paths loads the rest and warns.
27. Pins are remembered after a restart.
28. Search matches file, key and description; Changed only / Pinned only filter correctly.

**Panel state**
29. Opening frees the mouse and remembers the old mouse mode; closing restores it.
30. Holding Alt gives the mouse to the game; releasing returns it to the panel.
31. Pause while open pauses on open and unpauses on close — only if the panel did the pausing.
32. Slow-mo sets the game's time scale; turning it off restores 1×.
33. In a release build `Tune.*` returns saved values with the panel and file watching off.

**Descriptions**
34. Description and unit are read from the code line, `meta.json`, and `"description"`/`"unit"` in data files (in that order of priority).
35. Settings with no description are flagged and the Missing descriptions filter finds them.

**Debug commands**
36. `Tune.command` registers a command in its section; its hotkey runs it with the panel closed.
37. `Tune.toggle` flips its state and calls back with on/off.
38. Commands and their hotkeys do nothing in a release build.

**Key bindings**
39. Defaults load from `default_keys.json`; project rebinds override them.
40. Rebinding saves and survives a restart; Reset to defaults clears the rebinds.
41. Two actions on the same key are reported as a conflict.
