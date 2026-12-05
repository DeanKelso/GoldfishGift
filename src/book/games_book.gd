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


func _ready() -> void:
	hide()
	_contents = contents_scene.instantiate()
	_word = word_scene.instantiate()
	_contents.game_chosen.connect(_on_game_chosen)
	%Back.pressed.connect(back)
	%Close.pressed.connect(close)
	%PageTurner.show_page(_contents)


func open() -> void:
	%PageTurner.show_page(_contents)
	show()


func close() -> void:
	hide()
	closed.emit()


func back() -> void:
	%PageTurner.turn_to(_contents, true)


func on_contents() -> bool:
	return %PageTurner.current_page() == _contents


func _on_game_chosen(id: String) -> void:
	if id == "Wordle":
		%PageTurner.turn_to(_word)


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
