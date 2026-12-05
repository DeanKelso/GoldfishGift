## The panel's remembered choices for this project: pins, side panel or window,
## pause while open, window size. Saved on every change.
class_name TpPrefs
extends RefCounted

var _path: String
var _data: Dictionary = {}


func _init(path: String) -> void:
	_path = path
	_data = TpJsonFile.read_object(path)


func get_value(key: String, fallback: Variant = null) -> Variant:
	return _data.get(key, fallback)


func set_value(key: String, value: Variant) -> void:
	_data[key] = value
	TpJsonFile.write(_path, _data)


## Pinned setting ids (id → true).
func pins() -> Dictionary:
	return _data.get("pins", {})


func set_pinned(id: String, pinned: bool) -> void:
	var all: Dictionary = pins().duplicate()
	if pinned:
		all[id] = true
	else:
		all.erase(id)
	set_value("pins", all)
