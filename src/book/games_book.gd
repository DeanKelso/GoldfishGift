## The games book that PLAY opens. Layout lives in games_book.tscn (drag things in the editor);
## the pages are their own scenes. This script only opens/closes and turns pages.
## Keys: Esc = back to the games list, or close the book from there.
class_name GamesBook
extends Control

signal closed
signal coins_changed

@export var contents_scene: PackedScene = preload("res://src/book/contents_page.tscn")
@export var word_scene: PackedScene = preload("res://src/word/ui/word_page.tscn")

var _contents: Control
var _word: Control
var _rest_top := 0.0     # where you placed the Book in the editor
var _rest_bottom := 0.0
var _raise: Tween
var _state: GameState
var _lists: WordLists


func _ready() -> void:
	hide()
	_contents = contents_scene.instantiate()
	_word = word_scene.instantiate()
	_contents.game_chosen.connect(_on_game_chosen)
	_word.round_finished.connect(func(_r: Dictionary) -> void: coins_changed.emit())
	_word.keys_changed.connect(%KeyboardTray.show_colors)
	%KeyboardTray.key_pressed.connect(_word.press)
	%PageTurner.turned.connect(_update_tray)
	%Back.pressed.connect(back)
	%Close.pressed.connect(close)
	%PageTurner.show_page(_contents)
	_rest_top = $Book.offset_top
	_rest_bottom = $Book.offset_bottom


## Called once by main with the saved game and the word files.
func setup(state: GameState, lists: WordLists) -> void:
	_state = state
	_lists = lists


func open() -> void:
	%PageTurner.show_page(_contents)
	_move_book(0.0, false)
	%KeyboardTray.hide()
	show()


func close() -> void:
	hide()
	closed.emit()


func back() -> void:
	%KeyboardTray.hide()
	_move_book(0.0)
	%PageTurner.turn_to(_contents, true)


func on_contents() -> bool:
	return %PageTurner.current_page() == _contents


func _on_game_chosen(id: String) -> void:
	if id == "Wordle":
		if _state and _lists:
			_word.setup(WordSession.new(_state, _lists, today(), Tune.whole("word/extra_guesses", 1,
				{min = 0, max = 5, desc = "Guesses = word length + this."})))
		_move_book(Tune.number("book/raise_px", 70.0, {min = 0.0, max = 400.0, unit = "px",
			desc = "How far the book slides up to make room for the keyboard."}))
		%PageTurner.turn_to(_word)


## Slides the book up by `up` px from where it sits in the editor (0 = resting spot).
func _move_book(up: float, animate := true) -> void:
	if _raise:
		_raise.kill()
	var top := _rest_top - up
	var bottom := _rest_bottom - up
	if not animate:
		$Book.offset_top = top
		$Book.offset_bottom = bottom
		return
	var secs := Tune.whole("book/raise_ms", 250, {min = 0, max = 2000, unit = "ms", desc = "How long the book takes to slide up/down."}) / 1000.0
	_raise = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_raise.tween_property($Book, "offset_top", top, secs)
	_raise.tween_property($Book, "offset_bottom", bottom, secs)


## Today's puzzle day ("YYYY-MM-DD"); a new day starts at word/rollover_hour local time.
func today() -> String:
	var bias: int = Time.get_time_zone_from_system().get("bias", 0)
	return WordDay.day_key(int(Time.get_unix_time_from_system()), bias,
		Tune.whole("word/rollover_hour", 4, {min = 0, max = 23, unit = "h", desc = "Local hour when the next daily word unlocks."}))


func _update_tray() -> void:
	%KeyboardTray.visible = %PageTurner.current_page() == _word


func _unhandled_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if visible and k and k.pressed and not k.echo and %KeyboardTray.visible:
		if k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER:
			_word.press("enter")
		elif k.keycode == KEY_BACKSPACE:
			_word.press("backspace")
		elif k.unicode >= 97 and k.unicode <= 122 or k.unicode >= 65 and k.unicode <= 90:
			_word.press(char(k.unicode).to_lower())
		else:
			k = null
		if k:
			get_viewport().set_input_as_handled()
			return
	if visible and event.is_action_pressed("ui_cancel"):
		if on_contents():
			close()
		else:
			back()
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	for page in [_contents, _word]:
		if is_instance_valid(page) and not page.is_inside_tree():
			page.free()
