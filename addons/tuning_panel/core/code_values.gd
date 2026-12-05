## code_values.json: saved values for settings made in code (Tune.number etc.).
## A saved value wins over the default written in the code.
class_name TpCodeValues
extends RefCounted

var path: String = ""
var _values: Dictionary = {}


func _init(file_path: String) -> void:
	path = file_path
	_values = TpJsonFile.read_object(path)


func has(id: String) -> bool:
	return _values.has(id)


func get_value(id: String) -> Variant:
	return _values.get(id)


## Stores [param changed] (id → value) on top of what's saved. False on failure.
func save(changed: Dictionary) -> bool:
	_values.merge(changed, true)
	return TpJsonFile.write(path, _values)
