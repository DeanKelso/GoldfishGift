## The water: greybox gradient, sand, swaying plants, bubbles. Holds Gilligin. Tap to call him.
class_name TankView
extends Node2D

var area: Rect2
var fish: Fish
var _bubbles: Array = []
var _t := 0.0


func setup(p_area: Rect2) -> void:
	area = p_area
	fish = Fish.new()
	add_child(fish)
	var sand_h := area.size.y * 0.1
	fish.setup(Rect2(area.position + Vector2(30, 24), area.size - Vector2(60, 24 + sand_h + 24)))


func _unhandled_input(e: InputEvent) -> void:
	var at := Vector2.INF
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		at = (e as InputEventMouseButton).position
	elif e is InputEventScreenTouch and e.pressed:
		at = (e as InputEventScreenTouch).position
	if at != Vector2.INF and area.has_point(at):
		fish.call_to(at)
		get_viewport().set_input_as_handled()


func _process(dt: float) -> void:
	_t += dt
	if randf() < dt * Tune.number("tank/bubbles_per_sec", 1.5, {min = 0.0, desc = "How many bubbles rise per second."}):
		_bubbles.append(Vector2(randf_range(area.position.x, area.end.x), area.end.y - area.size.y * 0.1))
	for i in _bubbles.size():
		_bubbles[i] += Vector2(sin(_t * 3.0 + i) * 6.0 * dt, -30.0 * dt)
	_bubbles = _bubbles.filter(func(b: Vector2) -> bool: return b.y > area.position.y)
	queue_redraw()


func _draw() -> void:
	var bands := 12
	for i in bands:
		var y := area.position.y + area.size.y * i / bands
		draw_rect(Rect2(area.position.x, y, area.size.x, area.size.y / bands + 1), Palette.WATER_TOP.lerp(Palette.WATER_BOTTOM, float(i) / (bands - 1)))
	var sand_h := area.size.y * 0.1
	var sand_y := area.end.y - sand_h
	draw_rect(Rect2(area.position.x, sand_y, area.size.x, sand_h), Palette.SAND)
	for x in range(int(area.position.x), int(area.end.x), 18):
		draw_rect(Rect2(x, sand_y + 6 + (x % 3) * 4, 6, 3), Palette.SAND_DARK)
	for i in 5:
		var px := area.position.x + 40 + i * (area.size.x - 80) / 4.0
		for hseg in 14 + (i % 2) * 6:
			draw_rect(Rect2(px + sin(hseg / 3.0 + _t * 1.5 + i) * 4.0, sand_y - hseg * 4, 6, 4), Palette.PLANT)
	for b in _bubbles:
		draw_rect(Rect2(b, Vector2(3, 3)), Color(1, 1, 1, 0.6))
	draw_rect(Rect2(area.position, Vector2(area.size.x, 4)), Color(1, 1, 1, 0.35))
