## Junk in the tank (rules only). Dirt earns junk_due; whole units become items lying on
## the sand. Tapping one cleans it: pays once, tops up the clean meter, and rare kinds
## (presents) hold an unlock. cfg = {kinds, max_in_tank, junk_pay, clean_per_junk}, where
## kinds = {name: {weight, pay_mult, unlock}} (design/economy/junk.json).
class_name Junk
extends RefCounted


## Turns whole junk_due into items (up to max_in_tank; the rest waits). Returns how many.
static func spawn(g: GameState, rng: RandomNumberGenerator, cfg: Dictionary) -> int:
	var made := 0
	while g.junk_due >= 1.0 and g.junk.size() < int(cfg.max_in_tank):
		var kind := pick_kind(g, rng, cfg.kinds)
		if kind == "":
			break
		g.junk.append({kind = kind, x = rng.randf(), y = rng.randf()})
		g.junk_due -= 1.0
		made += 1
	return made


## Weighted pick. Kinds holding an unlock are skipped once it's owned or already lying
## in the tank, so each present turns up once.
static func pick_kind(g: GameState, rng: RandomNumberGenerator, kinds: Dictionary) -> String:
	var total := 0.0
	var ok: Array = []
	for k: String in kinds:
		var unlock := str(kinds[k].get("unlock", ""))
		if unlock != "" and (g.unlocks.has(unlock) or _in_tank(g, k)):
			continue
		if float(kinds[k].get("weight", 0.0)) <= 0.0:
			continue  # e.g. gold poop: only made by eating
		ok.append(k)
		total += maxf(0.0, float(kinds[k].get("weight", 0.0)))
	if total <= 0.0:
		return ""
	var roll := rng.randf() * total
	for k: String in ok:
		roll -= maxf(0.0, float(kinds[k].get("weight", 0.0)))
		if roll < 0.0:
			return k
	return ok[-1]


## Cleans item [param index]: removes it, pays its own value (gold poop) or junk_pay × its
## pay_mult, adds clean_per_junk × clean_mult to the clean meter, counts collectable finds
## and gives its unlock. Returns {coins, unlock, kind}.
static func clean(g: GameState, index: int, cfg: Dictionary) -> Dictionary:
	if index < 0 or index >= g.junk.size():
		return {coins = 0, unlock = "", kind = ""}
	var item: Dictionary = g.junk[index]
	var kind := str(item.kind)
	g.junk.remove_at(index)
	var info: Dictionary = cfg.kinds.get(kind, {})
	var coins := int(item.value) if item.has("value") 			else roundi(float(cfg.junk_pay) * float(info.get("pay_mult", 1.0)))
	g.coins += coins
	g.clean = minf(100.0, g.clean + float(cfg.clean_per_junk) * float(info.get("clean_mult", 1.0)))
	if info.get("collect", false):
		g.found[kind] = int(g.found.get(kind, 0)) + 1
	var unlock := str(info.get("unlock", ""))
	if unlock != "" and not g.unlocks.has(unlock):
		g.unlocks.append(unlock)
	return {coins = coins, unlock = unlock, kind = kind}


## A gold nugget he just pooped, worth [param value] coins. Ignores max_in_tank: gold is
## never lost to a full tank.
static func add_gold_poop(g: GameState, value: int, x: float, y: float) -> void:
	g.junk.append({kind = "gold_poop", value = value, x = x, y = y})


static func _in_tank(g: GameState, kind: String) -> bool:
	for j: Dictionary in g.junk:
		if j.kind == kind:
			return true
	return false
