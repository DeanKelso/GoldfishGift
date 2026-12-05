extends GutTest
## Rotating compliments: random, no repeats until every line has been shown, seen list saved.

const LINES := ["a", "b", "c"]


func test_shows_every_line_before_any_repeat() -> void:
	var c := Compliments.new(LINES, [], 7)
	var got := {}
	for i in 3:
		got[c.next()] = true
	assert_eq(got.size(), 3)


func test_starts_over_after_all_shown() -> void:
	var c := Compliments.new(LINES, [], 7)
	for i in 3:
		c.next()
	assert_true(LINES.has(c.next()))
	assert_eq(c.seen.size(), 1, "new round of the list")


func test_skips_lines_already_seen_in_save() -> void:
	var c := Compliments.new(LINES, ["a", "b"], 7)
	assert_eq(c.next(), "c")


func test_forgets_seen_lines_dean_deleted() -> void:
	var c := Compliments.new(LINES, ["a", "gone"], 7)
	assert_eq(c.seen, ["a"])


func test_empty_list_gives_empty_text() -> void:
	assert_eq(Compliments.new([], [], 7).next(), "")


func test_parse_reads_lines_and_ignores_bad_json() -> void:
	assert_eq(Compliments.parse('{"lines": ["hi", "", " you "]}'), ["hi", "you"])
	assert_eq(Compliments.parse("nope"), [])


func test_seen_list_saved_with_the_game() -> void:
	var g := GameState.new()
	g.compliments_seen = ["a"]
	assert_eq(GameState.from_dict(g.to_dict()).compliments_seen, ["a"])
