## A/B testing. Start: the current values become A and a copy becomes B (active).
## Changes go to whichever is active; flip swaps them live. Finish keeps the
## active values, cancel goes back to A. Saved to a file after every change so
## a crash doesn't lose it.
class_name TpAbSession
extends RefCounted

## "A", "B", or "" when no test is running.
var active: String = ""

var _registry: TpRegistry
var _path: String
var _a: Dictionary = {}
var _b: Dictionary = {}


func _init(registry: TpRegistry, path: String) -> void:
	_registry = registry
	_path = path


func is_running() -> bool:
	return not active.is_empty()


## Starts a test. False (and nothing changes) when one is already running.
func start() -> bool:
	if is_running():
		return false
	_a = _registry.snapshot()
	_b = _a.duplicate()
	active = "B"
	_persist()
	return true


## The values of profile "A" or "B" (the active one is read live).
func profile(name: String) -> Dictionary:
	if name == active:
		return _registry.snapshot()
	return _a if name == "A" else _b


## Swaps to the other profile and applies its values to the game at once.
func flip() -> void:
	if not is_running():
		return
	_store_active()
	active = "A" if active == "B" else "B"
	_registry.apply(_a if active == "A" else _b)
	_persist()


## Each value that differs: {"id", "a", "b"}.
func differences() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var a: Dictionary = profile("A")
	var b: Dictionary = profile("B")
	for id: String in a:
		if b.has(id) and a[id] != b[id]:
			found.append({"id": id, "a": a[id], "b": b[id]})
	return found


## Call after any value change (Tune does): keeps the backup file current.
func on_changed() -> void:
	if is_running():
		_persist()


## Ends the test keeping the active profile's values (the caller saves them).
func finish() -> void:
	active = ""
	_a.clear()
	_b.clear()
	if FileAccess.file_exists(_path):
		DirAccess.remove_absolute(_path)


## Ends the test and puts every value back to A.
func cancel() -> void:
	if active == "B":
		var original: Dictionary = _a.duplicate()
		active = ""
		_registry.apply(original)
	finish()


## True when a test from an earlier run was left unfinished.
func has_saved_session() -> bool:
	var saved: Dictionary = TpJsonFile.read_object(_path)
	return saved.get("active", "") in ["A", "B"]


## Continues the unfinished test from the backup file.
func resume() -> bool:
	var saved: Dictionary = TpJsonFile.read_object(_path)
	if not saved.get("active", "") in ["A", "B"]:
		return false
	_a = saved.get("a", {})
	_b = saved.get("b", {})
	active = saved["active"]
	_registry.apply(_a if active == "A" else _b)
	return true


func _store_active() -> void:
	if active == "A":
		_a = _registry.snapshot()
	elif active == "B":
		_b = _registry.snapshot()


func _persist() -> void:
	TpJsonFile.write(_path, {"active": active, "a": profile("A"), "b": profile("B")})
