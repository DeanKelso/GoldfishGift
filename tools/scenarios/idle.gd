## Idle coins: back after 8 hours, coin bubbles drift in the water with a bonus pile on the
## sand; popping a bubble flies its coins up to the counter.
extends RefCounted


func run(s) -> void:
	var m = s.main
	m._away(8.0 * 3600.0)
	m._refill()  # fed + clean again, so the shot is about the coins
	m._pile_now()
	await s.wait(0.6)
	s.log("bubbles: %s, pile %d, coins %d" % [m.state.coin_bubbles.map(func(b): return b.value), m.state.coin_pile, m.state.coins])
	await s.shot("bubbles")
	var tank: Control = s.node("Tank")
	_tap(tank, tank.bubble_pos(m.state.coin_bubbles[0]))
	await s.wait(0.25)
	await s.shot("pop")
	_tap(tank, tank.pile_pos() + Vector2(0, -16))
	await s.wait(0.9)
	s.log("after: bubbles %d, pile %d, coins %d" % [m.state.coin_bubbles.size(), m.state.coin_pile, m.state.coins])
	await s.shot("collected")


func _tap(tank: Control, local: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = local
	e.global_position = tank.global_position + local
	tank._gui_input(e)
