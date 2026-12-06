## Entry scene. The screen is laid out in main.tscn — move things in the editor.
## This script only loads/saves and fills in the labels and meters.
extends Control

var save_path := "user://save.json"  # snap runs swap in a throwaway save before _ready
const COMPLIMENTS_PATH := "res://design/compliments.json"

var state: GameState
var needs_cfg: NeedsConfig  # rebuilt when tiers or F3 economy numbers change
var care_data: Dictionary  # design/economy/care.json, same refresh
var idle_cfg: Dictionary  # Idle coin config (care.json + food/tank tier), same refresh
var gold_cfg: Dictionary  # GoldPoop config (care.json + food tier), same refresh
var junk_cfg: Dictionary  # Junk rules config (junk.json + care.json + tank tier), same refresh
var ball_cfg: Dictionary  # BallTips config (care.json + needs.json + tank tier), same refresh
var _drop_ball := false  # Small Bowl just bought: the ball drops in once the book closes
var _rng := RandomNumberGenerator.new()
var _word_lists: WordLists
var _autosave_left := 0.0
var _reaction := ""  # Gilligin's word-game reaction, played when the book closes
var _special := false


func _ready() -> void:
	state = GameState.from_dict(SaveStore.read(save_path))
	_rng.randomize()
	_word_lists = WordLists.load_from("res://design/words")
	_reload_economy()
	_come_back(int(Time.get_unix_time_from_system()) - state.last_seen_unix,
		Needs.catch_up(state, int(Time.get_unix_time_from_system()), needs_cfg))
	Tune.changed.connect(func(id: String) -> void:
		if id.begins_with(EconomyData.TUNE_PREFIX):
			_reload_economy())
	for b: Button in [%Photo, %Menu, %ReadyBadge, %Shop, %Play, %Coupons]:
		b.pressed.connect(_on_nav.bind(b.name))
	Compliments.shared = Compliments.load_from(COMPLIMENTS_PATH, state)
	show_state()
	%FoodBox.shaken.connect($Tank.drop_flakes)
	$Tank.ate.connect(_on_ate)
	$Tank.junk_tapped.connect(_on_junk_tapped)
	$Tank.bubble_popped.connect(_on_bubble_popped)
	$Tank.pile_tapped.connect(_on_pile_tapped)
	$Tank.rotted.connect(func(n: int) -> void:
		Needs.add_leftover_junk(state, n, _care("junk_per_leftover_flake", 0.25)))
	$Tank.fainted_fish_tapped.connect(func() -> void: %ReviveCard.open(Revive.cost(state, _revive_cfg())))
	%ReviveCard.revive_pressed.connect(_revive)
	$Tank.ball_bonked.connect(_on_ball_bonked)
	%GamesBook.setup(state, _word_lists)
	%GamesBook.coins_changed.connect(func() -> void:
		show_state()
		save_game())
	%GamesBook.word_finished.connect(_on_word_finished)
	%GamesBook.closed.connect(_on_book_closed)
	%GamesBook.purchased.connect(_on_purchased)
	%Shop.tooltip_text = "Shop (S)"
	%Coupons.tooltip_text = "Coupons (C)"
	%Play.tooltip_text = "Play (P)"
	Tune.command("Save/Save now", save_game, KEY_NONE, "Writes the save file immediately.")
	Tune.command("Save/Wipe save", _wipe, KEY_NONE, "Deletes the save and starts fresh (testing only).")
	Tune.command("Needs/Skip 1 hour", func() -> void: _skip(3600.0), KEY_F4, "Runs hunger + dirt forward one hour.")
	Tune.command("Needs/Feed + clean (all full)", _refill, KEY_NONE, "Fills hunger, cleans the tank, wakes him if fainted.")
	Tune.command("Needs/Hunger to 0", func() -> void: _set_needs(0.0, state.clean), KEY_NONE, "Empties hunger (starving clock starts).")
	Tune.command("Needs/Clean to 0", func() -> void: _set_needs(state.hunger, 0.0), KEY_NONE, "Makes the tank fully dirty.")
	Tune.command("Needs/Everything to 0 (sad)", func() -> void: _set_needs(0.0, 0.0), KEY_NONE, "Hunger and clean to 0, so happiness is 0.")
	Tune.command("Needs/Faint now", _faint_now, KEY_NONE, "Gilligin faints right away (to test revive).")
	Tune.command("Idle/Away 8 hours", func() -> void: _away(8.0 * 3600.0), KEY_NONE, "Pretends she was away 8 hours: meters fall and coin bubbles appear.")
	Tune.command("Idle/Coin pile now", _pile_now, KEY_NONE, "Drops a bonus coin pile on the sand.")
	Tune.command("Gold/Poop a full meal now", _gold_now, KEY_NONE, "Gilligin poops out a whole meal of gold right away.")
	Tune.command("Junk/Spawn 5 junk", func() -> void: _add_junk(5.0), KEY_NONE, "Drops 5 random junk into the tank.")
	Tune.command("Junk/Spawn a present", _spawn_present, KEY_NONE, "Puts a present in the tank (forgets the Christmas hat so it can be found again).")
	Tune.command("Junk/Clear all junk", func() -> void: state.junk.clear(), KEY_NONE, "Removes all junk without paying.")
	Tune.command("Shop/+1000 coins", func() -> void: _give(1000), KEY_NONE, "Adds 1000 coins (testing the shop).")
	Tune.command("Shop/Reset tiers + coupons", _reset_shop, KEY_NONE, "Food + tank back to tier 1 and forgets every coupon bought. Coins stay.")
	Tune.command("Ball/Unlock (small bowl)", _unlock_ball, KEY_NONE, "Moves the tank up to the Small Bowl if needed and drops the ball in.")
	Tune.command("Ball/Kick it", func() -> void: $Tank.ball.motion.kick(Vector2(randf_range(-500.0, 500.0), randf_range(-200.0, 600.0))), KEY_NONE, "Knocks the ball in a random direction.")
	Tune.command("Ball/Play to 0", func() -> void:
		state.play = 0.0
		show_state(), KEY_NONE, "Empties the Play meter (to test mood without ball play).")
	Tune.command("Ball/Reset today's tips", func() -> void: state.ball_tips_today = 0, KEY_NONE, "Ball bonks pay again today (cap starts over).")
	Tune.command("Debug/Reset today's Wordle", _reset_word, KEY_NONE, "Clears today's guesses so you can play it again. Coins stay.")


