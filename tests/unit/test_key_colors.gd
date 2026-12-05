extends GutTest
## Keyboard colours: each letter shows its best result so far (green > yellow > gray).

func test_letters_get_their_result() -> void:
	var k := KeyColors.merge({}, "crane", [2, 1, 0, 0, 0])
	assert_eq(k["c"], WordScorer.GREEN)
	assert_eq(k["r"], WordScorer.YELLOW)
	assert_eq(k["a"], WordScorer.GRAY)


func test_green_is_never_downgraded() -> void:
	var k := KeyColors.merge({"c": WordScorer.GREEN}, "occur", [0, 1, 0, 0, 0])
	assert_eq(k["c"], WordScorer.GREEN)


func test_yellow_upgrades_to_green_not_down_to_gray() -> void:
	var k := KeyColors.merge({"r": WordScorer.YELLOW}, "rrrrr", [0, 2, 0, 0, 0])
	assert_eq(k["r"], WordScorer.GREEN)
	k = KeyColors.merge({"r": WordScorer.YELLOW}, "abcdr", [0, 0, 0, 0, 0])
	assert_eq(k["r"], WordScorer.YELLOW)


func test_repeated_letter_in_one_guess_keeps_best() -> void:
	var k := KeyColors.merge({}, "eerie", [0, 2, 0, 0, 0])
	assert_eq(k["e"], WordScorer.GREEN)


func test_from_round_rebuilds_all_guesses() -> void:
	var r := WordRound.new("drake")
	var ok := func(_w: String) -> bool: return true
	r.submit("bread", ok)
	r.submit("trace", ok)
	var k := KeyColors.from_round(r)
	assert_eq(k["r"], WordScorer.GREEN)
	assert_eq(k["b"], WordScorer.GRAY)
