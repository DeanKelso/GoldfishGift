## Debug commands and toggles for the Debug tab, e.g. "Time/Skip 60 seconds".
## The part before the first "/" is the section. Off in release builds.
class_name TpCommands
extends RefCounted


## One command or toggle.
class Entry:
	extends RefCounted
	var path: String = ""
	var section: String = ""
	var name: String = ""
	var description: String = ""
	## Its key binding name, "cmd/<path>".
	var action: String = ""
	var is_toggle: bool = false
	var on: bool = false
	var callback: Callable


## False in release builds: nothing runs.
var enabled: bool = true

var _entries: Dictionary[String, Entry] = {}
var _order: Array[Entry] = []


## Adds a command (or toggle, called with on/off). Replaces one with the same path.
func add(path: String, callback: Callable, is_toggle: bool, description: String) -> Entry:
	var entry: Entry = _entries.get(path, Entry.new())
	if not _entries.has(path):
		_order.append(entry)
	entry.path = path
	entry.section = path.get_slice("/", 0) if path.contains("/") else "General"
	entry.name = path.substr(path.find("/") + 1) if path.contains("/") else path
	entry.description = description
	entry.action = "cmd/" + path
	entry.is_toggle = is_toggle
	entry.callback = callback
	_entries[path] = entry
	return entry


func get_entry(path: String) -> Entry:
	return _entries.get(path)


## Section names in the order first used.
func sections() -> PackedStringArray:
	var found: PackedStringArray = []
	for entry: Entry in _order:
		if not found.has(entry.section):
			found.append(entry.section)
	return found


func in_section(section: String) -> Array[Entry]:
	return _order.filter(func(entry: Entry) -> bool: return entry.section == section)


func all() -> Array[Entry]:
	return _order.duplicate()


## Runs a command (flips a toggle). False when disabled or unknown.
func run(path: String) -> bool:
	var entry: Entry = _entries.get(path)
	if not enabled or entry == null:
		return false
	if entry.is_toggle:
		entry.on = not entry.on
		entry.callback.call(entry.on)
	else:
		entry.callback.call()
	return true