func show_state() -> void:
	%Coins.text = str(state.coins)
	%Hunger.value = state.hunger
	%Clean.value = state.clean
	%PlayMeter.value = state.play
	%PlayMeter.visible = $Tank.ball_on
	%PlayLabel.visible = $Tank.ball_on
	var h := Needs.happiness(state, needs_cfg) * 100.0
	%Mood.text = "%s · %s" % [state.fish_name, "fainted" if state.fainted else ("happy" if h > 70 else ("okay" if h > 35 else "sad"))]
	%ReadyBadge.visible = not state.word.is_done(WordTuning.today())


func _process(dt: float) -> void:
	var happy_secs := Needs.advance(state, dt, needs_cfg)
	if not state.fainted:
		var paid := Idle.bank_live(state, Idle.coins_from(happy_secs, idle_cfg))
		if paid > 0:
			_fly_coins(paid, $Tank.global_position + $Tank.fish.motion.pos - global_position)
	var nugget := GoldPoop.step(state, dt, gold_cfg)
	if nugget > 0:
		_poop_gold(nugget)
	if state.junk_due >= 1.0:
		Junk.spawn(state, _rng, junk_cfg)
	$Tank.junk = state.junk
	$Tank.coin_bubbles = state.coin_bubbles
	$Tank.coin_pile = state.coin_pile
	$Tank.coin_pile_x = state.coin_pile_x
	$Tank.hungry = not state.fainted and state.hunger < _care("full_at", 97.0)
	if $Tank.fainted != state.fainted:
		$Tank.fainted = state.fainted
	_autosave_left -= dt
	if _autosave_left <= 0.0:
		_autosave_left = Tune.number("save/autosave_every", 10.0, {unit = "s", min = 1.0, desc = "How often the game autosaves."})
		save_game()
		show_state()  # also flips the PLAY badge back on after the 4 AM rollover


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]:
		save_game()


func save_game() -> void:
	if state == null:
		return
	state.last_seen_unix = int(Time.get_unix_time_from_system())
	SaveStore.write(save_path, state.to_dict())


func _wipe() -> void:
	state = GameState.new()
	_reload_economy()
	%GamesBook.setup(state, _word_lists)  # the book must play into the new state, not the old one
	Compliments.shared = Compliments.load_from(COMPLIMENTS_PATH, state)
	save_game()
	show_state()


func _reload_economy() -> void:
	needs_cfg = EconomyData.needs_config(state)
	care_data = EconomyData.read("care.json")
	junk_cfg = EconomyData.junk_config(state)
	idle_cfg = EconomyData.idle_config(state)
	gold_cfg = EconomyData.gold_config(state)
	ball_cfg = EconomyData.ball_config(state)
	$Tank.ball_on = EconomyData.ball_unlocked(state)


