## Small helpers for reading and writing whole JSON files.
class_name TpJsonFile
extends RefCounted


## The object in [param path], or an empty one when missing or broken.
static func read_object(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


## Writes [param data] to [param path] (making folders). False on failure.
static func write(path: String, data: Variant) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var out: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if out == null:
		return false
	out.store_string(JSON.stringify(data, "\t"))
	out.close()
	return true
