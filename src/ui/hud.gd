## Greybox HUD in Dean's v2 layout: info card, needs meters, photo/menu, ready badge, bottom bar.
class_name Hud
extends Control

signal nav_pressed(id: String)

var _coins: Label
var _mood: Label
var _hunger: ProgressBar
var _clean: ProgressBar


func build(layout: Layout, screen: Vector2) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_info(layout.rect("info", screen))
	_build_meters(layout.rect("meters", screen))
	_button(layout.rect("photo", screen), "Photo", "photo", 12)
	_button(layout.rect("menu", screen), "MENU", "menu", 13)
	var ready := _button(layout.rect("ready", screen), "Daily word ready!", "play", 13)
	ready.add_theme_stylebox_override("normal", _box(Palette.LIME, 99))
	ready.add_theme_color_override("font_color", Color("#14300a"))
	_build_nav(layout.rect("nav", screen))


func show_state(g: GameState) -> void:
	_coins.text = str(g.coins)
	_hunger.value = g.hunger
	_clean.value = g.clean
	var h := (g.hunger + g.clean) / 2.0
	_mood.text = "%s · %s" % [g.fish_name, "happy" if h > 70 else ("okay" if h > 35 else "sad")]


func _box(c: Color, radius: int = 8, border: Color = Palette.BARK_DARK) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(radius)
	s.set_border_width_all(3)
	s.border_color = border
	s.content_margin_left = 8
	s.content_margin_right = 8
	return s


func _label(text: String, size: int, color: Color = Palette.INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _place(c: Control, r: Rect2) -> void:
	c.position = r.position
	c.size = r.size
	add_child(c)


func _button(r: Rect2, text: String, id: String, size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_stylebox_override("normal", _box(Palette.PAPER, 10))
	b.add_theme_stylebox_override("hover", _box(Palette.PAPER.lightened(0.3), 10))
	b.add_theme_stylebox_override("pressed", _box(Palette.PAPER.darkened(0.1), 10))
	b.add_theme_color_override("font_color", Palette.INK)
	b.add_theme_color_override("font_hover_color", Palette.INK)
	b.add_theme_color_override("font_pressed_color", Palette.INK)
	b.pressed.connect(func() -> void: nav_pressed.emit(id))
	_place(b, r)
	return b


func _build_info(r: Rect2) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(Palette.PAPER))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var top := HBoxContainer.new()
	top.add_child(_label("Day 1 · Plastic bag", 12))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	_coins = _label("0", 20, Palette.LIME_DARK)
	top.add_child(_label("coins", 12))
	top.add_child(_coins)
	v.add_child(top)
	_mood = _label("Gilligin · happy", 17)
	v.add_child(_mood)
	p.add_child(v)
	_place(p, r)


func _bar(c: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size.y = 8
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.2)
	var fill := StyleBoxFlat.new()
	fill.bg_color = c
	b.add_theme_stylebox_override("background", bg)
	b.add_theme_stylebox_override("fill", fill)
	return b


func _build_meters(r: Rect2) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(Color(Palette.BARK_DARK, 0.85), 8, Color(0, 0, 0, 0)))
	var g := GridContainer.new()
	g.columns = 2
	g.add_child(_label("Hunger", 11, Palette.PAPER))
	_hunger = _bar(Palette.LIME)
	g.add_child(_hunger)
	g.add_child(_label("Clean", 11, Palette.PAPER))
	_clean = _bar(Palette.LIME)
	g.add_child(_clean)
	p.add_child(g)
	_place(p, r)


func _build_nav(r: Rect2) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	for item in [["SHOP", "shop", 1.0], ["PLAY", "play", 1.5], ["COUPONS", "coupons", 1.0]]:
		var b := Button.new()
		b.text = item[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = item[2]
		var big: bool = item[1] == "play"
		b.add_theme_font_size_override("font_size", 17 if big else 14)
		b.add_theme_stylebox_override("normal", _box(Palette.LIME if big else Palette.PAPER, 14, Color("#1e130b")))
		b.add_theme_stylebox_override("pressed", _box((Palette.LIME if big else Palette.PAPER).darkened(0.15), 14, Color("#1e130b")))
		b.add_theme_stylebox_override("hover", _box((Palette.LIME if big else Palette.PAPER).lightened(0.15), 14, Color("#1e130b")))
		b.add_theme_color_override("font_color", Palette.INK)
		var id: String = item[1]
		b.pressed.connect(func() -> void: nav_pressed.emit(id))
		h.add_child(b)
	_place(h, r)
