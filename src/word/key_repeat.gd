## Hold-to-repeat timing for a key (Backspace): fires once on press, then after
## `delay` seconds repeats every `rate` seconds until released. Pure logic, no nodes.
class_name KeyRepeat
extends RefCounted

const MAX_PER_TICK := 3  # a frame hitch never deletes a whole row at once

var held := false
var _t := 0.0
var _started := false


## Returns how many presses to fire now (always 1).
func press() -> int:
	held = true
	_t = 0.0
	_started = false
	return 1


func release() -> void:
	held = false


## Call every frame; returns how many repeat presses to fire this frame.
func tick(dt: float, delay: float, rate: float) -> int:
	if not held:
		return 0
	_t += dt
	var n := 0
	if not _started:
		if _t < delay:
			return 0
		_started = true
		_t -= delay
		n = 1
	rate = maxf(rate, 0.01)
	while _t >= rate and n < MAX_PER_TICK:
		_t -= rate
		n += 1
	if n >= MAX_PER_TICK:
		_t = 0.0
	return n
