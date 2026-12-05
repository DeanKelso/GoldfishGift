## Rotating compliments from design/compliments.json: random order, no repeats until
## every line has been shown, then a fresh pass. `seen` is saved in GameState.
## Drop a ComplimentLabel into any scene to show one.
class_name Compliments
extends RefCounted

## Set by main once the save is loaded; ComplimentLabel reads from it (null in tests).
static var shared: Compliments

var lines: Array
var seen: Array  # same Array as GameState.compliments_seen when built from a save
var _rng := RandomNumberGenerator.new()


func _init(p_lines: Array, p_seen: Array, seed_value: int = 0) -> void:
	lines = p_lines
	seen = p_seen
	for i in range(seen.size() - 1, -1, -1):
		if not lines.has(seen[i]):
			seen.remove_at(i)
	if seed_value != 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()


## The next compliment ("" if the list is empty).
func next() -> String:
	if lines.is_empty():
		return ""
	var fresh := lines.filter(func(l: String) -> bool: return not seen.has(l))
	if fresh.is_empty():
		seen.clear()
		fresh = lines.duplicate()
	var line: String = fresh[_rng.randi_range(0, fresh.size() - 1)]
	seen.append(line)
	return line


## {"lines": [...]} -> trimmed, non-empty lines. Bad JSON gives [].
static func parse(text: String) -> Array:
	var j := JSON.new()
	var d: Variant = j.data if text != "" and j.parse(text) == OK else null
	var out: Array = []
	if d is Dictionary and d.get("lines") is Array:
		for l: Variant in d.lines:
			var t := str(l).strip_edges()
			if t != "":
				out.append(t)
	return out


static func load_from(path: String, state: GameState) -> Compliments:
	var text := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	return Compliments.new(parse(text), state.compliments_seen)
