## Screenshot runner: plays a scenario against the main scene and saves stills.
## Run through tools/snap.sh <scenario>; scenarios live in tools/scenarios/<name>.gd.
##
## A scenario is a plain script with `func run(s) -> void`. `s` is this runner:
##   s.main            the main scene (already in the tree)
##   s.node(path)      a node under main, e.g. s.node("%GamesBook")
##   await s.wait(sec) real seconds (never frames: the window isn't capped at 60 FPS)
##   await s.shot(nm)  saves .godot/snap/<scenario>_<nm>.png
##   s.log(text)       prints a line into the summary
## The run quits by itself after the scenario, or after TIMEOUT seconds.
extends SceneTree

const OUT_DIR := "res://.godot/snap"
const TIMEOUT := 60.0
const SNAP_SAVE := "user://snap_save.json"

var main: Node
var _name := ""


func _initialize() -> void:
	_name = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "home"
	var path := "res://tools/scenarios/%s.gd" % _name
	if not FileAccess.file_exists(path):
		print("SNAP-ERROR no scenario called '%s' (tools/scenarios/)" % _name)
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	# Never touch the real save: every run starts from a fresh throwaway one.
	for p: String in [SNAP_SAVE, SNAP_SAVE + ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	main.set("save_path", SNAP_SAVE)
	root.add_child(main)
	create_timer(TIMEOUT).timeout.connect(func() -> void:
		print("SNAP-ERROR scenario '%s' still running after %d s; stopped" % [_name, TIMEOUT])
		quit(1))
	_play.call_deferred(load(path).new())


func _play(scenario: Object) -> void:
	await wait(0.3)  # let the first frames settle
	await scenario.run(self)
	quit()


func node(path: String) -> Node:
	return main.get_node(path)


func wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func shot(shot_name: String) -> void:
	await process_frame
	await process_frame
	var file := "%s/%s_%s.png" % [OUT_DIR, _name, shot_name]
	root.get_viewport().get_texture().get_image().save_png(file)
	print("SNAP ", ProjectSettings.globalize_path(file))


func log(text: String) -> void:
	print("SNAP-LOG ", text)
