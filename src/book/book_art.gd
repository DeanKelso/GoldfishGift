@tool
## The book folded open on one page, drawn in code as pixel art (style refs: docs/Ref/book-*.gif).
## The other page is folded behind: its pages show as a layered stack along the left edge, with
## the stitched binding behind them; page edges peek out at the bottom. Fills the Spread.
## Swap for a texture later by replacing this node; RightPage's insets match page_rect().
class_name BookArt
extends Control

const OUTLINE := Color("#2b1a12")
const COVER := Color("#7a3f24")
const COVER_HI := Color("#9a5530")
const COVER_DARK := Color("#55291a")
const PAGE := Color("#ead7b5")
const PAGE_EDGE := Color("#f6ead2")
const PAGE_LINE := Color("#d6bb8e")

## Size of one art pixel, in screen px.
@export_range(1, 8) var art_px := 3:
	set(v):
		art_px = v
		queue_redraw()
## Cover showing around the page, in art pixels.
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
## Folded-back pages showing along the left edge, in art pixels.
@export var fold_stack := 3:
	set(v):
		fold_stack = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## The page we read, in local px (RightPage's offsets should match).
func page_rect() -> Rect2:
	var p := float(art_px)
	var x0 := (cover_side + fold_stack) * p
	var top := cover_top * p
	return Rect2(x0, top, size.x - x0 - cover_side * p, size.y - top - cover_bottom * p)


func _draw() -> void:
	var p := float(art_px)
	var full := Rect2(Vector2.ZERO, size)
	# cover: outline, body, light rim on top, stitched band at the bottom
	draw_rect(full, OUTLINE)
	draw_rect(full.grow(-p), COVER)
	draw_rect(Rect2(p, p, size.x - 2 * p, p), COVER_HI)
	var band := Rect2(p, size.y - 4 * p, size.x - 2 * p, 3 * p)
	draw_rect(band, COVER_DARK)
	var x := 2 * p
	while x < size.x - 2 * p:
		draw_rect(Rect2(x, band.position.y + p, 4 * p, p), COVER)
		x += 6 * p
	# binding down the left edge, with stitches
	draw_rect(Rect2(p, p, 2 * p, size.y - 2 * p), COVER_DARK)
	var y := 3 * p
	while y < size.y - 5 * p:
		draw_rect(Rect2(p, y, p, 2 * p), COVER)
		y += 5 * p
	var r := page_rect()
	# the folded-back page stack along the left edge
	for i in fold_stack:
		var sx := (cover_side + i) * p
		draw_rect(Rect2(sx, r.position.y + (fold_stack - i) * p, p, r.size.y), PAGE_EDGE if i % 2 == 0 else PAGE_LINE)
	# page edges peeking out below the page
	draw_rect(Rect2(r.position.x, r.end.y, r.size.x, p), PAGE_LINE)
	draw_rect(Rect2(r.position.x + p, r.end.y + p, r.size.x - p, p), PAGE_EDGE)
	_draw_page(r, p)


func _draw_page(r: Rect2, p: float) -> void:
	draw_rect(r, PAGE)
	draw_rect(Rect2(r.position, Vector2(p, r.size.y)), PAGE_LINE)  # fold crease
	var b := r.grow(-3 * p)
	if b.size.x <= 0 or b.size.y <= 0:
		return
	draw_rect(Rect2(b.position, Vector2(b.size.x, p)), PAGE_LINE)
	draw_rect(Rect2(b.position.x, b.end.y - p, b.size.x, p), PAGE_LINE)
	draw_rect(Rect2(b.position, Vector2(p, b.size.y)), PAGE_LINE)
	draw_rect(Rect2(b.end.x - p, b.position.y, p, b.size.y), PAGE_LINE)
	for c: Vector2 in [b.position, Vector2(b.end.x - 3 * p, b.position.y), Vector2(b.position.x, b.end.y - 3 * p), b.end - Vector2(3 * p, 3 * p)]:
		draw_rect(Rect2(c + Vector2(p, p), Vector2(p, p)), PAGE_LINE)
