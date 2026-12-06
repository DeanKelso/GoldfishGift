## Death + revive: he faints and floats belly-up; tapping him opens the revive card;
## Revive takes 20% of her coins and he rolls back over, hungry.
extends RefCounted


func run(s) -> void:
	var m = s.main
	m.state.junk.clear()
	m.state.coins = 420
	m._faint_now()
	await s.wait(12.0)
	var tank: Control = s.node("Tank")
	s.log("fish y=%.0f scale=%s" % [tank.fish.position.y, tank.fish.scale])
	await s.shot("belly_up")
	_tap(tank, tank.fish.position)
	await s.wait(0.2)
	s.log("card visible=%s text=%s" % [s.node("ReviveCard").visible, s.node("ReviveCard/Card/VBox/Revive").text])
	await s.shot("card")
	s.node("ReviveCard/Card/VBox/Revive").pressed.emit()
	await s.wait(1.0)
	s.log("after: fainted=%s coins=%d hunger=%.0f scale=%s" % [m.state.fainted, m.state.coins, m.state.hunger, tank.fish.scale])
	await s.shot("revived")


func _tap(tank: Control, local: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = local
	e.global_position = tank.global_position + local
	tank._gui_input(e)
