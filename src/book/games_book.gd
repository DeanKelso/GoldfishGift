## The games book that PLAY opens. Layout lives in games_book.tscn (drag things in the editor);
## the pages are their own scenes. This script only opens/closes and turns pages.
## Keys: Esc = back to the games list, or close the book from there.
class_name GamesBook
extends Control

signal closed

@export var contents_scene: PackedScene = preload("res://src/book/contents_page.tscn")
@export var word_scene: PackedScene = preload("res://src/word/ui/word_page.tscn")

var _contents: Control
var _word: Control
var _rest_top := 0.0     # where you placed the Book in the editor
var _rest_bottom := 0.0
var _raise: Tween


func _ready() -> void:
	hide()
	_contents = contents_scene.instantiate()
	_word = word_scene.instantiate()
	_contents.game_chosen.connect(_on_game_chosen)
	%Back.pressed.connect(back)
	%Close.pressed.connect(close)
	%PageTurner.show_page(_contents)
	_rest_top = $Book.offset_top
	_rest_bottom = $Book.offset_bottom


func open() -> void:
	%PageTurner.show_page(_contents)
	_move_book(0.0, false)
	show()


func close() -> void:
	hide()
	closed.emit()


func back() -> void:
	_move_book(0.0)
	%PageTurner.turn_to(_contents, true)


func on_contents() -> bool:
	return %PageTurner.current_page() == _contents


func _on_game_chosen(id: String) -> void:
	if id == "Wordle":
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


func _unhandled_input(event: InputEvent) -> void:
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
