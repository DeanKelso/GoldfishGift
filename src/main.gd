## Entry: builds the screen from design/ui/layout.json, loads the save, autosaves.
extends Node2D

const SAVE_PATH := "user://save.json"

var state: GameState
var hud: Hud
var _autosave_left := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Palette.BARK_DARK)
	state = GameState.from_dict(SaveStore.read(SAVE_PATH))
	var screen := get_viewport_rect().size
	var layout := Layout.load_from("res://design/ui/layout.json")
	var room := RoomView.new()
	add_child(room)
	room.setup(layout.rect("room", screen), layout.rect("dragon", screen))
	var tank := TankView.new()
	add_child(tank)
	tank.setup(layout.rect("tank", screen))
	var ui := CanvasLayer.new()
	add_child(ui)
	hud = Hud.new()
	ui.add_child(hud)
	hud.build(layout, screen)
	hud.nav_pressed.connect(_on_nav)
	hud.show_state(state)
	Tune.command("Save/Save now", save_game, KEY_NONE, "Writes the save file immediately.")
	Tune.command("Save/Wipe save", _wipe, KEY_NONE, "Deletes the save and starts fresh (testing only).")


func _process(dt: float) -> void:
	_autosave_left -= dt
	if _autosave_left <= 0.0:
		_autosave_left = Tune.number("save/autosave_every", 10.0, {unit = "s", min = 1.0, desc = "How often the game autosaves."})
		save_game()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save_game()


func save_game() -> void:
	state.last_seen_unix = int(Time.get_unix_time_from_system())
	SaveStore.write(SAVE_PATH, state.to_dict())


func _wipe() -> void:
	state = GameState.new()
	save_game()
	hud.show_state(state)


func _on_nav(id: String) -> void:
	print("nav: ", id)  # screens come in M2/M3
