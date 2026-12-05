## The word files: valid guesses, daily answers, special words, Dean's schedule.
## Files live in res://design/words (built by tools/build_words.py, edited by hand).
class_name WordLists
extends RefCounted

var answers: Array = []
var schedule: Dictionary = {}  # "YYYY-MM-DD" -> word
var _valid: Dictionary = {}    # word -> true
const DEFAULT_SPECIAL_MESSAGE := "You found a special word!"

var _special: Dictionary = {}  # word -> theme
var _messages: Dictionary = {}  # special word -> Dean's celebration message


static func load_from(dir: String) -> WordLists:
	var l := WordLists.new()
	l.set_valid(parse_lines(_read(dir.path_join("valid.txt"))))
	l.answers = parse_lines(_read(dir.path_join("answers.txt")))
	l.set_special(parse_special(_read(dir.path_join("special.json"))))
	l.set_special_messages(parse_special_messages(_read(dir.path_join("special.json"))))
	l.schedule = parse_schedule(_read(dir.path_join("schedule.json")))
	return l


func set_valid(words: Array) -> void:
	_valid = {}
	for w in words:
		_valid[w] = true


func set_special(words: Dictionary) -> void:
	_special = words


func set_special_messages(m: Dictionary) -> void:
	_messages = m


func special_message(word: String) -> String:
	return _messages.get(word.to_lower(), DEFAULT_SPECIAL_MESSAGE)


## special.json entries with a "message" -> {word: message}.
static func parse_special_messages(text: String) -> Dictionary:
	var out := {}
	var d: Variant = _json(text)
	if d is Dictionary and d.get("words") is Array:
		for e: Variant in d.words:
			if e is Dictionary and str(e.get("message", "")).strip_edges() != "":
				out[str(e.get("word", "")).to_lower()] = str(e.message)
	return out


func is_valid(word: String) -> bool:
	var w := word.to_lower()
	return _valid.has(w) or _special.has(w)


func is_special(word: String) -> bool:
	return _special.has(word.to_lower())


static func parse_lines(text: String) -> Array:
	var out: Array = []
	for line in text.split("\n"):
		var w := line.strip_edges().to_lower()
		if w != "" and not w.begins_with("#"):
			out.append(w)
	return out


static func parse_special(text: String) -> Dictionary:
	var data: Variant = _json(text)
	var out := {}
	if data is Dictionary:
		for e in data.get("words", []):
			if e is Dictionary and e.get("word") is String:
				out[e.word.strip_edges().to_lower()] = str(e.get("theme", ""))
	return out


static func parse_schedule(text: String) -> Dictionary:
	var data: Variant = _json(text)
	var out := {}
	if data is Dictionary and data.get("days") is Dictionary:
		var days: Dictionary = data.days
		for k in days:
			if str(k).length() == 10 and days[k] is String:
				out[str(k)] = days[k].strip_edges().to_lower()
	return out


## Parses JSON quietly: bad or empty text gives null instead of an engine error.
static func _json(text: String) -> Variant:
	var j := JSON.new()
	return j.data if j.parse(text) == OK else null


static func _read(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
