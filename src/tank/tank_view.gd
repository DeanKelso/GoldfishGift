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
## She popped coin bubble [param index] (of [member coin_bubbles]).
signal bubble_popped(index: int)
## She tapped the coin pile.
signal pile_tapped
## She tapped Gilligin while he's fainted (main opens the revive card).
signal fainted_fish_tapped

const FLAKE := Color("#e05a3a")
const COIN := Color("#f4c542")
const COIN_DARK := Color("#b8860b")

var fish: Fish
var flakes := FlakeField.new()
var hungry := true  # set by main from the hunger meter
var fainted := false:  # set by main; he floats belly-up and a tap on him asks to revive
	set(v):
		fainted = v
		if fish:
			fish.fainted = v
var coin_bubbles: Array = []  # main points this at GameState.coin_bubbles ({value, x, y})
var coin_pile := 0  # coins in the bonus pile on the sand (0 = none)
var coin_pile_x := 0.5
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
		var bubble := bubble_at(p)
		if hit >= 0:
			pop_at(junk_pos(junk[hit]))
			junk_tapped.emit(hit)
		elif bubble >= 0:
			pop_at(bubble_pos(coin_bubbles[bubble]))
			bubble_popped.emit(bubble)
		elif coin_pile > 0 and p.distance_to(pile_pos() + Vector2(0, -8.0 * _pile_scale())) <= 12.0 * _pile_scale():
			pop_at(pile_pos())
			pile_tapped.emit()
		elif fainted:
			if p.distance_to(fish.position) <= _tune("faint/tap_radius", 32.0, {min = 8.0, max = 120.0, unit = "px", desc = "How close to fainted Gilligin a tap must be to open the revive card."}):
				fainted_fish_tapped.emit()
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
	if j.kind == "gold_poop":
		bob = 0.0  # heavy: sinks and lies still
	return Vector2(lerpf(w.position.x + margin, w.end.x - margin, float(j.x)),
		lerpf(top, flake_floor(), float(j.y)) + bob)


## Junk 0..1 spot for a tank-local point (where Gilligin poops).
func junk_spot(p: Vector2) -> Vector2:
	var w := water_rect()
	var margin := 16.0
	var top := w.position.y + _tune("junk/top_gap_px", 40.0, {})
	return Vector2(clampf(inverse_lerp(w.position.x + margin, w.end.x - margin, p.x), 0.0, 1.0),
		clampf(inverse_lerp(top, flake_floor(), p.y), 0.0, 1.0))


## Where a coin bubble is right now: wandering slowly around its spot in the water.
func bubble_pos(b: Dictionary) -> Vector2:
	var w := water_rect().grow(-_bubble_r() - 6.0)
	var seed := float(b.x) * 13.0 + float(b.y) * 7.0
	var sp := _tune("idle/drift_speed", 0.35, {min = 0.0, max = 5.0, desc = "How fast coin bubbles wander."})
	var amp := _tune("idle/drift_px", 30.0, {min = 0.0, max = 200.0, unit = "px", desc = "How far coin bubbles wander from their spot."})
	var home := w.position + w.size * Vector2(float(b.x), float(b.y))
	var p := home + Vector2(sin(_t * sp + seed), cos(_t * sp * 0.7 + seed * 1.3)) * amp
	return p.clamp(w.position, w.end)


## Index of the coin bubble under [param p] (topmost first), or -1.
func bubble_at(p: Vector2) -> int:
	var r := _bubble_r() + _tune("idle/tap_slack_px", 8.0, {min = 0.0, max = 40.0, unit = "px", desc = "Extra room around a coin bubble that still pops it."})
	for i in range(coin_bubbles.size() - 1, -1, -1):
		if p.distance_to(bubble_pos(coin_bubbles[i])) <= r:
			return i
	return -1


## Bottom centre of the bonus coin pile, on the sand.
func pile_pos() -> Vector2:
	var w := water_rect()
	# kept out of the far-left corner, where the "Daily word ready" badge sits
	return Vector2(lerpf(w.position.x + w.size.x * 0.3, w.end.x - 24.0, coin_pile_x), flake_floor() + 4.0)


func _bubble_r() -> float:
	return _tune("idle/bubble_px", 14.0, {min = 4.0, max = 40.0, unit = "px", desc = "Radius of a coin bubble."})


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
	_sink_gold(dt)
	queue_redraw()


## Gold poop sinks to the sand.
func _sink_gold(dt: float) -> void:
	var depth := maxf(1.0, flake_floor() - water_rect().position.y)
	var step := dt * _tune("junk/gold_sink_px_s", 120.0, {min = 1.0, max = 400.0, unit = "px/s", desc = "How fast gold poop sinks."}) / depth
	for j: Dictionary in junk:
		if j.kind == "gold_poop" and float(j.y) < 1.0:
			j.y = minf(1.0, float(j.y) + step)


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
	var gold_px := px * _tune("junk/gold_scale", 1.5, {min = 0.5, max = 4.0, desc = "How much bigger gold poop is drawn than other junk."})
	for j: Dictionary in junk:
		JunkArt.draw(self, str(j.kind), junk_pos(j), gold_px if j.kind == "gold_poop" else px)
	if coin_pile > 0:
		_draw_pile(pile_pos())
	var br := _bubble_r()
	for b: Dictionary in coin_bubbles:
		var c := bubble_pos(b)
		draw_circle(c, br, Color(1, 1, 1, 0.18))
		draw_arc(c, br, 0.0, TAU, 24, Color(1, 1, 1, 0.75), 1.5)
		draw_circle(c, br * 0.5, COIN_DARK)
		draw_circle(c, br * 0.4, COIN)
		draw_rect(Rect2(c + Vector2(-br * 0.55, -br * 0.6), Vector2(3, 3)), Color(1, 1, 1, 0.8))
	for b in _bubbles:
		draw_rect(Rect2(b, Vector2(3, 3)), Color(1, 1, 1, 0.6))
	for i in flakes.count():
		var f: Vector2 = flakes.positions()[i]
		draw_rect(Rect2(f + Vector2(sin(_t * 2.0 + i) * 2.0, 0), Vector2(3, 3)), FLAKE)
	draw_rect(Rect2(0, 0, size.x, 4), Color(1, 1, 1, 0.35))
	if Engine.is_editor_hint():
		_draw_preview_fish()


func _draw_pile(bottom: Vector2) -> void:
	var k := _pile_scale()
	var rows := [[-8, -4, 0, 4, 8], [-6, -2, 2, 6], [-4, 0, 4], [-2, 2]]
	for r in rows.size():
		for dx: int in rows[r]:
			var c := bottom + Vector2(dx, -3 - r * 4) * k
			draw_rect(Rect2(c - Vector2(3, 2) * k, Vector2(6, 4) * k), COIN_DARK)
			draw_rect(Rect2(c - Vector2(2, 2) * k, Vector2(4, 3) * k), COIN)


func _pile_scale() -> float:
	return _tune("idle/pile_scale", 2.0, {min = 0.5, max = 5.0, desc = "How big the bonus coin pile is drawn."})


func _draw_preview_fish() -> void:
	var s := 3.0
	var c0 := size / 2.0
	for r in Fish.SPRITE.size():
		for c in Fish.SPRITE[r].length():
			var ch: String = Fish.SPRITE[r][c]
			if ch != ".":
				draw_rect(Rect2(c0 + Vector2(15 - c - 8, r - 4.5) * s, Vector2(s, s)), Palette.FISH[ch])
