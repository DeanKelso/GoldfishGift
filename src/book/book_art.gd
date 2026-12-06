@tool
## The open 2-page book, drawn in code as pixel art (style refs: docs/Ref/book-*.gif). Fills the
## Spread: cover, two parchment pages with a border and corner marks, page-stack edges, spine
## shading and the dark notch at the bottom of the spine. Swap for a texture later by replacing
## this node; RightPage's insets match cover_* below.
class_name BookArt
extends Control

const OUTLINE := Color("#2b1a12")
const COVER := Color("#7a3f24")
const COVER_HI := Color("#9a5530")
const COVER_DARK := Color("#55291a")
const PAGE := Color("#ead7b5")
const PAGE_EDGE := Color("#f6ead2")
const PAGE_LINE := Color("#d6bb8e")
const PAGE_SHADE := Color(0.55, 0.38, 0.22, 0.12)

## Size of one art pixel, in screen px.
@export_range(1, 8) var art_px := 3:
	set(v):
		art_px = v
		queue_redraw()
## Cover showing around the pages, in art pixels.
@export var cover_side := 3:
	set(v):
		cover_side = v
		queue_redraw()
@export var cover_top := 2:
	set(v):
		cover_top = v
		queue_redraw()
@export var cover_bottom := 6:
	set(v):
		cover_bottom = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## Rect of a page (0 = left, 1 = right) in local px.
func page_rect(i: int) -> Rect2:
	var p := float(art_px)
	var mid := size.x / 2.0
	var top := cover_top * p
	var bottom := size.y - cover_bottom * p
	var x0 := cover_side * p if i == 0 else mid + p
	var x1 := mid - p if i == 0 else size.x - cover_side * p
	return Rect2(x0, top, x1 - x0, bottom - top)


func _draw() -> void:
	var p := float(art_px)
	var full := Rect2(Vector2.ZERO, size)
	# cover: outline, body, a light rim on top, stitched band at the bottom
	draw_rect(full, OUTLINE)
	draw_rect(full.grow(-p), COVER)
	draw_rect(Rect2(p, p, size.x - 2 * p, p), COVER_HI)
	var band := Rect2(p, size.y - 4 * p, size.x - 2 * p, 3 * p)
	draw_rect(band, COVER_DARK)
	var x := 2 * p
	while x < size.x - 2 * p:
		draw_rect(Rect2(x, band.position.y + p, 4 * p, p), COVER)
		x += 6 * p
	for i in 2:
		_draw_page(page_rect(i), i, p)
	# spine: dark seam and the notch at the bottom
	var mid := size.x / 2.0
	draw_rect(Rect2(mid - p, cover_top * p, 2 * p, size.y - (cover_top + cover_bottom) * p), COVER_DARK)
	draw_rect(Rect2(mid - 3 * p, size.y - (cover_bottom + 1) * p, 6 * p, (cover_bottom - 1) * p), OUTLINE)
	draw_rect(Rect2(mid - 2 * p, size.y - (cover_bottom + 2) * p, 4 * p, p), OUTLINE)


func _draw_page(r: Rect2, i: int, p: float) -> void:
	# page-stack edges peeking out below the page
	draw_rect(Rect2(r.position.x, r.end.y, r.size.x, p), PAGE_LINE)
	draw_rect(Rect2(r.position.x, r.end.y + p, r.size.x, p), PAGE_EDGE)
	draw_rect(r, PAGE)
	# shading toward the spine
	for s in 4:
		var w := (4 - s) * p
		var sx := r.end.x - w if i == 0 else r.position.x
		draw_rect(Rect2(sx, r.position.y, w, r.size.y), PAGE_SHADE)
	# inner border + corner marks
	var b := r.grow(-3 * p)
	if b.size.x <= 0 or b.size.y <= 0:
		return
	draw_rect(Rect2(b.position, Vector2(b.size.x, p)), PAGE_LINE)
	draw_rect(Rect2(b.position.x, b.end.y - p, b.size.x, p), PAGE_LINE)
	draw_rect(Rect2(b.position, Vector2(p, b.size.y)), PAGE_LINE)
	draw_rect(Rect2(b.end.x - p, b.position.y, p, b.size.y), PAGE_LINE)
	for c: Vector2 in [b.position, Vector2(b.end.x - 3 * p, b.position.y), Vector2(b.position.x, b.end.y - 3 * p), b.end - Vector2(3 * p, 3 * p)]:
		draw_rect(Rect2(c + Vector2(p, p), Vector2(p, p)), PAGE_LINE)
