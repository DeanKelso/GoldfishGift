## Settings from JSON data files. Lists every number and yes/no (and words that
## have choices in meta), saves only the changed values into each file's own
## text so the layout stays byte for byte, and notices outside edits.
##
## Keys starting with "_" are skipped. An "_meta" object inside any object
## describes its siblings: {"speed": 4, "_meta": {"speed": {"desc": "...", "unit": "m/s"}}}.
class_name TpJsonSource
extends RefCounted

const META_KEY: String = "_meta"

## Problems reading files (broken JSON), as readable lines.
var errors: PackedStringArray = []

var _folders: PackedStringArray = []
var _disk: Dictionary[String, String] = {}
var _times: Dictionary[String, int] = {}
var _docs: Dictionary[String, Variant] = {}


func _init(folders: PackedStringArray) -> void:
	_folders = folders


## Reads every .json file in the folders (and their subfolders).
func load_all(registry: TpRegistry, meta: TpMeta) -> void:
	for folder: String in _folders:
		for path: String in _json_files(folder):
			_load_file(path, registry, meta)


## The data files read, in reading order.
func files() -> PackedStringArray:
	return PackedStringArray(_disk.keys())


## The file's data as it is now (with unsaved changes), for games that read
## whole files. Null when the file isn't loaded.
func doc(path: String) -> Variant:
	return _docs.get(path)


## Keeps the in-memory data in step after [param setting] changed.
func on_value(setting: TpSetting) -> void:
	if _docs.has(setting.file):
		_put(_docs[setting.file], setting.key, setting.value)


## Writes every changed data value. Returns files that couldn't be written.
func save_changed(registry: TpRegistry) -> PackedStringArray:
	var failed: PackedStringArray = []
	for path: String in _disk:
		var changed: Array[TpSetting] = registry.of_file(path).filter(
			func(setting: TpSetting) -> bool: return setting.is_changed()
		)
		if changed.is_empty():
			continue
		var text: String = _with_values(_disk[path], changed)
		var out: FileAccess = FileAccess.open(path, FileAccess.WRITE)
		if out == null:
			failed.append(path)
			continue
		out.store_string(text)
		out.close()
		_disk[path] = text
		_times[path] = FileAccess.get_modified_time(path)
		for setting: TpSetting in changed:
			setting.saved_value = setting.value
	return failed


## Data files with unsaved changes.
func changed_files(registry: TpRegistry) -> PackedStringArray:
	var found: PackedStringArray = []
	for path: String in _disk:
		if registry.of_file(path).any(func(setting: TpSetting) -> bool: return setting.is_changed()):
			found.append(path)
	return found


## Reads [param path] from disk again, throwing away unsaved changes.
func reload(path: String, registry: TpRegistry, meta: TpMeta) -> void:
	for setting: TpSetting in registry.of_file(path):
		registry.remove(setting.id)
	_load_file(path, registry, meta)


## Files whose text on disk changed since read or saved here; they're reloaded.
## With [param quick], only files with a new modified time are read (cheap
## enough to run every second).
func check_disk(registry: TpRegistry, meta: TpMeta, quick: bool) -> PackedStringArray:
	var changed: PackedStringArray = []
	for path: String in _disk.keys():
		var time: int = FileAccess.get_modified_time(path)
		if quick and time == _times[path]:
			continue
		_times[path] = time
		if FileAccess.get_file_as_string(path) != _disk[path]:
			reload(path, registry, meta)
			changed.append(path)
	return changed


func _load_file(path: String, registry: TpRegistry, meta: TpMeta) -> void:
	var text: String = FileAccess.get_file_as_string(path)
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		errors.append("%s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return
	_disk[path] = text
	_times[path] = FileAccess.get_modified_time(path)
	_docs[path] = json.data
	_walk(path, json.data, "", {}, registry, meta)


func _walk(
	path: String, value: Variant, key: String, leaf_meta: Dictionary, registry: TpRegistry, meta: TpMeta
) -> void:
	if value is Dictionary:
		var local: Variant = value.get(META_KEY, {})
		for name: String in value:
			if name.begins_with("_"):
				continue
			var child_meta: Variant = local.get(name, {}) if local is Dictionary else {}
			_walk(
				path,
				value[name],
				TpJsonSpots.join(key, name),
				child_meta if child_meta is Dictionary else {},
				registry,
				meta
			)
	elif value is Array:
		for index: int in value.size():
			_walk(path, value[index], TpJsonSpots.join(key, index), {}, registry, meta)
	else:
		var setting: TpSetting = _make(path, key, value, leaf_meta, meta)
		if setting != null:
			registry.add(setting)


func _make(path: String, key: String, value: Variant, leaf_meta: Dictionary, meta: TpMeta) -> TpSetting:
	var id: String = _id_of(path, key)
	var found: Dictionary = meta.lookup(id)
	var setting: TpSetting = TpSetting.new()
	if value is bool:
		setting.type = "yes_no"
	elif value is float or value is int:
		setting.type = "number"
		value = float(value)
	elif value is String and (leaf_meta.has("choices") or found.has("choices")):
		setting.type = "choice"
	else:
		return null
	setting.id = id
	setting.source = "data"
	setting.file = path
	setting.key = key
	setting.value = value
	setting.saved_value = value
	setting.apply_meta(leaf_meta, true)
	setting.apply_meta(found, true)
	return setting


# "design/enemies/rat.json|stats/hp": the folder's own name, the file inside it, the key.
func _id_of(path: String, key: String) -> String:
	for folder: String in _folders:
		var root: String = folder.trim_suffix("/") + "/"
		if path.begins_with(root):
			return folder.trim_suffix("/").get_file() + "/" + path.trim_prefix(root) + "|" + key
	return path + "|" + key


func _with_values(text: String, settings: Array[TpSetting]) -> String:
	var spots: Dictionary[String, Vector2i] = TpJsonSpots.find(text)
	var edits: Array = []
	for setting: TpSetting in settings:
		if spots.has(setting.key):
			edits.append([spots[setting.key], _written(setting)])
	# From the end backwards, so earlier spots stay where they were.
	edits.sort_custom(func(one: Array, two: Array) -> bool: return one[0].x > two[0].x)
	for edit: Array in edits:
		var spot: Vector2i = edit[0]
		text = text.substr(0, spot.x) + edit[1] + text.substr(spot.x + spot.y)
	return text


func _written(setting: TpSetting) -> String:
	match setting.type:
		"whole":
			return str(int(setting.value))
		"number":
			# 12.0 is written "12", like a person would.
			var number: float = setting.value
			if number == floorf(number) and absf(number) < 1e15:
				return str(int(number))
			return String.num(number)
		"yes_no":
			return "true" if setting.value else "false"
	return JSON.stringify(setting.value)


func _put(doc: Variant, key: String, value: Variant) -> void:
	var parts: PackedStringArray = key.split(TpJsonSpots.SEPARATOR)
	var at: Variant = doc
	for index: int in parts.size() - 1:
		at = at[int(parts[index])] if at is Array else at.get(parts[index])
		if at == null:
			return
	var last: String = parts[parts.size() - 1]
	if at is Array:
		at[int(last)] = value
	elif at is Dictionary:
		at[last] = value


func _json_files(folder: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(folder)
	if dir == null:
		return found
	var names: PackedStringArray = dir.get_files()
	names.sort()
	for name: String in names:
		if name.ends_with(".json"):
			found.append(folder.path_join(name))
	var subs: PackedStringArray = dir.get_directories()
	subs.sort()
	for sub: String in subs:
		if not sub.begins_with("."):
			found.append_array(_json_files(folder.path_join(sub)))
	return found
