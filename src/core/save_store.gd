## Reads/writes the save as JSON. Keeps the previous save as <path>.bak and falls back to it
## if the main file is broken.
class_name SaveStore
extends RefCounted


static func write(path: String, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if FileAccess.file_exists(path) and not _parse(FileAccess.get_file_as_string(path)).is_empty():
		DirAccess.copy_absolute(path, path + ".bak")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	return true


static func read(path: String) -> Dictionary:
	for p in [path, path + ".bak"]:
		if FileAccess.file_exists(p):
			var d := _parse(FileAccess.get_file_as_string(p))
			if not d.is_empty():
				return d
	return {}


static func _parse(text: String) -> Dictionary:
	var j := JSON.new()
	if j.parse(text) != OK or not (j.data is Dictionary):
		return {}
	return _fix_numbers(j.data)


## JSON gives every number as float; turn whole numbers back into ints so saves round-trip.
static func _fix_numbers(v: Variant) -> Variant:
	if v is Dictionary:
		var out := {}
		for k in v:
			out[k] = _fix_numbers(v[k])
		return out
	if v is Array:
		return v.map(_fix_numbers)
	if v is float and v == floorf(v) and absf(v) < 9.0e15:
		return int(v)
	return v
