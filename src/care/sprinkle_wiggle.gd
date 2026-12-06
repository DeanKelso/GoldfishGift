## Spots side-to-side shakes of the food box from its x position, frame by frame.
## A stroke is "real" once it has travelled min_px in one direction; a real stroke right
## after a real stroke the other way is a shake, and a shake over the water drops a pinch.
class_name SprinkleWiggle
extends RefCounted

var min_px: float
var per_shake: int
var warm_up := 0  # shakes after picking it up that only loosen the flakes
var _shakes := 0
var _last_x := NAN
var _real_dir := 0  # direction of the last real stroke (-1, 1, 0 = none yet)
var _dir := 0  # direction of the stroke in progress
var _len := 0.0
var _counted := false  # the stroke in progress already became real


func _init(p_min_px := 15.0, p_per_shake := 3) -> void:
	min_px = p_min_px
	per_shake = p_per_shake


## Give the box's x each frame. Returns flakes to drop this frame.
func feed(x: float, over_water: bool) -> int:
	if is_nan(_last_x):
		_last_x = x
		return 0
	var dx := x - _last_x
	_last_x = x
	if dx == 0.0:
		return 0
	var s := 1 if dx > 0.0 else -1
	if s != _dir:
		_dir = s
		_len = 0.0
		_counted = false
	_len += absf(dx)
	if _counted or _len < min_px:
		return 0
	_counted = true
	var shake := _real_dir == -s
	_real_dir = s
	if not shake:
		return 0
	_shakes += 1
	return per_shake if over_water and _shakes > warm_up else 0


## Call when the box is picked up, so an old stroke can't count.
func reset() -> void:
	_last_x = NAN
	_real_dir = 0
	_dir = 0
	_len = 0.0
	_counted = false
	_shakes = 0
