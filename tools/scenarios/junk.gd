## Junk: a dirty tank fills with grime + a sock/boot/dragon toy + a present; tapping one
## cleans it (bubble pop, coins fly up), and opening the present sets off confetti.
extends RefCounted


func run(s) -> void:
	var m = s.main
	m._set_needs(m.state.hunger, 10.0)  # dirty: ~7 junk on its way
	m._process(0.0)
	for kind in ["sock", "boot", "dragon_toy"]:
		m.state.junk.append({kind = kind, x = randf(), y = randf()})
	m._spawn_present()
	m.show_state()
	await s.wait(0.4)
	s.log("junk in tank: %d, coins %d, clean %.0f" % [m.state.junk.size(), m.state.coins, m.state.clean])
	await s.shot("dirty")
	var tank: Control = s.node("Tank")
	_tap(tank, tank.junk_pos(m.state.junk[0]) + Vector2(0, -4))
	await s.wait(0.25)
	await s.shot("cleaning")
	var present := -1
	for i in m.state.junk.size():
		if m.state.junk[i].kind == "present":
			present = i
	_tap(tank, tank.junk_pos(m.state.junk[present]) + Vector2(0, -6))
	await s.wait(0.3)
	await s.shot("present")
	s.log("junk left: %d, coins %d, clean %.0f, unlocks %s" % [m.state.junk.size(), m.state.coins, m.state.clean, m.state.unlocks])


func _tap(tank: Control, local: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = local
	e.global_position = tank.global_position + local
	tank._gui_input(e)