func _care(key: String, fallback: float) -> float:
	return float(care_data.get(key, fallback))


## Gilligin ate flakes from the tank: fill him up (coins for feeding come with the care tips piece).
func _on_ate(flakes: int) -> void:
	GoldPoop.eat(state, Needs.feed(state, flakes * _care("food_per_flake", 4.0)), gold_cfg)
	show_state()


func _skip(secs: float) -> void:
	Needs.advance(state, secs, needs_cfg)
	show_state()


func _set_needs(hunger: float, clean: float) -> void:
	if clean < state.clean:  # dirtier: the junk that dirt would have made shows up too
		state.junk_due += (state.clean - clean) / 100.0 * needs_cfg.junk_per_dirt
	state.hunger = hunger
	state.clean = clean
	show_state()


func _faint_now() -> void:
	state.fainted = true
	_set_needs(0.0, state.clean)


func _revive_cfg() -> Dictionary:
	return {share = _care("revive_coin_share", 0.2), wake_hunger = _care("revive_wake_hunger", 25.0)}


## She paid to wake him: he rolls back over, hungry, so feeding is her next move.
func _revive() -> void:
	Revive.revive(state, _revive_cfg())
	$Tank.fainted = false
	show_state()
	save_game()


func _refill() -> void:
	Needs.feed(state, 100.0)
	state.clean = 100.0
	state.junk_due = 0.0
	state.junk.clear()
	state.starving_secs = 0.0
	state.fainted = false
	show_state()


## Back after [param away_secs]: the coins earned meanwhile wait in the tank as bubbles.
func _come_back(away_secs: float, happy_secs: float) -> void:
	if away_secs <= 0.0 or state.last_seen_unix <= 0:
		return
	var coins := floori(Idle.offline_coins(happy_secs, away_secs, idle_cfg))
	Idle.add_away(state, Idle.away_payout(coins, _rng, idle_cfg), _rng)


func _away(secs: float) -> void:
	var happy_secs := Needs.advance(state, secs, needs_cfg)
	var coins := floori(Idle.offline_coins(happy_secs, secs, idle_cfg))
	Idle.add_away(state, Idle.away_payout(coins, _rng, idle_cfg), _rng)
	show_state()


func _pile_now() -> void:
	Idle.add_away(state, {bubbles = [], pile = int(idle_cfg.pile_min)}, _rng)


func _on_bubble_popped(i: int) -> void:
	var from: Vector2 = $Tank.global_position + $Tank.bubble_pos(state.coin_bubbles[i]) - global_position
	_fly_coins(Idle.pop_bubble(state, i), from)
	save_game()


func _on_pile_tapped() -> void:
	var from: Vector2 = $Tank.global_position + $Tank.pile_pos() - global_position
	_fly_coins(Idle.collect_pile(state), from)
	save_game()


## A gold nugget comes out behind Gilligin and sinks.
func _poop_gold(value: int) -> void:
	var fish: Fish = $Tank.fish
	var spot: Vector2 = $Tank.junk_spot(fish.motion.pos)
	Junk.add_gold_poop(state, value, spot.x, spot.y)
	$Tank.pop_at(fish.motion.pos)


func _gold_now() -> void:
	GoldPoop.eat(state, 100.0, gold_cfg)
	state.digest_secs = float(gold_cfg.delay_secs)


func _add_junk(n: float) -> void:
	state.junk_due += n
	Junk.spawn(state, _rng, junk_cfg)


func _spawn_present() -> void:
	state.unlocks.erase("xmas_hat")
	state.junk.append({kind = "present", x = _rng.randf(), y = _rng.randf()})


## She tapped junk: clean it, coins fly up from where it was, and a present is a big moment.
func _on_junk_tapped(i: int) -> void:
	var from: Vector2 = $Tank.global_position + $Tank.junk_pos(state.junk[i]) - global_position
	var r := Junk.clean(state, i, junk_cfg)
	if r.coins > 0:
		_fly_coins(int(r.coins), from)
	if r.unlock != "":
		$Tank.fish.react("spin")
		%Confetti.burst()
	show_state()
	save_game()


func _reset_word() -> void:
	state.word.reset_today()
	save_game()
	show_state()
	%GamesBook.restart_word()


## Word done: save now, fly "+N" up to the coin counter, and queue Gilligin's reaction.
func _on_word_finished(r: Dictionary) -> void:
	save_game()
	_special = r.special and r.won
	_reaction = "spin" if _special else ("hop" if r.won else "sad")
	_fly_coins(int(r.coins))


