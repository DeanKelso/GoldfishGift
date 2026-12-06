## Full Wordle day: help card, hint ghost letters, solved page, book closing, Gilligin.
## Resets today's word first (like F3 > Debug) and gives 100 coins for the hint.
extends RefCounted


func run(s) -> void:
	s.main.state.word.reset_today()
	s.main.state.coins = 100
	var book: Node = s.node("%GamesBook")
	book.open()
	book._on_game_chosen("Wordle")
	await s.wait(1.2)
	var page: Node = book._word
	page.get_node("%HelpCard").show()
	await s.shot("help")
	page.get_node("%HelpCard").hide()
	page._buy_hint()
	await s.shot("hint")
	var answer: String = page.session.round.answer
	s.log("answer: " + answer)
	for ch in answer:
		page.press(ch)
	page.press("enter")
	await s.wait(1.6)
	await s.shot("solved")
	await s.wait(2.0)
	await s.shot("closed")
