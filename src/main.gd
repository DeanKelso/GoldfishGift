## Entry scene. The screen is laid out in main.tscn — move things in the editor.
## This script only loads/saves and fills in the labels and meters.
extends Control

const SAVE_PATH := "user://save.json"

var state: GameState
var _autosave_left := 0.0


func _ready() -> void:
	state = GameState.from_dict(SaveStore.read(SAVE_PATH))
	for b: Button in [%Photo, %Menu, %ReadyBadge, %Shop, %Play, %Coupons]:
		b.pressed.connect(_on_nav.bind(b.name))
	show_state()
	%GamesBook.setup(state, WordLists.load_from("res://design/words"))
	%GamesBook.coins_changed.connect(func() -> void:
		show_state()
		save_game())
	Tune.command("Save/Save now", save_game, KEY_NONE, "Writes the save file immediately.")
	Tune.command("Save/Wipe save", _wipe, KEY_NONE, "Deletes the save and starts fresh (testing only).")
	Tune.command("Debug/Reset today's Wordle", _reset_word, KEY_NONE, "Clears today's guesses so you can play it again. Coins stay.")


func show_state() -> void:
	%Coins.text = str(state.coins)
	%Hunger.value = state.hunger
	%Clean.value = state.clean
	var h := (state.hunger + state.clean) / 2.0
	%Mood.text = "%s · %s" % [state.fish_name, "happy" if h > 70 else ("okay" if h > 35 else "sad")]


func _process(dt: float) -> void:
	_autosave_left -= dt
	if _autosave_left <= 0.0:
		_autosave_left = Tune.number("save/autosave_every", 10.0, {unit = "s", min = 1.0, desc = "How often the game autosaves."})
		save_game()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save_game()


func save_game() -> void:
	if state == null:
		return
	state.last_seen_unix = int(Time.get_unix_time_from_system())
	SaveStore.write(SAVE_PATH, state.to_dict())


func _wipe() -> void:
	state = GameState.new()
	save_game()
	show_state()


func _reset_word() -> void:
	state.word.reset_today()
	save_game()
	%GamesBook.restart_word()


func _on_nav(id: String) -> void:
	match id:
		"Play", "ReadyBadge":
			%GamesBook.open()
		_:
			print("nav: ", id)  # other screens come in M3


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k and k.pressed and not k.echo and k.keycode == KEY_P and not %GamesBook.visible:
		%GamesBook.open()  # P = PLAY
		get_viewport().set_input_as_handled()
