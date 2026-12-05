## Gilligin's swimming physics: steer toward a target, eased arrival, speed cap, stay in water.
## p: {accel, max_speed, drag, arrive_radius} — all tunable (see fish.gd).
class_name FishMotion
extends RefCounted

var pos: Vector2
var vel: Vector2 = Vector2.ZERO
var facing: int = 1


func _init(start: Vector2 = Vector2.ZERO) -> void:
	pos = start


func step(dt: float, target: Vector2, water: Rect2, p: Dictionary) -> void:
	var to := target - pos
	var dist := to.length()
	var slow_radius: float = p.arrive_radius * 6.0
	var want_speed: float = p.max_speed * clampf(dist / slow_radius, 0.0, 1.0)
	var desired := to.normalized() * want_speed if dist > p.arrive_radius else Vector2.ZERO
	vel += (desired - vel).limit_length(p.accel * dt)
	vel -= vel * minf(1.0, p.drag * dt) * (0.0 if dist > p.arrive_radius else 1.0)
	vel = vel.limit_length(p.max_speed)
	pos += vel * dt
	var clamped := pos.clamp(water.position, water.end)
	if clamped.x != pos.x:
		vel.x = 0.0
	if clamped.y != pos.y:
		vel.y = 0.0
	pos = clamped
	if absf(vel.x) > 2.0:
		facing = 1 if vel.x > 0.0 else -1
