extends GutTest
## One puzzle per day; the day's round persists; a new day gives a fresh round.

func _sched() -> Dictionary:
	return {"2026-12-25": "fishy", "2026-12-26": "drugas"}


func test_first_open_creates_todays_round() -> void:
	var d := WordDaily.new()
	var r := d.round_for("2026-12-25", _sched(), [], 1)
	assert_eq(r.answer, "fishy")


func test_same_day_returns_same_round_with_progress() -> void:
	var d := WordDaily.new()
	d.round_for("2026-12-25", _sched(), [], 1).submit("shift", func(_w: String) -> bool: return true)
	assert_eq(d.round_for("2026-12-25", _sched(), [], 1).guesses, ["shift"])


func test_new_day_new_round() -> void:
	var d := WordDaily.new()
	d.round_for("2026-12-25", _sched(), [], 1).submit("fishy", func(_w: String) -> bool: return true)
	var r := d.round_for("2026-12-26", _sched(), [], 1)
	assert_eq(r.answer, "drugas")
	assert_eq(r.guesses.size(), 0)


func test_finished_today_reports_done() -> void:
	var d := WordDaily.new()
	assert_false(d.is_done("2026-12-25"))
	d.round_for("2026-12-25", _sched(), [], 1).submit("fishy", func(_w: String) -> bool: return true)
	assert_true(d.is_done("2026-12-25"))


func test_payout_claimed_once() -> void:
	var d := WordDaily.new()
	d.round_for("2026-12-25", _sched(), [], 1).submit("fishy", func(_w: String) -> bool: return true)
	assert_true(d.claim("2026-12-25"))
	assert_false(d.claim("2026-12-25"))


func test_save_round_trip() -> void:
	var d := WordDaily.new()
	d.round_for("2026-12-25", _sched(), [], 1).submit("shift", func(_w: String) -> bool: return true)
	var d2 := WordDaily.from_dict(d.to_dict())
	assert_eq(d2.round_for("2026-12-25", _sched(), [], 1).guesses, ["shift"])


func test_reset_today_gives_fresh_round_and_unclaims() -> void:
	var d := WordDaily.new()
	var ok := func(_w: String) -> bool: return true
	d.round_for("2026-12-25", _sched(), [], 1).submit("fishy", ok)
	d.claim("2026-12-25")
	d.reset_today()
	var r := d.round_for("2026-12-25", _sched(), [], 1)
	assert_eq(r.guesses, [])
	assert_false(d.claimed)
	assert_false(d.is_done("2026-12-25"))
