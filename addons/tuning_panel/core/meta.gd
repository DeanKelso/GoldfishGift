## meta.json: descriptions, units, ranges and types for settings, by exact id or
## wildcard. Example:
##   {"player/speed": {"desc": "Controls how fast the player walks.", "unit": "m/s", "soft_max": 12},
##    "design/enemies/*.json|stats/hp": {"min": 1, "type": "whole"}}
## An exact id beats a wildcard; later wildcards beat earlier ones.
class_name TpMeta
extends RefCounted

var errors: PackedStringArray = []

var _exact: Dictionary = {}
var _wild: Array[Array] = []


## Reads [param path]. A missing file is fine (no meta).
static func load_file(path: String) -> TpMeta:
	var meta: TpMeta = TpMeta.new()
	if not FileAccess.file_exists(path):
		return meta
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		meta.errors.append("%s: not a JSON object, so it was ignored." % path)
		return meta
	for pattern: String in parsed:
		var entry: Variant = parsed[pattern]
		if not entry is Dictionary:
			continue
		if pattern.contains("*") or pattern.contains("?"):
			meta._wild.append([pattern, entry])
		else:
			meta._exact[pattern] = entry
	return meta


## Everything meta.json says about [param id] (empty when nothing).
func lookup(id: String) -> Dictionary:
	var found: Dictionary = {}
	for pair: Array in _wild:
		if id.match(pair[0]):
			found.merge(pair[1], true)
	if _exact.has(id):
		found.merge(_exact[id], true)
	return found
