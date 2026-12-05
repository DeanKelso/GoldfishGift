## What the game does while the panel is open. Default: keeps running, mouse
## freed for the panel (and given back as it was on close). Hold Alt to give the
## mouse back to the game. Options: pause while open, game speed (slow-mo).
class_name TpPanelState
extends RefCounted

var is_open: bool = false
## Pause the game while the panel is open.
var pause_while_open: bool = false
## The game's time scale set from the panel (1 = normal).
var game_speed: float = 1.0

# Anything with mouse_mode, paused and time_scale (TpEngine, or a fake in tests).
var _engine: Object
var _mouse_before: int = Input.MOUSE_MODE_VISIBLE
var _we_paused: bool = false


func _init(engine: Object) -> void:
	_engine = engine


func open() -> void:
	if is_open:
		return
	is_open = true
	_mouse_before = _engine.mouse_mode
	_engine.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if pause_while_open and not _engine.paused:
		_engine.paused = true
		_we_paused = true


func close() -> void:
	if not is_open:
		return
	is_open = false
	_engine.mouse_mode = _mouse_before
	if _we_paused:
		_engine.paused = false
		_we_paused = false


## Alt pressed ([param held] true) or released while the panel is open.
func alt_held(held: bool) -> void:
	if not is_open:
		return
	_engine.mouse_mode = _mouse_before if held else Input.MOUSE_MODE_VISIBLE


## Turns pausing on/off; applies at once when the panel is open.
func set_pause_while_open(on: bool) -> void:
	pause_while_open = on
	if not is_open:
		return
	if on and not _engine.paused:
		_engine.paused = true
		_we_paused = true
	elif not on and _we_paused:
		_engine.paused = false
		_we_paused = false


## Sets how fast the game runs (0.25 = quarter speed).
func set_game_speed(speed: float) -> void:
	game_speed = maxf(speed, 0.0)
	_engine.time_scale = game_speed


func reset_game_speed() -> void:
	set_game_speed(1.0)
