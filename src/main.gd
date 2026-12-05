## Entry scene. The screen is laid out in main.tscn — move things in the editor.
## This script only loads/saves and fills in the labels and meters.
extends Control

const SAVE_PATH := "user://save.json"
const COMPLIMENTS_PATH := "res://design/compliments.json"

var state: GameState
var _autosave_left := 0.0
var _reaction := ""  # Gilligin's word-game reaction, played when the book closes
var _special := false


func _ready() -> void:
	state = GameState.from_dict(SaveStore.read(SAVE_PATH))
	for b: Button in [%Photo, %Menu, %ReadyBadge, %Shop, %Play, %Coupons]:
		b.pressed.connect(_on_nav.bind(b.name))
	Compliments.shared = Compliments.load_from(COMPLIMENTS_PATH, state)
	show_state()
	%GamesBook.setup(state, WordLists.load_from("res://design/words"))
	%GamesBook.coins_changed.connect(func() -> void:
		show_state()
		save_game())
	%GamesBook.word_finished.connect(_on_word_finished)
	%GamesBook.closed.connect(_on_book_closed)
	Tune.command("Save/Save now", save_game, KEY_NONE, "Writes the save file immediately.")
	Tune.command("Save/Wipe save", _wipe, KEY_NONE, "Deletes the save and starts fresh (testing only).")
	Tune.command("Debug/Reset today's Wordle", _reset_word, KEY_NONE, "Clears today's guesses so you can play it again. Coins stay.")


func show_state() -> void:
	%Coins.text = str(state.coins)
	%Hunger.value = state.hunger
	%Clean.value = state.clean
	var h := (state.hunger + state.clean) / 2.0
	%Mood.text = "%s · %s" % [state.fish_name, "happy" if h > 70 else ("okay" if h > 35 else "sad")]
	%ReadyBadge.visible = not state.word.is_done(WordTuning.today())


func _process(dt: float) -> void:
	_autosave_left -= dt
	if _autosave_left <= 0.0:
		_autosave_left = Tune.number("save/autosave_every", 10.0, {unit = "s", min = 1.0, desc = "How often the game autosaves."})
		save_game()
		show_state()  # also flips the PLAY badge back on after the 4 AM rollover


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
	Compliments.shared = Compliments.load_from(COMPLIMENTS_PATH, state)
	save_game()
	show_state()


func _reset_word() -> void:
	state.word.reset_today()
	save_game()
	show_state()
	%GamesBook.restart_word()


## Word done: save now, fly "+N" up to the coin counter, and queue Gilligin's reaction.
func _on_word_finished(r: Dictionary) -> void:
	save_game()
	_special = r.special and r.won
	_reaction = "spin" if _special else ("hop" if r.won else "sad")
	_fly_coins(int(r.coins))


func _on_book_closed() -> void:
	if _reaction != "":
		$Tank.fish.react(_reaction)
		if _special:
			%Confetti.burst()
	_reaction = ""
	_special = false


func _fly_coins(amount: int) -> void:
	var secs := Tune.whole("fx/coin_fly_ms", 700, {min = 0, max = 3000, unit = "ms", desc = "How long the +coins text takes to reach the counter."}) / 1000.0
	var fly := Label.new()
	fly.text = "+%d" % amount
	fly.theme_type_variation = &"CoinFly"
	fly.z_index = 10
	add_child(fly)
	fly.position = size * Vector2(0.45, 0.4)
	var target: Vector2 = %Coins.global_position - global_position
	var tw := create_tween()
	tw.tween_property(fly, "position", target, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		fly.queue_free()
		show_state()
		%Coins.pivot_offset = %Coins.size / 2.0
		var pop := %Coins.create_tween()
		pop.tween_property(%Coins, "scale", Vector2(1.4, 1.4), 0.08)
		pop.tween_property(%Coins, "scale", Vector2.ONE, 0.15))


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
