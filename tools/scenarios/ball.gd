## Ball: unlock drops it in with a splash; it floats; Gilligin goes for it and bonks it (tips + play);
## a swipe on the ball flicks it.
extends RefCounted


func run(s) -> void:
	var m = s.main
	m.state.junk.clear()
	m.state.play = 40.0
	var tank: TankView = s.node("Tank")
	m._unlock_ball()
	await s.wait(0.35)
	await s.shot("drop")
	await s.wait(2.5)
	s.log("floating at y=%.1f (water line %.0f)" % [tank.ball.motion.pos.y, tank.ball_rect().position.y])
	await s.shot("floating")
	tank._ball_wait = 0.0
	var bonks := [0]
	tank.ball_bonked.connect(func(_p: Vector2) -> void: bonks[0] += 1)
	var t := 0.0
	while bonks[0] == 0 and t < 8.0:
		await s.wait(0.1)
		t += 0.1
	await s.wait(0.15)
	s.log("bonks=%d after %.1fs play=%.0f tips_today=%d coins=%d" % [bonks[0], t, m.state.play, m.state.ball_tips_today, m.state.coins])
	await s.shot("bonk")
	var b: Vector2 = tank.ball.motion.pos
	_mouse(tank, b, true)
	_move(tank, b + Vector2(-30, 20))
	await s.wait(0.05)
	_move(tank, b + Vector2(-90, 70))
	_mouse(tank, b + Vector2(-90, 70), false)
	s.log("flick vel=%s" % tank.ball.motion.vel)
	await s.wait(0.25)
	await s.shot("flick")


func _mouse(tank: Control, p: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = p
	tank._gui_input(e)


func _move(tank: Control, p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	tank._gui_input(e)
