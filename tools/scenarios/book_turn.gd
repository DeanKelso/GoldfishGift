## Games book: contents, mid page-turn, Wordle page with the keyboard.
extends RefCounted


func run(s) -> void:
	var book: Node = s.node("%GamesBook")
	book.open()
	await s.wait(0.3)
	await s.shot("contents")
	book._on_game_chosen("Wordle")
	await s.wait(0.19)
	await s.shot("mid_turn")
	await s.wait(0.8)
	await s.shot("word_page")
