## Debug commands every project gets: pause, game speed, restart, screenshot.
## (The FPS overlay, F9, belongs to the panel.)
class_name TpBuiltins
extends RefCounted

const SCREENSHOT_DIR: String = "res://docs/media/screenshots"
const SPEEDS: Array[float] = [0.0, 0.25, 0.5, 1.0, 2.0, 5.0]


static func add(tune: Node) -> void:
	tune.toggle(
		"Game/Pause", func(on: bool) -> void: tune.get_tree().paused = on, KEY_NONE,
		"Stops the game. The panel still works."
	)
	for speed: float in SPEEDS:
		tune.command(
			"Game/Speed %s×" % String.num(speed),
			func() -> void: tune.state.set_game_speed(speed),
			KEY_NONE,
			"Runs the game at %s× speed." % String.num(speed)
		)
	tune.command(
		"Game/Restart scene", func() -> void: tune.get_tree().reload_current_scene(), KEY_NONE,
		"Reloads the current scene from scratch."
	)
	tune.command(
		"Game/Screenshot", func() -> void: _screenshot(tune), KEY_F12,
		"Saves a screenshot to docs/media/screenshots (for the devlog)."
	)


static func _screenshot(tune: Node) -> void:
	var image: Image = tune.get_viewport().get_texture().get_image()
	var folder: String = ProjectSettings.globalize_path(SCREENSHOT_DIR)
	DirAccess.make_dir_recursive_absolute(folder)
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-")
	image.save_png(folder.path_join("%s_screenshot.png" % stamp))
