## Debug: does the "Daily word ready" badge hide after today's word is solved?
extends RefCounted


func run(s) -> void:
	s.main._wipe()  # the bug: after a wipe the book kept playing into the old state
	var book: Node = s.node("%GamesBook")
	book.open()
	book._on_game_chosen("Wordle")
	await s.wait(1.2)
	var page: Node = book._word
	for ch in page.session.round.answer:
		page.press(ch)
	page.press("enter")
	await s.wait(3.0)
	s.log("done=%s badge=%s day=%s today=%s same_state=%s" % [s.main.state.word.is_done(WordTuning.today()),
		s.node("%ReadyBadge").visible, s.main.state.word.day, WordTuning.today(), book._state == s.main.state])
	book.close() if book.has_method("close") else null
	await s.wait(1.5)
	s.log("after close badge=%s" % s.node("%ReadyBadge").visible)
	await s.shot("after")
