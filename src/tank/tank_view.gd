@tool
## The water: gradient, sand, swaying plants, bubbles. Spawns Gilligin at runtime; tap to call him.
## Draws inside this Control's rect — move/resize it in the editor (shows a preview fish there).
class_name TankView
extends Control

var fish: Fish
var _bubbles: Array = []
var _t := 0.0


func _ready() -> void:
	resized.connect(_on_resized)
	if Engine.is_editor_hint():
		set_process(false)
		return
	fish = Fish.new()
	add_child(fish)
	_on_resized()


func water_rect() -> Rect2:
	var sand_h := size.y * 0.1
	return Rect2(Vector2(30, 24), size - Vector2(60, 24 + sand_h + 24))


func _on_resized() -> void:
	if fish:
		fish.set_water(water_rect())
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		fish.call_to((e as InputEventMouseButton).position)
		accept_event()


func _tune(id: String, value: float, opts: Dictionary) -> float:
	var t := get_node_or_null("/root/Tune")
	return t.number(id, value, opts) if t else value


func _process(dt: float) -> void:
	_t += dt
	if randf() < dt * _tune("tank/bubbles_per_sec", 1.5, {min = 0.0, desc = "How many bubbles rise per second."}):
		_bubbles.append(Vector2(randf_range(0, size.x), size.y * 0.9))
	for i in _bubbles.size():
		_bubbles[i] += Vector2(sin(_t * 3.0 + i) * 6.0 * dt, -30.0 * dt)
	_bubbles = _bubbles.filter(func(b: Vector2) -> bool: return b.y > 0)
	queue_redraw()


func _draw() -> void:
	var bands := 12
	for i in bands:
		draw_rect(Rect2(0, size.y * i / bands, size.x, size.y / bands + 1), Palette.WATER_TOP.lerp(Palette.WATER_BOTTOM, float(i) / (bands - 1)))
	var sand_y := size.y * 0.9
	draw_rect(Rect2(0, sand_y, size.x, size.y - sand_y), Palette.SAND)
	for x in range(0, int(size.x), 18):
		draw_rect(Rect2(x, sand_y + 6 + (x % 3) * 4, 6, 3), Palette.SAND_DARK)
	for i in 5:
		var px := 40 + i * (size.x - 80) / 4.0
		for hseg in 14 + (i % 2) * 6:
			draw_rect(Rect2(px + sin(hseg / 3.0 + _t * 1.5 + i) * 4.0, sand_y - hseg * 4, 6, 4), Palette.PLANT)
	for b in _bubbles:
		draw_rect(Rect2(b, Vector2(3, 3)), Color(1, 1, 1, 0.6))
	draw_rect(Rect2(0, 0, size.x, 4), Color(1, 1, 1, 0.35))
	if Engine.is_editor_hint():
		_draw_preview_fish()


func _draw_preview_fish() -> void:
	var s := 3.0
	var c0 := size / 2.0
	for r in Fish.SPRITE.size():
		for c in Fish.SPRITE[r].length():
			var ch: String = Fish.SPRITE[r][c]
			if ch != ".":
				draw_rect(Rect2(c0 + Vector2(15 - c - 8, r - 4.5) * s, Vector2(s, s)), Palette.FISH[ch])
