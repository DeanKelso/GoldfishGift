## Runs the main scene for a moment, saves a screenshot to .godot/snap.png, quits.
## Used by tools/snap.sh to check the screen without opening the editor.
extends SceneTree

var _left := 90


func _initialize() -> void:
	root.add_child(load("res://src/main.tscn").instantiate())


func _process(_dt: float) -> bool:
	_left -= 1
	if _left == 0:
		root.get_viewport().get_texture().get_image().save_png("res://.godot/snap.png")
		print("SNAP saved .godot/snap.png")
		return true
	return false
