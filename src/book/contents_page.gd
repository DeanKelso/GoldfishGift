## Games list page. Rows are buttons in contents_page.tscn: rename/move them in the editor.
## A row's node name is the game id it opens (e.g. "Wordle").
extends PanelContainer

signal game_chosen(id: String)


func _ready() -> void:
	for row: Button in %Rows.get_children():
		row.pressed.connect(func() -> void: game_chosen.emit(row.name))
