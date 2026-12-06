## Debug: logs what takes vertical room on the Wordle page (header, message, kept room, tiles).
extends RefCounted


func run(s) -> void:
	s.main.state.word.reset_today()
	var book: Node = s.node("%GamesBook")
	book.open()
	book._on_game_chosen("Wordle")
	await s.wait(1.5)
	var page: Control = book._word
	s.log("screen %s  rig %s  page %s" % [s.main.size, book.get_node("BookRig").get_global_rect(), page.size])
	for c: Control in page.get_node("%VBox").get_children():
		s.log("  %s visible=%s min_h=%.0f h=%.0f" % [c.name, c.visible, c.get_combined_minimum_size().y, c.size.y])
	s.log("  after_room=%.0f  tile=%s  tray=%s" % [page._after_room(), page._tiles[0][0].custom_minimum_size, book.get_node("%KeyboardTray").get_global_rect()])
	await s.shot("layout")
	for ch in page.session.round.answer:
		page.press(ch)
	page.press("enter")
	await s.wait(1.4)
	s.log("  won: tile=%s" % page._tiles[0][0].custom_minimum_size)
	await s.shot("won")
