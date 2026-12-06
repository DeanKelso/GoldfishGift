@tool
## The water: gradient, sand, swaying plants, bubbles, food flakes. Spawns Gilligin at runtime;
## tap to call him. While he is hungry he chases flakes and eats them (ate signal); flakes left
## on the bottom too long rot (rotted signal) and turn into junk.
## Draws inside this Control's rect — move/resize it in the editor (shows a preview fish there).
class_name TankView
extends Control

signal ate(flakes: int)
signal rotted(flakes: int)
## She tapped junk item [param index] (of [member junk]).
signal junk_tapped(index: int)

const FLAKE := Color("#e05a3a")

var fish: Fish
var flakes := FlakeField.new()
var hungry := true  # set by main from the hunger meter
var junk: Array = []  # main points this at GameState.junk ({kind, x, y}, 0..1 across the sand)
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


## Bottom where flakes come to rest (just inside Gilligin's reach).
func flake_floor() -> float:
	return water_rect().end.y + 6.0


## Flakes from the food box: a small spread around the box mouth (global). Ignored outside the water.
func drop_flakes(mouth_global: Vector2, n: int) -> void:
	var p := mouth_global - global_position
	var w := water_rect()
	var above := _tune("food/drop_above_px", 90.0, {min = 0.0, max = 400.0, unit = "px", desc = "How far above the water the box can be and still drop flakes in."})
	if p.x < w.position.x or p.x > w.end.x or p.y > flake_floor() or p.y < -above:
		return
	var spread := _tune("food/spread_px", 10.0, {min = 0.0, max = 60.0, unit = "px", desc = "How widely one pinch of flakes scatters."})
	for i in n:
		flakes.add(Vector2(p.x + randf_range(-spread, spread), maxf(p.y, 2.0) + randf_range(0.0, spread * 0.5)))


func _on_resized() -> void:
	if fish:
		fish.set_water(water_rect())
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var p := (e as InputEventMouseButton).position
		var hit := junk_at(p)
		if hit >= 0:
			pop_at(junk_pos(junk[hit]))
			junk_tapped.emit(hit)
		else:
			fish.call_to(p)
		accept_event()


## Where a junk item sits (tank-local, bottom centre): spread through the water, from just
## under the surface down to the sand, bobbing gently.
func junk_pos(j: Dictionary) -> Vector2:
	var w := water_rect()
	var margin := 16.0
	var top := w.position.y + _tune("junk/top_gap_px", 40.0, {min = 0.0, max = 400.0, unit = "px", desc = "Gap between the water surface and the highest junk."})
	var bob := sin(_t * _tune("junk/bob_speed", 1.2, {min = 0.0, max = 10.0, desc = "How fast junk bobs in the water."}) + float(j.x) * 17.0) 			* _tune("junk/bob_px", 2.0, {min = 0.0, max = 20.0, unit = "px", desc = "How far junk bobs up and down."})
	return Vector2(lerpf(w.position.x + margin, w.end.x - margin, float(j.x)),
		lerpf(top, flake_floor(), float(j.y)) + bob)


## Index of the junk under [param p] (topmost first), or -1.
func junk_at(p: Vector2) -> int:
	var r := _tune("junk/tap_radius", 22.0, {min = 4.0, max = 60.0, unit = "px", desc = "How close a tap must be to junk to clean it."})
	var lift := Vector2(0, -2.0 * _junk_px())  # aim at the middle of the art, not its base
	for i in range(junk.size() - 1, -1, -1):
		if p.distance_to(junk_pos(junk[i]) + lift) <= r:
			return i
	return -1


## A little burst of bubbles where junk was cleaned.
func pop_at(p: Vector2) -> void:
	var spread := 8.0
	for i in int(_tune("junk/pop_bubbles", 6.0, {min = 0.0, max = 30.0, desc = "Bubbles that burst out when junk is cleaned."})):
		_bubbles.append(p + Vector2(randf_range(-spread, spread), randf_range(-spread, 0.0)))


func _junk_px() -> float:
	return _tune("junk/art_px", 4.0, {min = 1.0, max = 6.0, unit = "px", desc = "Size of one pixel of junk art."})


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
	_feed_step(dt)
	queue_redraw()


func _feed_step(dt: float) -> void:
	var gone := flakes.step(dt, flake_floor(),
		_tune("food/sink_px_s", 18.0, {min = 1.0, max = 200.0, unit = "px/s", desc = "How fast flakes sink."}),
		_tune("food/rot_secs", 25.0, {min = 1.0, max = 300.0, unit = "s", desc = "How long a flake lies on the bottom before it turns into junk."}))
	if gone > 0:
		rotted.emit(gone)
	if not hungry or flakes.count() == 0:
		return
	fish.chase(flakes.nearest(fish.motion.pos))
	var r := _tune("food/eat_radius", 10.0, {min = 1.0, max = 40.0, unit = "px", desc = "How close a flake must be to Gilligin (mouth or middle) to get eaten."})
	var eaten := flakes.eat_near(fish.mouth(), r) + flakes.eat_near(fish.motion.pos, r)
	if eaten > 0:
		ate.emit(eaten)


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
	var px := _junk_px()
	for j: Dictionary in junk:
		JunkArt.draw(self, str(j.kind), junk_pos(j), px)
	for b in _bubbles:
		draw_rect(Rect2(b, Vector2(3, 3)), Color(1, 1, 1, 0.6))
	for i in flakes.count():
		var f: Vector2 = flakes.positions()[i]
		draw_rect(Rect2(f + Vector2(sin(_t * 2.0 + i) * 2.0, 0), Vector2(3, 3)), FLAKE)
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
