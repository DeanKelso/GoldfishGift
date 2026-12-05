extends GutTest
## Parsing the word files and asking "is this a real word / a special word?".

func _lists() -> WordLists:
	var l := WordLists.new()
	l.set_valid(WordLists.parse_lines("fishy\nshift\n\notter\n"))
	l.set_special(WordLists.parse_special('{"words":[{"word":"Drugas","theme":"joke"}]}'))
	return l


func test_parse_lines_skips_blanks_and_comments() -> void:
	assert_eq(WordLists.parse_lines("# note\napple\n\n  Berry \n"), ["apple", "berry"])


func test_valid_word() -> void:
	assert_true(_lists().is_valid("shift"))
	assert_true(_lists().is_valid("SHIFT"))
	assert_false(_lists().is_valid("qzxvb"))


func test_special_words_always_valid() -> void:
	assert_true(_lists().is_valid("drugas"))
	assert_true(_lists().is_special("drugas"))
	assert_false(_lists().is_special("fishy"))


func test_parse_schedule_lowercases_and_ignores_bad_entries() -> void:
	var s := WordLists.parse_schedule('{"days":{"2026-12-25":"GoldFish","bad":"x","2026-12-26":5}}')
	assert_eq(s, {"2026-12-25": "goldfish"})


func test_bad_json_gives_empty_not_crash() -> void:
	assert_eq(WordLists.parse_schedule("{oops"), {})
	assert_eq(WordLists.parse_special("nope"), {})


func test_real_files_load() -> void:
	var l := WordLists.load_from("res://design/words")
	assert_gt(l.answers.size(), 100)
	assert_true(l.is_valid("crane"))
	assert_true(l.is_special("drugas"))
	for a in l.answers:
		assert_eq(a.length(), 5, "answer %s is 5 letters" % a)


func test_special_word_message_or_default() -> void:
	var l := WordLists.new()
	l.set_special_messages(WordLists.parse_special_messages(
		'{"words": [{"word": "Drugas", "message": "DRUGAS!!"}, {"word": "fury"}]}'))
	assert_eq(l.special_message("drugas"), "DRUGAS!!")
	assert_eq(l.special_message("fury"), WordLists.DEFAULT_SPECIAL_MESSAGE)
