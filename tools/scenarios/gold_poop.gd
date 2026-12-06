## Gold poop: hungry Gilligin eats a meal, a few seconds later poops gold nuggets that sink
## to the sand; tapping one flies its coins to the counter.
extends RefCounted


func run(s) -> void:
	var m = s.main
	m.state.junk.clear()
	m.state.hunger = 0.0
	m._on_ate(25)  # a full meal's worth of flakes
	s.log("gold due %.1f" % m.state.gold_due)
	await s.wait(float(m.gold_cfg.delay_secs) + 1.4)
	await s.shot("pooping")
	await s.wait(6.0)
	s.log("nuggets: %s" % [m.state.junk.filter(func(j): return j.kind == "gold_poop").map(func(j): return j.value)])
	await s.shot("on_sand")
	var tank: Control = s.node("Tank")
	var i: int = m.state.junk.size() - 1
	_tap(tank, tank.junk_pos(m.state.junk[i]) + Vector2(0, -6))
	await s.wait(0.25)
	await s.shot("collect")
	s.log("coins %d" % m.state.coins)


func _tap(tank: Control, local: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = local
	e.global_position = tank.global_position + local
	tank._gui_input(e)
