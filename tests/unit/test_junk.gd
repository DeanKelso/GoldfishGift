extends GutTest
## Junk in the tank: dirt (junk_due) turns into items on the sand; tapping one cleans it,
## pays once, tops up the clean meter, and rare ones can hold an unlock.

func _cfg(kinds := {}) -> Dictionary:
	if kinds.is_empty():
		kinds = {poop = {weight = 1.0, pay_mult = 1.0, unlock = ""}}
	return {kinds = kinds, max_in_tank = 5, junk_pay = 5, clean_per_junk = 12.5}


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r


func test_whole_junk_due_spawns_items() -> void:
	var g := GameState.new()
	g.junk_due = 2.6
	assert_eq(Junk.spawn(g, _rng(), _cfg()), 2)
	assert_eq(g.junk.size(), 2)
	assert_almost_eq(g.junk_due, 0.6, 0.001, "the fraction waits for next time")


func test_spawned_items_land_somewhere_on_the_sand() -> void:
	var g := GameState.new()
	g.junk_due = 5.0
	Junk.spawn(g, _rng(), _cfg())
	for j: Dictionary in g.junk:
		assert_between(float(j.x), 0.0, 1.0)
		assert_between(float(j.y), 0.0, 1.0)
		assert_eq(j.kind, "poop")


func test_tank_holds_at_most_max_and_the_rest_waits() -> void:
	var g := GameState.new()
	g.junk_due = 9.0
	Junk.spawn(g, _rng(), _cfg())
	assert_eq(g.junk.size(), 5)
	assert_almost_eq(g.junk_due, 4.0, 0.001)


func test_cleaning_pays_once_and_tops_up_clean() -> void:
	var g := GameState.new()
	g.clean = 50.0
	g.junk = [{kind = "poop", x = 0.5, y = 0.5}]
	var r := Junk.clean(g, 0, _cfg())
	assert_eq(r.coins, 5)
	assert_eq(g.coins, 5)
	assert_almost_eq(g.clean, 62.5, 0.001)
	assert_eq(g.junk.size(), 0, "gone, so it can't pay twice")


func test_clean_never_goes_over_full() -> void:
	var g := GameState.new()
	g.clean = 95.0
	g.junk = [{kind = "poop", x = 0.5, y = 0.5}]
	Junk.clean(g, 0, _cfg())
	assert_eq(g.clean, 100.0)


func test_cleaning_a_missing_item_does_nothing() -> void:
	var g := GameState.new()
	var r := Junk.clean(g, 3, _cfg())
	assert_eq(r.coins, 0)
	assert_eq(g.coins, 0)


func test_rare_items_pay_more() -> void:
	var g := GameState.new()
	g.junk = [{kind = "boot", x = 0.1, y = 0.1}]
	var r := Junk.clean(g, 0, _cfg({boot = {weight = 1.0, pay_mult = 4.0, unlock = ""}}))
	assert_eq(r.coins, 20)


func test_present_gives_its_unlock() -> void:
	var g := GameState.new()
	g.junk = [{kind = "present", x = 0.1, y = 0.1}]
	var r := Junk.clean(g, 0, _cfg({present = {weight = 1.0, pay_mult = 1.0, unlock = "xmas_hat"}}))
	assert_eq(r.unlock, "xmas_hat")
	assert_true(g.unlocks.has("xmas_hat"))


func test_unlock_junk_stops_spawning_once_owned() -> void:
	var kinds := {poop = {weight = 1.0, pay_mult = 1.0, unlock = ""},
		present = {weight = 1000.0, pay_mult = 1.0, unlock = "xmas_hat"}}
	var g := GameState.new()
	g.unlocks = ["xmas_hat"]
	g.junk_due = 5.0
	Junk.spawn(g, _rng(), _cfg(kinds))
	for j: Dictionary in g.junk:
		assert_eq(j.kind, "poop")


func test_only_one_unlock_present_in_the_tank_at_a_time() -> void:
	var kinds := {poop = {weight = 1.0, pay_mult = 1.0, unlock = ""},
		present = {weight = 1000.0, pay_mult = 1.0, unlock = "xmas_hat"}}
	var g := GameState.new()
	g.junk_due = 5.0
	Junk.spawn(g, _rng(), _cfg(kinds))
	var presents := g.junk.filter(func(j: Dictionary) -> bool: return j.kind == "present")
	assert_eq(presents.size(), 1)


func test_weights_pick_kinds_roughly_in_proportion() -> void:
	var kinds := {poop = {weight = 9.0, pay_mult = 1.0, unlock = ""},
		sock = {weight = 1.0, pay_mult = 3.0, unlock = ""}}
	var rng := _rng()
	var socks := 0
	for i in 1000:
		if Junk.pick_kind(GameState.new(), rng, kinds) == "sock":
			socks += 1
	assert_between(socks, 60, 140, "about 1 in 10")


func test_junk_and_unlocks_survive_a_save() -> void:
	var g := GameState.new()
	g.junk = [{kind = "sock", x = 0.25, y = 0.75}]
	g.unlocks = ["xmas_hat"]
	var back := GameState.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	assert_eq(back.junk.size(), 1)
	assert_eq(back.junk[0].kind, "sock")
	assert_almost_eq(float(back.junk[0].x), 0.25, 0.001)
	assert_eq(back.unlocks, ["xmas_hat"])


func test_gold_poop_pays_its_value_and_does_not_count_as_dirt() -> void:
	var g := GameState.new()
	g.clean = 50.0
	Junk.add_gold_poop(g, 7, 0.4, 0.3)
	assert_eq(g.junk[0].kind, "gold_poop")
	var r := Junk.clean(g, 0, _cfg({gold_poop = {weight = 0.0, pay_mult = 0.0, unlock = "", clean_mult = 0.0}}))
	assert_eq(r.coins, 7)
	assert_eq(g.clean, 50.0, "gold poop isn't dirt")


func test_gold_poop_ignores_the_tank_limit() -> void:
	var g := GameState.new()
	for i in 5:
		g.junk.append({kind = "poop", x = 0.5, y = 0.5})
	Junk.add_gold_poop(g, 5, 0.5, 0.5)
	assert_eq(g.junk.size(), 6, "gold is never lost to a full tank")


func test_zero_weight_kinds_never_spawn() -> void:
	var kinds := {poop = {weight = 1.0, pay_mult = 0.0, unlock = ""},
		gold_poop = {weight = 0.0, pay_mult = 0.0, unlock = ""}}
	var rng := _rng()
	for i in 200:
		assert_ne(Junk.pick_kind(GameState.new(), rng, kinds), "gold_poop")


func test_rare_finds_are_counted_for_the_collection() -> void:
	var g := GameState.new()
	var kinds := {poop = {weight = 1.0, pay_mult = 0.0, unlock = ""},
		dragon_toy = {weight = 1.0, pay_mult = 5.0, unlock = "", collect = true}}
	g.junk = [{kind = "dragon_toy", x = 0.1, y = 0.1}, {kind = "poop", x = 0.1, y = 0.1}, {kind = "dragon_toy", x = 0.2, y = 0.1}]
	Junk.clean(g, 0, _cfg(kinds))
	Junk.clean(g, 0, _cfg(kinds))
	Junk.clean(g, 0, _cfg(kinds))
	assert_eq(int(g.found.get("dragon_toy", 0)), 2)
	assert_false(g.found.has("poop"), "grime isn't collected")
	var back := GameState.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	assert_eq(int(back.found.get("dragon_toy", 0)), 2)
