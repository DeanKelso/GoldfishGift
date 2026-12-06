## Placeholder pixel art for junk kinds, drawn in code. Swap for sprites later by kind id
## (the ids match design/economy/junk.json). s = size of one art pixel.
class_name JunkArt
extends RefCounted

const POOP := Color("#6b4a2b")
const POOP_HI := Color("#8a6238")
const ALGAE := Color("#4f8a3c")
const ALGAE_HI := Color("#7fbf5a")
const FLAKE_OLD := Color("#9b8466")
const SOCK := Color("#f2efe6")
const SOCK_STRIPE := Color("#d9534f")
const BOOT := Color("#5a3d26")
const BOOT_SOLE := Color("#2e2118")
const DRAGON := Color("#c0392b")
const DRAGON_WING := Color("#e67e22")
const GOLD := Color("#f4c542")
const GOLD_HI := Color("#fff3a8")
const BOX := Color("#c0392b")
const RIBBON := Color("#f1c40f")

# Each kind: rows of characters, one per art pixel ("." = empty), bottom-centred on the spot.
const SHAPES := {
	poop = [".....", "..a..", ".aba.", "aaaaa"],
	gold_poop = ["b....", "..a..", ".aba.", "aaaaa"],
	algae = [".b..b", "abaab", "aaaaa"],
	old_flakes = ["a.a..", "..a.a", "a.aa."],
	sock = [".bb..", ".aa..", ".bb..", ".aaaa", ".aaaa"],
	boot = ["aa...", "aa...", "aa...", "aaaaa", "bbbbb"],
	dragon_toy = ["...b.", ".bba.", "aaaa.", "a..a."],
	present = ["..bb.b..", ".b.bb...", "aaabaaaa", "aaabaaaa", "bbbbbbbb", "aaabaaaa", "aaabaaaa"],
}
const COLORS := {
	poop = [POOP, POOP_HI], gold_poop = [GOLD, GOLD_HI], algae = [ALGAE, ALGAE_HI], old_flakes = [FLAKE_OLD, FLAKE_OLD],
	sock = [SOCK, SOCK_STRIPE], boot = [BOOT, BOOT_SOLE], dragon_toy = [DRAGON, DRAGON_WING],
	present = [BOX, RIBBON],
}


static func draw(ci: CanvasItem, kind: String, bottom_centre: Vector2, s: float) -> void:
	var rows: Array = SHAPES.get(kind, SHAPES.poop)
	var cols: Array = COLORS.get(kind, COLORS.poop)
	var w: int = (rows[0] as String).length()
	var top_left := bottom_centre - Vector2(w * s / 2.0, rows.size() * s)
	for r in rows.size():
		var line: String = rows[r]
		for c in line.length():
			var ch := line[c]
			if ch != ".":
				ci.draw_rect(Rect2(top_left + Vector2(c, r) * s, Vector2(s, s)), cols[0] if ch == "a" else cols[1])
