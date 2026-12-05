## The wooden keyboard tray under the book. Keys are nodes in keyboard_tray.tscn
## (move/rename them freely); each key's `code` says what it types.
class_name KeyboardTray
extends PanelContainer

signal key_pressed(code: String)


func _ready() -> void:
	for k in _keys():
		k.key_pressed.connect(key_pressed.emit)


## keys: letter -> WordScorer result (missing = not tried yet).
func show_colors(keys: Dictionary) -> void:
	for k in _keys():
		k.set_result(int(keys.get(k.code, -1)))


func _keys() -> Array[WordKey]:
	var out: Array[WordKey] = []
	for row in %Rows.get_children():
		for k in row.get_children():
			if k is WordKey:
				out.append(k)
	return out
