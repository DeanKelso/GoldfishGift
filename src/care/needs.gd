## Hunger + dirt (+ play once the ball is unlocked) running down over real time, happiness from them, fainting and junk.
## Meters fall in straight lines, so any time jump (a frame or a night offline) is worked
## out exactly in one go.
class_name Needs
extends RefCounted


## Moves the meters forward by [param seconds]. Returns happiness-seconds over that time
## (happiness 0..1 times seconds), which idle coins are paid from.
static func advance(g: GameState, seconds: float, cfg: NeedsConfig) -> float:
	if seconds <= 0.0:
		return 0.0
	var h := _run_down(g.hunger, 100.0 / cfg.hunger_secs, seconds)
	var c := _run_down(g.clean, 100.0 / cfg.dirt_secs, seconds)
	g.starving_secs += h.empty_secs
	if g.starving_secs >= cfg.faint_secs:
		g.fainted = true
	g.junk_due += (g.clean - c.value) / 100.0 * cfg.junk_per_dirt
	g.hunger = h.value
	g.clean = c.value
	var area: float = cfg.weight_hunger * h.area + cfg.weight_clean * c.area
	if cfg.play_on:
		var p := _run_down(g.play, 100.0 / cfg.play_fade_secs, seconds)
		g.play = p.value
		area += cfg.weight_play * p.area
	return area / _weights(cfg) / 100.0


## 0..1 from how full and how clean he is (and how played-with, once the ball is unlocked).
static func happiness(g: GameState, cfg: NeedsConfig) -> float:
	var sum := cfg.weight_hunger * g.hunger + cfg.weight_clean * g.clean
	if cfg.play_on:
		sum += cfg.weight_play * g.play
	return sum / _weights(cfg) / 100.0


## A ball bonk: adds play (stops at full).
static func play(g: GameState, amount: float) -> void:
	g.play = clampf(g.play + maxf(0.0, amount), 0.0, 100.0)


## Adds food (meter points). Returns how much he actually ate (stops at full).
static func feed(g: GameState, amount: float) -> float:
	var eaten := clampf(amount, 0.0, 100.0 - g.hunger)
	g.hunger += eaten
	if eaten > 0.0:
		g.starving_secs = 0.0
	return eaten


## Catches up the time since the last save. Returns happiness-seconds like advance().
## First run (never saved) and a clock that went backwards change nothing.
static func catch_up(g: GameState, now_unix: int, cfg: NeedsConfig) -> float:
	if g.last_seen_unix <= 0 or now_unix <= g.last_seen_unix:
		return 0.0
	return advance(g, float(now_unix - g.last_seen_unix), cfg)


# A meter falling at [param rate] per second from [param start] for [param secs], stopping at 0:
# where it ends, the area under it (meter-seconds) and how long it sat at zero.
static func _run_down(start: float, rate: float, secs: float) -> Dictionary:
	var to_zero := start / rate
	if secs <= to_zero:
		var end := start - rate * secs
		return {value = end, area = secs * (start + end) / 2.0, empty_secs = 0.0}
	return {value = 0.0, area = to_zero * start / 2.0, empty_secs = secs - to_zero}


static func _weights(cfg: NeedsConfig) -> float:
	return maxf(0.0001, cfg.weight_hunger + cfg.weight_clean + (cfg.weight_play if cfg.play_on else 0.0))


## Uneaten flakes that rotted on the sand become junk to clean.
static func add_leftover_junk(g: GameState, flakes: int, junk_per_flake: float) -> void:
	g.junk_due += maxf(0.0, flakes * junk_per_flake)
