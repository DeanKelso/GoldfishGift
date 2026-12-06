## Idle coins (rules only). Happiness over time pays a trickle; time away is capped and
## waits in the tank as coin bubbles to pop, sometimes with a bonus pile. cfg = {idle_per_hour,
## food_mult, tank_mult, offline_cap_secs, bubble_value, max_bubbles, pile_chance, pile_bonus, pile_min}.
class_name Idle
extends RefCounted


## Coins earned from happiness-seconds (happiness 0..1 × seconds, from Needs.advance).
static func coins_from(happy_secs: float, cfg: Dictionary) -> float:
	return maxf(0.0, happy_secs) / 3600.0 * float(cfg.idle_per_hour) \
			* float(cfg.food_mult) * float(cfg.tank_mult)


## Coins for time away: only the first offline_cap_secs count (scaled down evenly).
static func offline_coins(happy_secs: float, away_secs: float, cfg: Dictionary) -> float:
	if away_secs <= 0.0:
		return 0.0
	var share := minf(1.0, float(cfg.offline_cap_secs) / away_secs)
	return coins_from(happy_secs * share, cfg)


## Splits away coins into bubbles of about bubble_value (at most max_bubbles, every coin
## kept), and rolls for the rare pile bonus.
static func away_payout(coins: int, rng: RandomNumberGenerator, cfg: Dictionary) -> Dictionary:
	if coins <= 0:
		return {bubbles = [], pile = 0}
	var n := clampi(ceili(float(coins) / maxf(1.0, float(cfg.bubble_value))), 1, maxi(1, int(cfg.max_bubbles)))
	var bubbles: Array = []
	for i in n:
		bubbles.append(coins / n + (1 if i < coins % n else 0))
	var pile := 0
	if rng.randf() < float(cfg.pile_chance):
		pile = maxi(int(cfg.pile_min), roundi(coins * float(cfg.pile_bonus)))
	return {bubbles = bubbles, pile = pile}


## Puts a payout into the tank (spots picked at random). Not paid until popped.
static func add_away(g: GameState, payout: Dictionary, rng: RandomNumberGenerator) -> void:
	for v: int in payout.bubbles:
		g.coin_bubbles.append({value = v, x = rng.randf(), y = rng.randf()})
	if int(payout.pile) > 0:
		if g.coin_pile == 0:
			g.coin_pile_x = rng.randf()
		g.coin_pile += int(payout.pile)


static func pop_bubble(g: GameState, index: int) -> int:
	if index < 0 or index >= g.coin_bubbles.size():
		return 0
	var v := int(g.coin_bubbles[index].value)
	g.coin_bubbles.remove_at(index)
	g.coins += v
	return v


static func collect_pile(g: GameState) -> int:
	var v := g.coin_pile
	g.coin_pile = 0
	g.coins += v
	return v


## Live idle: adds to the bank and pays out whole coins. Returns coins paid now.
static func bank_live(g: GameState, coins: float) -> int:
	g.idle_bank += maxf(0.0, coins)
	var whole := floori(g.idle_bank)
	g.idle_bank -= whole
	g.coins += whole
	return whole
