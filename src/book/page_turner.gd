## Shows one page at a time and turns to another with the page-curl shader.
## Two slots (SlotA/SlotB in page_turner.tscn), each a SubViewport that draws a page scene.
## Forward: the next page waits underneath while the top page curls away.
## Back: the previous page comes back from the spine and lays down on top.
class_name PageTurner
extends Control

signal turned

var busy := false
var _slots: Array[SubViewportContainer] = []
var _top := 0


func _ready() -> void:
	for slot: SubViewportContainer in [$SlotA, $SlotB]:
		slot.material = slot.material.duplicate()  # own progress per slot
		_slots.append(slot)
	move_child(_slots[_top], -1)  # the visible slot is drawn last and gets the taps
	resized.connect(_apply_knobs)
	_apply_knobs()


## Shows a page instantly (no animation).
func show_page(page: Control) -> void:
	_place(_slots[_top], page)
	_clear(_slots[1 - _top])
	_set_progress(_slots[_top], 0.0)


func current_page() -> Control:
	return _page_in(_slots[_top])


func turn_to(page: Control, back := false) -> void:
	if busy or page == current_page():
		return
	busy = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_apply_knobs()
	var top := _slots[_top]
	var other := _slots[1 - _top]
	if back:
		_set_progress(other, 1.0)
		_place(other, page)
		move_child(other, -1)
		await _animate(other, 1.0, 0.0)
	else:
		_set_progress(other, 0.0)
		_place(other, page)
		await _animate(top, 0.0, 1.0)
		move_child(other, -1)
	_clear(top)
	_set_progress(top, 0.0)
	_top = 1 - _top
	busy = false
	mouse_filter = Control.MOUSE_FILTER_PASS
	turned.emit()


func _animate(slot: SubViewportContainer, from: float, to: float) -> void:
	var secs := Tune.whole("book/turn_ms", 380, {min = 50, max = 3000, unit = "ms", desc = "How long a page turn takes."}) / 1000.0
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(v: float) -> void: _set_progress(slot, v), from, to, secs)
	await tw.finished


func _set_progress(slot: SubViewportContainer, v: float) -> void:
	(slot.material as ShaderMaterial).set_shader_parameter("progress", v)


func _apply_knobs() -> void:
	var aspect := size.x / maxf(size.y, 1.0)
	for slot in _slots:
		var m := slot.material as ShaderMaterial
		m.set_shader_parameter("aspect", aspect)
		m.set_shader_parameter("shade", Tune.number("book/curl_shade", 1.0, {min = 0.0, max = 1.0, desc = "How dark the curl shading and shadow get."}))
		m.set_shader_parameter("radius", Tune.number("book/curl_radius", 0.16, {min = 0.02, max = 0.5, desc = "Size of the curl (bigger = rounder, more rolled page). In page heights."}))
		m.set_shader_parameter("angle_deg", Tune.number("book/curl_angle", 14.0, {min = -45.0, max = 45.0, unit = "°", desc = "Tilt of the fold. Positive lifts the bottom corner first."}))
		m.set_shader_parameter("shadow_width", Tune.number("book/shadow_width", 0.08, {min = 0.0, max = 0.4, desc = "Soft shadow the turning page drops on the next page."}))


func _place(slot: SubViewportContainer, page: Control) -> void:
	var vp := slot.get_child(0) as SubViewport
	if page.get_parent() == vp:
		return
	_clear(slot)
	if page.get_parent():
		page.get_parent().remove_child(page)
	vp.add_child(page)
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _clear(slot: SubViewportContainer) -> void:
	var vp := slot.get_child(0)
	for c in vp.get_children():
		vp.remove_child(c)


func _page_in(slot: SubViewportContainer) -> Control:
	var vp := slot.get_child(0)
	return vp.get_child(0) as Control if vp.get_child_count() > 0 else null
