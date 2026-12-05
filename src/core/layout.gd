## Screen layout from design/ui/layout.json: id -> [x, y, w, h] in % of the screen.
class_name Layout
extends RefCounted

var _rects: Dictionary = {}


static func load_from(path: String) -> Layout:
	return from_text(FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "{}")


static func from_text(text: String) -> Layout:
	var l := Layout.new()
	var j := JSON.new()
	if j.parse(text) == OK and j.data is Dictionary:
		for k in j.data:
			var v: Variant = j.data[k]
			if v is Array and v.size() == 4:
				l._rects[k] = v
	return l


func has(id: String) -> bool:
	return _rects.has(id)


func rect(id: String, screen: Vector2) -> Rect2:
	if not _rects.has(id):
		return Rect2()
	var r: Array = _rects[id]
	return Rect2(screen.x * r[0] / 100.0, screen.y * r[1] / 100.0, screen.x * r[2] / 100.0, screen.y * r[3] / 100.0)
