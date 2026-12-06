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
var _react := ""     # "hop" | "sad" | "spin" | "" (none)
var _react_t := 0.0
var _chase_t := 0.0  # > 0 while chasing food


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


## Swim straight at a point (food). Call every frame while chasing; he wanders again soon after.
func chase(p: Vector2) -> void:
	target = p.clamp(water.position, water.end)
	_wander_left = 0.6
	_chase_t = 0.3


## Where his mouth is, in tank coordinates (front of the sprite).
func mouth() -> Vector2:
	if motion == null:
		return Vector2.ZERO
	var s: float = Tune.number("fish/pixel_scale", 3.0, {min = 1.0, max = 8.0, desc = "Size of one sprite pixel on screen."})
	return motion.pos + Vector2(motion.facing * SPRITE[0].length() * s * 0.45, 0.0)


## Word game result: "hop" (win), "sad" (lose), "spin" (special word).
func react(kind: String) -> void:
	_react = kind
	_react_t = 0.0


## Extra offset + tilt from the current reaction (zero when done).
func _reaction(dt: float) -> Array:
	if _react == "":
		return [Vector2.ZERO, 0.0]
	_react_t += dt
	var dur := Tune.number("fish/sad_secs", 2.5, {min = 0.2, max = 10.0, unit = "s", desc = "How long Gilligin stays sad after a lost word."}) if _react == "sad" 		else Tune.number("fish/react_secs", 1.2, {min = 0.2, max = 5.0, unit = "s", desc = "How long the happy hop / spin lasts."})
	var k := _react_t / dur
	if k >= 1.0:
		_react = ""
		return [Vector2.ZERO, 0.0]
	var hop := Tune.number("fish/hop_px", 14.0, {min = 0.0, max = 60.0, unit = "px", desc = "How high Gilligin hops when happy."})
	match _react:
		"hop":
			return [Vector2(0, -absf(sin(k * PI * 3.0)) * hop * (1.0 - k)), 0.0]
		"spin":
			return [Vector2(0, -sin(k * PI) * hop), k * TAU * 2.0]
		_:  # sad: droops, sinks a little, then recovers
			var e := sin(k * PI)
			return [Vector2(0, e * hop * 0.4), e * Tune.number("fish/sad_tilt", 0.4, {min = 0.0, max = 1.5, unit = "rad", desc = "How far Gilligin droops when sad."})]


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
	_chase_t -= dt
	if _chase_t > 0.0:
		var boost := Tune.number("food/chase_speed_mult", 1.6, {min = 1.0, max = 4.0, desc = "How much faster Gilligin swims when chasing food."})
		p.max_speed *= boost
		p.accel *= boost
	_wander_left -= dt
	if _wander_left <= 0.0:
		target = Vector2(randf_range(water.position.x, water.end.x), randf_range(water.position.y, water.end.y))
		_wander_left = randf_range(2.0, Tune.number("fish/wander_max_wait", 6.0, {unit = "s", min = 0.5,
			desc = "Longest time before he picks a new spot to swim to."}))
	motion.step(dt, target, water, p)
	var bob := sin(_t * Tune.number("fish/bob_speed", 2.0, {desc = "Idle bob speed."})) * Tune.number("fish/bob_px", 1.5, {unit = "px", desc = "Idle bob height."})
	var r := _reaction(dt)
	position = motion.pos + Vector2(0, bob) + r[0]
	rotation = r[1] * (motion.facing if r[1] != 0.0 and _react == "sad" else 1)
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
