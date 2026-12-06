## The tank screen as it opens.
extends RefCounted


func run(s) -> void:
	await s.wait(0.5)
	await s.shot("tank")
