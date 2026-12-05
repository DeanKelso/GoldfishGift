## Rebindable keys. Order of who wins: your rebinds (user file) > studio defaults
## (default_keys.json in the addon) > the key given in code. Keys are written
## the way Godot names them: "F3", "Shift+F3", "Ctrl+S", "Semicolon", "Alt".
class_name TpKeyBindings
extends RefCounted

var _defaults: Dictionary = {}
var _code: Dictionary = {}
var _user: Dictionary = {}
var _user_path: String


func _init(defaults_path: String, user_path: String) -> void:
	_defaults = TpJsonFile.read_object(defaults_path)
	_user_path = user_path
	_user = TpJsonFile.read_object(user_path)


## The text for a key event, e.g. "Shift+F3".
static func text_of(event: InputEventKey) -> String:
	return event.as_text_keycode()


## [param key_text] the way people write it: "Semicolon" → ";".
static func pretty(key_text: String) -> String:
	var names: Dictionary = {"Semicolon": ";", "Comma": ",", "Period": ".", "Slash": "/",
		"Backslash": "\\", "Apostrophe": "'", "Bracketleft": "[", "Bracketright": "]",
		"Minus": "-", "Equal": "=", "Quoteleft": "`"}
	var parts: PackedStringArray = key_text.split("+")
	parts[parts.size() - 1] = names.get(parts[parts.size() - 1], parts[parts.size() - 1])
	return "+".join(parts)


## The text for a keycode with no modifiers, e.g. KEY_F4 → "F4".
static func text_of_key(keycode: Key) -> String:
	return OS.get_keycode_string(keycode)


## Registers an action with the key given in code (used unless overridden).
func add_action(action: String, key_text: String) -> void:
	_code[action] = key_text


## Every known action, sorted.
func actions() -> PackedStringArray:
	var all: Dictionary = {}
	for source: Dictionary in [_code, _defaults, _user]:
		for action: String in source:
			all[action] = true
	var names: PackedStringArray = PackedStringArray(all.keys())
	names.sort()
	return names


## The key for [param action], or "" when unbound.
func key_for(action: String) -> String:
	if _user.has(action):
		return str(_user[action])
	if _defaults.has(action):
		return str(_defaults[action])
	return str(_code.get(action, ""))


## Rebinds [param action] ("" unbinds it) and saves.
func set_key(action: String, key_text: String) -> void:
	_user[action] = key_text
	TpJsonFile.write(_user_path, _user)


## Drops every rebind, back to the defaults.
func reset_all() -> void:
	_user.clear()
	TpJsonFile.write(_user_path, _user)


## The actions bound to [param key_text], sorted.
func actions_for(key_text: String) -> PackedStringArray:
	var found: PackedStringArray = []
	if key_text.is_empty():
		return found
	for action: String in actions():
		if key_for(action) == key_text:
			found.append(action)
	return found


## Keys used by more than one action: key → actions.
func conflicts() -> Dictionary:
	var found: Dictionary = {}
	for action: String in actions():
		var key_text: String = key_for(action)
		if key_text.is_empty() or found.has(key_text):
			continue
		var users: PackedStringArray = actions_for(key_text)
		if users.size() > 1:
			found[key_text] = users
	return found
