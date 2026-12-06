## Ball physics in the tank: floats up and bobs at the surface, but bonks and flicks knock it
## underwater and off the glass and sand. Plain class with a sim step so tests drive it.
## p: radius, buoyancy (px/s² up while under its rest line), gravity (px/s² down above it),
##    drag (water, per s), air_drag (above the surface), settle (extra drag while it sits in the surface),
##    bounce (0..1), float_depth (0..1 of the ball under water at rest). Buoyancy grows with how much is under.
class_name BallMotion
extends RefCounted

const MAX_HOP := 3.0  # radii it may fly above the surface

var pos := Vector2.ZERO
var vel := Vector2.ZERO
var spin := 0.0  # radians, for drawing the stripes turning


func _init(start: Vector2 = Vector2.ZERO) -> void:
	pos = start


## Where its centre floats at rest: mostly above the water line.
func rest_y(water: Rect2, p: Dictionary) -> float:
	var r := float(p.get("radius", 12.0))
	return water.position.y - r * (1.0 - 2.0 * float(p.get("float_depth", 0.3)))


func kick(v: Vector2) -> void:
	vel += v


func step(dt: float, water: Rect2, p: Dictionary) -> void:
	var r := float(p.get("radius", 12.0))
	var fd := clampf(float(p.get("float_depth", 0.3)), 0.05, 0.95)
	var sub := clampf((pos.y + r - water.position.y) / (2.0 * r), 0.0, 1.0)  # how much is under water
	if sub > fd:
		vel.y -= float(p.get("buoyancy", 600.0)) * (sub - fd) / (1.0 - fd) * dt
	else:
		vel.y += float(p.get("gravity", 900.0)) * (fd - sub) / fd * dt
	var drag := lerpf(float(p.get("air_drag", 0.3)), float(p.get("drag", 2.0)), sub)
	if sub > 0.0 and sub < 1.0:
		drag += float(p.get("settle", 3.0))  # bobbing at the surface dies down
	vel *= exp(-drag * dt)
	pos += vel * dt
	spin += vel.x / maxf(r, 1.0) * dt
	var bounce := float(p.get("bounce", 0.6))
	if pos.x < water.position.x + r:
		pos.x = water.position.x + r
		vel.x = absf(vel.x) * bounce
	elif pos.x > water.end.x - r:
		pos.x = water.end.x - r
		vel.x = -absf(vel.x) * bounce
	if pos.y > water.end.y - r:
		pos.y = water.end.y - r
		vel.y = -absf(vel.y) * bounce
	elif pos.y < water.position.y - r * MAX_HOP:
		pos.y = water.position.y - r * MAX_HOP
		vel.y = absf(vel.y) * bounce
