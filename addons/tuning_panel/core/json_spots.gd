## (From Blood Farmer.) Finds where each plain value (number, text, true/false, null) sits in a JSON
## file's text, so one value can be swapped without rewriting the file: the
## owner's layout, spacing and key order stay exactly as they were.
##
## Paths are keys and list indexes joined by "/", e.g. "heart_levels/1/feed_needed".
## Objects and lists themselves have no spot, only what's inside them.
class_name TpJsonSpots
extends RefCounted

const SEPARATOR: String = "/"


## Every plain value's path to its spot: x = where it starts, y = how long it is.
## Broken JSON gives whatever was found before the break.
static func find(text: String) -> Dictionary[String, Vector2i]:
	var spots: Dictionary[String, Vector2i] = {}
	_value(text, _skip_space(text, 0), "", spots)
	return spots


## Joins [param path] and [param key] the way [method find] names paths.
static func join(path: String, key: Variant) -> String:
	return str(key) if path.is_empty() else path + SEPARATOR + str(key)


# Reads the value starting at [param at]; returns where it ends.
static func _value(text: String, at: int, path: String, spots: Dictionary[String, Vector2i]) -> int:
	if at >= text.length():
		return at
	match text[at]:
		"{":
			return _object(text, at, path, spots)
		"[":
			return _list(text, at, path, spots)
		'"':
			var end: int = _string_end(text, at)
			spots[path] = Vector2i(at, end - at)
			return end
	var stop: int = at
	while stop < text.length() and not text[stop] in [",", "}", "]", " ", "\t", "\n", "\r"]:
		stop += 1
	spots[path] = Vector2i(at, stop - at)
	return stop


static func _object(
	text: String, at: int, path: String, spots: Dictionary[String, Vector2i]
) -> int:
	var index: int = _skip_space(text, at + 1)
	while index < text.length() and text[index] != "}":
		if text[index] == ",":
			index = _skip_space(text, index + 1)
			continue
		if text[index] != '"':
			return text.length()
		var key_end: int = _string_end(text, index)
		var key: String = str(JSON.parse_string(text.substr(index, key_end - index)))
		index = _skip_space(text, key_end)
		if index >= text.length() or text[index] != ":":
			return text.length()
		index = _value(text, _skip_space(text, index + 1), join(path, key), spots)
		index = _skip_space(text, index)
	return index + 1


static func _list(text: String, at: int, path: String, spots: Dictionary[String, Vector2i]) -> int:
	var index: int = _skip_space(text, at + 1)
	var count: int = 0
	while index < text.length() and text[index] != "]":
		if text[index] == ",":
			index = _skip_space(text, index + 1)
			continue
		index = _skip_space(text, _value(text, index, join(path, count), spots))
		count += 1
	return index + 1


# Where the text starting with a quote at [param at] ends (just past its closing quote).
static func _string_end(text: String, at: int) -> int:
	var index: int = at + 1
	while index < text.length():
		if text[index] == "\\":
			index += 2
			continue
		if text[index] == '"':
			return index + 1
		index += 1
	return text.length()


static func _skip_space(text: String, at: int) -> int:
	var index: int = at
	while index < text.length() and text[index] in [" ", "\t", "\n", "\r"]:
		index += 1
	return index