func _on_book_closed() -> void:
	if _drop_ball:
		_drop_ball = false
		$Tank.drop_ball()
	if _reaction != "":
		$Tank.fish.react(_reaction)
		if _special:
			%Confetti.burst()
	_reaction = ""
	_special = false


func _fly_coins(amount: int, from := Vector2(-1, -1)) -> void:
	var secs := Tune.whole("fx/coin_fly_ms", 700, {min = 0, max = 3000, unit = "ms", desc = "How long the +coins text takes to reach the counter."}) / 1000.0
	var fly := Label.new()
	fly.text = "+%d" % amount
	fly.theme_type_variation = &"CoinFly"
	fly.z_index = 10
	add_child(fly)
	fly.position = from if from.x >= 0.0 else size * Vector2(0.45, 0.4)
	var target: Vector2 = %Coins.global_position - global_position
	var tw := create_tween()
	tw.tween_property(fly, "position", target, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		fly.queue_free()
		show_state()
		%Coins.pivot_offset = %Coins.size / 2.0
		var pop := %Coins.create_tween()
		pop.tween_property(%Coins, "scale", Vector2(1.4, 1.4), 0.08)
		pop.tween_property(%Coins, "scale", Vector2.ONE, 0.15))


func _on_nav(id: String) -> void:
	match id:
		"Play", "ReadyBadge":
			%GamesBook.open()
		"Shop":
			%GamesBook.open_to("shop")
		"Coupons":
			%GamesBook.open_to("coupons")
		_:
			print("nav: ", id)  # other screens come later


## Bought something in the book: coins fly out of the counter to the card, confetti; Gilligin spins when the book closes.
func _on_purchased(info: Dictionary) -> void:
	if info.has("track"):
		var had_ball: bool = $Tank.ball_on
		_reload_economy()  # new food/tank multipliers apply at once (tank art waits for M5)
		if $Tank.ball_on and not had_ball:
			$Tank.ball_on = false  # hidden until the book closes, then it drops in
			_drop_ball = true
	else:
		_coupon_bought(str(info.coupon), int(info.price))
	_fly_coins_out(int(info.price), info.from - global_position)
	%Confetti.burst()
	_reaction = "spin"  # Gilligin spins once the book closes (Dean 2026-12-06)
	save_game()
	show_state()
	%GamesBook.refresh_shop()


## M4 hook: the Discord ping for a coupon buy goes here (no network yet).
func _coupon_bought(coupon: String, price: int) -> void:
	print("coupon bought: %s for %d" % [coupon, price])


func _fly_coins_out(amount: int, to: Vector2) -> void:
	var secs := Tune.whole("fx/coin_fly_ms", 700, {min = 0, max = 3000, unit = "ms", desc = "How long the +coins text takes to reach the counter."}) / 1000.0
	var fly := Label.new()
	fly.text = "-%d" % amount
	fly.theme_type_variation = &"CoinFly"
	fly.z_index = 10
	add_child(fly)
	fly.position = %Coins.global_position - global_position
	var tw := create_tween()
	tw.tween_property(fly, "position", to - fly.get_combined_minimum_size() / 2.0, secs).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(fly, "modulate:a", 0.0, secs).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUART)
	tw.tween_callback(fly.queue_free)


## Gilligin bonked the ball: play goes up, a tiny tip until today's cap.
func _on_ball_bonked(pos: Vector2) -> void:
	var paid := BallTips.bonk(state, ball_cfg, WordTuning.today())
	if paid > 0:
		_fly_coins(paid, $Tank.global_position + pos - global_position)
	show_state()


func _unlock_ball() -> void:
	state.tank_tier = maxi(state.tank_tier, 1)
	_reload_economy()
	$Tank.drop_ball()
	save_game()
	show_state()


func _give(coins: int) -> void:
	Wallet.earn(state, coins)
	save_game()
	show_state()
	%GamesBook.refresh_shop()


func _reset_shop() -> void:
	state.food_tier = 0
	state.tank_tier = 0
	state.coupons_bought.clear()
	_reload_economy()
	save_game()
	show_state()
	%GamesBook.refresh_shop()


## P = PLAY, S = SHOP, C = COUPONS (not while typing a word).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not (k and k.pressed and not k.echo) or %GamesBook.typing():
		return
	match k.keycode:
		KEY_P:
			if %GamesBook.visible:
				return
			%GamesBook.open()
		KEY_S:
			%GamesBook.open_to("shop")
		KEY_C:
			%GamesBook.open_to("coupons")
		_:
			return
	get_viewport().set_input_as_handled()
