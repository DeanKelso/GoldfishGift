## Gilligin: placeholder pixel sprite drawn in code (swap for real art later), swims with FishMotion.
## Wanders on its own; tap the water to call him.
class_name Fish
extends Node2D

const SPRITE := [
	"......oo........",
	".....oOOo.....o.",
	"...oOOOOOOo..oO.",
	"..oOOOOwkOOooOO.",
	".oOOOOOkkOOOOOO.",
	"..oOOOOOOOOooOO.",
	"...oOOOOOOo..oO.",
	".....oOOo.....o.",
	"......oo........",
]

var water: Rect2
var motion: FishMotion
var target: Vector2
var _wander_left := 0.0
var _t := 0.0


## Where Gilligin may swim, in the tank's local coordinates. Safe to call again on resize.
func set_water(p_water: Rect2) -> void:
	water = p_water
	if motion == null:
		motion = FishMotion.new(water.get_center())
		target = motion.pos
	else:
		motion.pos = motion.pos.clamp(water.position, water.end)
		target = target.clamp(water.position, water.end)


func call_to(p: Vector2) -> void:
	target = p.clamp(water.position, water.end)
	_wander_left = Tune.number("fish/linger_after_call", 4.0, {unit = "s", min = 0.0,
		desc = "How long Gilligin hangs around where you tapped before wandering again."})


func _process(dt: float) -> void:
	if motion == null:
		return
	_t += dt
	var p := {
		accel = Tune.number("fish/accel", 220.0, {unit = "px/s²", min = 10.0, desc = "How quickly Gilligin speeds up / turns."}),
		max_speed = Tune.number("fish/max_speed", 70.0, {unit = "px/s", min = 5.0, desc = "Top swim speed."}),
		drag = Tune.number("fish/drag", 2.5, {min = 0.0, desc = "How fast he glides to a stop when he arrives."}),
		arrive_radius = Tune.number("fish/arrive_radius", 6.0, {unit = "px", min = 1.0, desc = "How close counts as 'arrived'."}),
	}
	_wander_left -= dt
	if _wander_left <= 0.0:
		target = Vector2(randf_range(water.position.x, water.end.x), randf_range(water.position.y, water.end.y))
		_wander_left = randf_range(2.0, Tune.number("fish/wander_max_wait", 6.0, {unit = "s", min = 0.5,
			desc = "Longest time before he picks a new spot to swim to."}))
	motion.step(dt, target, water, p)
	var bob := sin(_t * Tune.number("fish/bob_speed", 2.0, {desc = "Idle bob speed."})) * Tune.number("fish/bob_px", 1.5, {unit = "px", desc = "Idle bob height."})
	position = motion.pos + Vector2(0, bob)
	queue_redraw()


func _draw() -> void:
	var s: float = Tune.number("fish/pixel_scale", 3.0, {min = 1.0, max = 8.0, desc = "Size of one sprite pixel on screen."})
	var w: int = SPRITE[0].length()
	var h: int = SPRITE.size()
	var face: int = motion.facing if motion else 1
	for r in h:
		for c in w:
			var ch: String = SPRITE[r][c]
			if ch == ".":
				continue
			var cx := (w - 1 - c) if face > 0 else c
			draw_rect(Rect2((cx - w / 2.0) * s, (r - h / 2.0) * s, s, s), Palette.FISH[ch])
