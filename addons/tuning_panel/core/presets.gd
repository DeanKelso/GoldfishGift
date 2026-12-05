## Named sets of values in a folder (one JSON file per preset), e.g.
## res://tuning/presets/snappy.json.
class_name TpPresets
extends RefCounted

var _dir: String


func _init(folder: String) -> void:
	_dir = folder


func save(name: String, values: Dictionary) -> bool:
	return TpJsonFile.write(_file(name), values)


func values_of(name: String) -> Dictionary:
	return TpJsonFile.read_object(_file(name))


## Preset names, sorted.
func list() -> PackedStringArray:
	var names: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(_dir)
	if dir == null:
		return names
	for file: String in dir.get_files():
		if file.ends_with(".json"):
			names.append(file.get_basename())
	names.sort()
	return names


func _file(name: String) -> String:
	return _dir.path_join(name.validate_filename() + ".json")
