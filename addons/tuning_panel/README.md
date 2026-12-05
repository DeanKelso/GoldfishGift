# Tuning Panel (Godot 4.7+, GDScript)

Live tuning, A/B testing and debug commands on **F3**, for any Godot project. Full design: [SPEC.md](SPEC.md).

## Install in a project
From the project's folder (the one with `project.godot`):
```sh
sh "C:/Users/Dean/Desktop/Dev Projects/_Studio/05-Library/godot/tools/install_tuning_panel.sh" .
```
Then in Godot: **Project → Project Settings → Plugins → Tuning Panel → On** (adds the `Tune` autoload).
Run the same command again any time to update to the latest master copy. Your `tuning/` values, presets and key rebinds are never touched.

Optional: **Project Settings → tuning_panel/data_folders** lists the folders with JSON data files (default `res://design`).

## Use it
```gdscript
# A setting in code (read every frame, it's cheap). Always give a desc + unit.
var speed: float = Tune.number("player/walk_speed", 4.5, {unit = "m/s", min = 0.0,
	desc = "Controls how fast the player walks."})
var air_jumps: int = Tune.whole("player/air_jumps", 1, {desc = "Extra jumps in the air."})
var shake: bool = Tune.yes_no("camera/shake", true, {desc = "Screen shake on hits."})
var mode: String = Tune.choice("camera/mode", "follow", ["follow", "fixed"], {desc = "How the camera moves."})

# A value from a data file (res://design/enemies/rat.json → "speed")
var rat_speed: float = Tune.value("design/enemies/rat.json|speed")

# React to changes instead of reading every frame
Tune.changed.connect(func(id: String) -> void: if id == "player/walk_speed": _rebuild())

# Debug tab buttons with hotkeys (work with the panel closed, debug builds only)
Tune.command("Time/Skip 60 seconds", func() -> void: world.skip(60.0), KEY_F4, "Jumps the clock forward 60 s.")
Tune.toggle("Cheats/God mode", func(on: bool) -> void: player.invincible = on, KEY_NONE, "Player takes no damage.")
```

### Descriptions in data files
```json
{ "speed": 4.5,
  "_meta": { "speed": { "desc": "How fast rats run.", "unit": "m/s", "min": 0, "soft_max": 12 } } }
```
Or for many files at once in `res://tuning/meta.json`: `{"design/enemies/*.json|speed": {"unit": "m/s"}}`.

## Keys (all rebindable in the Keys tab)
| Key | Does |
|---|---|
| F3 | Open / close panel (Esc also closes) |
| Shift+F3 | Side panel ↔ its own window |
| ; | A/B flip (during an A/B test) |
| hold Alt | Give the mouse back to the game while the panel is open |
| Ctrl+S / Ctrl+F | Save / search (panel open) |
| F9 | FPS overlay |
| F12 | Screenshot to `docs/media/screenshots/` |
| ← → / ↑ ↓ on a hovered row | Nudge one step (Shift fine, Ctrl coarse) |
| R on a hovered row | Re-center the slider range |

Slider: click to jump, drag to move (Shift fine ×0.1, Ctrl coarse ×10; Shift/Ctrl-click drags without jumping). Click the value to type. Mouse wheel on the value nudges. Double-click a name to reset it to the saved value. ★ pins a setting to the top.

## Files it writes
| File | What |
|---|---|
| `res://tuning/code_values.json` | Saved values of code settings (commit this) |
| `res://tuning/presets/*.json` | Presets (commit these) |
| your data files | Only the changed numbers, layout kept |
| `user://tuning_panel/` | Your pins, key rebinds, panel layout, A/B backup (not in the project) |

## Developing the addon
This folder lives in the studio library host project (`_Studio/05-Library/godot`).
- `sh tools/test.sh` — 58 logic tests, < 1 s (write tests first!)
- `sh tools/smoke.sh` — opens a real window, drives the panel, screenshots to `.godot/smoke/`
- Run the project (F5 in Godot) for the demo scene.
