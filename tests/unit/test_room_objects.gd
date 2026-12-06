extends GutTest
## Room decor is made of real nodes Dean can drag/resize in the editor (not painted by RoomView).

const OBJECTS := ["Window", "Shelf", "Shelf/Books", "Plant", "Figurine", "DragonPlush", "FoodBox"]

var _main: Node


func before_each() -> void:
	# not added to the tree, so main.gd's _ready (save, autoloads) never runs
	_main = load("res://src/main.tscn").instantiate()


func after_each() -> void:
	_main.free()


func test_every_room_object_is_its_own_node() -> void:
	var room := _main.get_node("Room")
	for path: String in OBJECTS:
		var n := room.get_node_or_null(path) as Control
		assert_not_null(n, "%s should be a node under Room" % path)


func test_room_objects_show_in_the_editor() -> void:
	var room := _main.get_node("Room")
	for path: String in OBJECTS:
		var n := room.get_node_or_null(path)
		if n == null:
			continue
		var s := n.get_script() as Script
		assert_true(s != null and s.is_tool(), "%s draws in the editor (@tool)" % path)


func test_room_objects_start_inside_their_parent() -> void:
	var room := _main.get_node("Room")
	for path: String in OBJECTS:
		var n := room.get_node_or_null(path) as Control
		if n == null:
			continue
		assert_between(n.anchor_left, 0.0, 1.0, path)
		assert_between(n.anchor_right, n.anchor_left, 1.0, path)
		assert_between(n.anchor_top, 0.0, 1.0, path)
		assert_between(n.anchor_bottom, n.anchor_top, 1.0, path)
