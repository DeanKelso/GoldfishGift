## Food flakes in the water (tank-local positions): they sink, land on the sand, and rot
## after lying there a while. Gilligin eats the ones near his mouth.
class_name FlakeField
extends RefCounted

var cap: int
var _pos: Array[Vector2] = []
var _landed: Array[float] = []  # seconds on the floor, -1 while still sinking


func _init(p_cap := 200) -> void:
	cap = p_cap


func add(p: Vector2) -> void:
	if _pos.size() >= cap:
		return
	_pos.append(p)
	_landed.append(-1.0)


## Sinks everything by sink * dt, stopping at floor_y. Returns how many rotted (and were removed).
func step(dt: float, floor_y: float, sink: float, rot_secs: float) -> int:
	var rotted := 0
	for i in range(_pos.size() - 1, -1, -1):
		var left := dt
		if _landed[i] < 0.0:
			var to_floor := (floor_y - _pos[i].y) / sink if sink > 0.0 else INF
			if to_floor > dt:
				_pos[i].y += sink * dt
				continue
			_pos[i].y = floor_y
			_landed[i] = 0.0
			left = dt - maxf(0.0, to_floor)
		_landed[i] += left
		if _landed[i] >= rot_secs:
			_remove(i)
			rotted += 1
	return rotted


## Removes the flakes within r of p. Returns how many.
func eat_near(p: Vector2, r: float) -> int:
	var eaten := 0
	for i in range(_pos.size() - 1, -1, -1):
		if _pos[i].distance_to(p) <= r:
			_remove(i)
			eaten += 1
	return eaten


## Closest flake to p, or null when there are none.
func nearest(p: Vector2) -> Variant:
	var best: Variant = null
	var best_d := INF
	for q in _pos:
		var d := q.distance_squared_to(p)
		if d < best_d:
			best_d = d
			best = q
	return best


func positions() -> Array[Vector2]:
	return _pos


func count() -> int:
	return _pos.size()


func clear() -> void:
	_pos.clear()
	_landed.clear()


func _remove(i: int) -> void:
	_pos.remove_at(i)
	_landed.remove_at(i)
