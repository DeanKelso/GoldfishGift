## Reviving Gilligin after he fainted: costs a share of her coins (free with none), wakes him
## hungry so her first move is feeding him. Tiers, coupons and unlocks are never touched.
## cfg = {share, wake_hunger} (care.json revive_coin_share / revive_wake_hunger).
class_name Revive
extends RefCounted


static func cost(g: GameState, cfg: Dictionary) -> int:
	return roundi(g.coins * float(cfg.share))


## Wakes him if fainted. Returns the coins it cost (0 if he was awake).
static func revive(g: GameState, cfg: Dictionary) -> int:
	if not g.fainted:
		return 0
	var paid := cost(g, cfg)
	g.coins -= paid
	g.fainted = false
	g.starving_secs = 0.0
	g.hunger = clampf(float(cfg.wake_hunger), 0.0, 100.0)
	return paid
