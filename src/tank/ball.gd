## The ball in the tank: BallMotion physics + a placeholder beach ball drawn in code
## (red/white stripes that turn as it rolls). Swap art later via ART_ID; keep the same radius/pivot (centre).
## Every feel number is a `ball/*` knob on F3.
class_name Ball
extends Node2D

const ART_ID := "tank/ball"  # asset id for the real sprite (M5)
const RED := Color("#d8402f")
const WHITE := Color("#fbf4e6")
const OUTLINE := Color("#3a2113")

var motion := BallMotion.new()


## Physics knobs, read live so F3 changes apply instantly.
func params() -> Dictionary:
	return {
		radius = Tune.number("ball/radius", 13.0, {min = 4.0, max = 40.0, unit = "px", desc = "Size of the ball."}),
		buoyancy = Tune.number("ball/buoyancy", 700.0, {min = 0.0, max = 3000.0, unit = "px/s²", desc = "How hard it floats up when fully under water. Higher = pops up faster, stays near the surface."}),
		gravity = Tune.number("ball/gravity", 900.0, {min = 0.0, max = 3000.0, unit = "px/s²", desc = "How hard it falls back when it's above the water."}),
		drag = Tune.number("ball/drag", 1.6, {min = 0.0, max = 10.0, unit = "/s", desc = "Water drag. Higher = slows down sooner under water."}),
		air_drag = Tune.number("ball/air_drag", 0.3, {min = 0.0, max = 5.0, unit = "/s", desc = "Drag above the water."}),
		settle = Tune.number("ball/settle", 2.5, {min = 0.0, max = 15.0, unit = "/s", desc = "Extra damping while it sits in the surface. Lower = bobs longer."}),
		bounce = Tune.number("ball/bounce", 0.6, {min = 0.0, max = 1.0, desc = "How much speed it keeps bouncing off the glass and sand."}),
		float_depth = Tune.number("ball/float_depth", 0.3, {min = 0.05, max = 0.95, desc = "How much of the ball sits under water at rest."}),
	}


func step(dt: float, water: Rect2) -> void:
	motion.step(dt, water, params())
	position = motion.pos
	queue_redraw()


func radius() -> float:
	return Tune.number("ball/radius", 13.0, {min = 4.0, max = 40.0, unit = "px", desc = "Size of the ball."})


func _draw() -> void:
	var r := radius()
	draw_circle(Vector2.ZERO, r + 2.0, OUTLINE)
	draw_circle(Vector2.ZERO, r, WHITE)
	# Three red stripes as wedges that turn with the spin.
	for i in 3:
		var a := motion.spin + i * TAU / 3.0
		var pts := PackedVector2Array([Vector2.ZERO])
		for k in 7:
			pts.append(Vector2.from_angle(a + k * (TAU / 6.0) / 6.0) * r)
		draw_colored_polygon(pts, RED)
	draw_circle(Vector2.ZERO, r * 0.22, Color("#f4c542"))
	draw_circle(Vector2(-r * 0.4, -r * 0.45), r * 0.18, Color(1, 1, 1, 0.75))
