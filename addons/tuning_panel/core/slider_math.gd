## Slider ranges, steps and nudges. Sliders cover a sensible range around the
## value (not the hard limits), and steps are 1% of that range: Shift fine (×0.1),
## Ctrl coarse (×10).
class_name TpSliderMath
extends RefCounted

const FINE: float = 0.1
const COARSE: float = 10.0
const STEPS_PER_RANGE: float = 100.0


## The range used when none is given: 0.25× to 3× the value (mirrored for
## negatives), or 0 to 1 for zero.
static func auto_range(center: float) -> Vector2:
	if center > 0.0:
		return Vector2(center * 0.25, center * 3.0)
	if center < 0.0:
		return Vector2(center * 3.0, center * 0.25)
	return Vector2(0.0, 1.0)


## What the slider covers for [param setting], always inside its hard limits.
static func soft_range(setting: TpSetting) -> Vector2:
	var span: Vector2 = (
		Vector2(setting.soft_low, setting.soft_high)
		if setting.has_soft
		else auto_range(_number(setting.saved_value))
	)
	if setting.has_low:
		span = Vector2(maxf(span.x, setting.low), maxf(span.y, setting.low))
	if setting.has_high:
		span = Vector2(minf(span.x, setting.high), minf(span.y, setting.high))
	if span.y <= span.x:
		if setting.has_low and setting.has_high and setting.high > setting.low:
			span = Vector2(setting.low, setting.high)
		else:
			span.y = span.x + 1.0
	return span


## Moves the slider range so it sits around the current value.
static func recenter(setting: TpSetting) -> void:
	var span: Vector2 = auto_range(_number(setting.value))
	setting.has_soft = true
	setting.soft_low = span.x
	setting.soft_high = span.y


## One step for [param setting]: 1% of the slider range, ×0.1 with
## [param fine], ×10 with [param coarse]. Whole numbers step at least 1.
static func step(setting: TpSetting, fine: bool, coarse: bool) -> float:
	var span: Vector2 = soft_range(setting)
	var size: float = (span.y - span.x) / STEPS_PER_RANGE
	if fine:
		size *= FINE
	elif coarse:
		size *= COARSE
	if setting.type == "whole":
		return maxf(1.0, roundf(size))
	return size


## The value one step up ([param direction] 1) or down (-1), inside the hard limits.
static func nudge(setting: TpSetting, direction: int, fine: bool, coarse: bool) -> float:
	var next: float = _number(setting.value) + direction * step(setting, fine, coarse)
	if setting.has_low:
		next = maxf(next, setting.low)
	if setting.has_high:
		next = minf(next, setting.high)
	return next


static func _number(input: Variant) -> float:
	return float(input) if input is float or input is int else 0.0
