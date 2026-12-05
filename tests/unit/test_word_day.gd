extends GutTest
## Day key with 4 AM rollover, scheduled words, deterministic random fallback, payouts.

# 2026-12-25 12:00:00 UTC
const NOON_XMAS := 1798200000


func _t(date: String, hh: int, mm: int = 0) -> int:
	return Time.get_unix_time_from_datetime_string("%sT%02d:%02d:00" % [date, hh, mm])


func test_before_rollover_counts_as_previous_day() -> void:
	assert_eq(WordDay.day_key(_t("2026-12-25", 3, 59), 0, 4), "2026-12-24")


func test_at_rollover_is_new_day() -> void:
	assert_eq(WordDay.day_key(_t("2026-12-25", 4, 0), 0, 4), "2026-12-25")


func test_utc_offset_applied() -> void:
	# 10:00 UTC with -8h offset = 02:00 local -> still previous day
	assert_eq(WordDay.day_key(_t("2026-12-25", 10, 0), -480, 4), "2026-12-24")
	assert_eq(WordDay.day_key(_t("2026-12-25", 13, 0), -480, 4), "2026-12-25")


func test_scheduled_word_wins() -> void:
	var sched := {"2026-12-26": "Drugas"}
	assert_eq(WordDay.answer_for("2026-12-26", sched, ["fishy", "otter"]), "drugas")


func test_fallback_is_deterministic_and_from_list() -> void:
	var list := ["fishy", "otter", "scale", "books"]
	var a := WordDay.answer_for("2026-12-27", {}, list)
	assert_has(list, a)
	assert_eq(WordDay.answer_for("2026-12-27", {}, list), a)


func test_fallback_varies_across_days() -> void:
	var list := ["fishy", "otter", "scale", "books", "puppy", "flame", "night"]
	var seen := {}
	for d in range(1, 15):
		seen[WordDay.answer_for("2027-01-%02d" % d, {}, list)] = true
	assert_gt(seen.size(), 3)


func test_payout_more_for_fewer_guesses() -> void:
	var one := WordDay.payout(true, 1, 6, 100, 40, 5)
	var six := WordDay.payout(true, 6, 6, 100, 40, 5)
	assert_gt(one, six)
	assert_eq(six, 100)
	assert_eq(one, 100 + 5 * 40)


func test_fail_payout_is_small() -> void:
	assert_eq(WordDay.payout(false, 6, 6, 100, 40, 5), 5)


func test_special_word_multiplies_payout() -> void:
	assert_eq(WordDay.with_special(320, true, 2.0), 640)
	assert_eq(WordDay.with_special(320, false, 2.0), 320)


func test_special_multiplier_rounds_to_whole_coins() -> void:
	assert_eq(WordDay.with_special(25, true, 1.5), 38)


func test_seconds_until_next_word_counts_to_rollover() -> void:
	# 2026-12-25 22:00 UTC, offset 0, rollover 4 -> 6 h to go
	var t := 1798236000  # 2026-12-25 22:00:00 UTC
	assert_eq(WordDay.seconds_until_next(t, 0, 4), 6 * 3600)


func test_seconds_until_next_word_just_after_rollover_is_a_full_day() -> void:
	var t := 1798257600  # 2026-12-26 04:00:00 UTC
	assert_eq(WordDay.seconds_until_next(t, 0, 4), 24 * 3600)


func test_seconds_until_next_word_uses_local_offset() -> void:
	var t := 1798236000  # 22:00 UTC = 14:00 at -480 min
	assert_eq(WordDay.seconds_until_next(t, -480, 4), 14 * 3600)


func test_countdown_text_shapes() -> void:
	assert_eq(WordDay.countdown_text(6 * 3600 + 12 * 60 + 30), "6h 12m")
	assert_eq(WordDay.countdown_text(12 * 60 + 5), "12m")
	assert_eq(WordDay.countdown_text(30), "less than a minute")
