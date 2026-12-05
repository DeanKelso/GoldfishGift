## Runs once before all tests (GUT's pre-run hook). Anything that writes to disk
## gets pointed at TestPaths here, so tests never touch the player's real save.
## Nothing writes files yet; save paths get redirected here once SaveService exists.
extends GutHookScript


func run() -> void:
	pass
