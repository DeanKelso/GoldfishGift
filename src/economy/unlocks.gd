## What tank tiers unlock (tanks.json "unlocks"). Owning a bigger tank keeps everything smaller tanks unlocked.
class_name Unlocks
extends RefCounted


static func has_tank_unlock(tiers: Array[Dictionary], tank_tier: int, what: String) -> bool:
	for i in mini(tank_tier + 1, tiers.size()):
		if str(tiers[i].get("unlocks", "")) == what:
			return true
	return false
