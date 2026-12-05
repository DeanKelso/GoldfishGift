## Opens the games book, turns to Wordle, and saves stills mid-turn to .godot/turn_*.png.
## Run: godot --path . --resolution 390x844 -s tools/snap_book.gd
extends SceneTree

var _f := 0
var _main: Node
const SHOTS := [20, 26, 32, 38, 44]


func _initialize() -> void:
	_main = load("res://src/main.tscn").instantiate()
	root.add_child(_main)


func _process(_dt: float) -> bool:
	_f += 1
	if _f == 40:
		_main.get_node("%GamesBook").open()
	if _f == 50:
		_main.get_node("%GamesBook")._on_game_chosen("Wordle")
	if _f - 50 in SHOTS:
		var n := "res://.godot/turn_%02d.png" % (_f - 50)
		root.get_viewport().get_texture().get_image().save_png(n)
		print("SNAP ", n)
	return _f > 110
