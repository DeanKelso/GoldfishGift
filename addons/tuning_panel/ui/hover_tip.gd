## The hover pop-up for a setting or command: name, what it does, unit, saved
## value and limits.
class_name TpHoverTip
extends RefCounted

const WIDTH: float = 340.0


## Pop-up content for [param setting] (shown by TpHoverPopup).
static func for_setting(setting: TpSetting) -> Control:
	var lines: PackedStringArray = []
	var title: String = "[b]%s[/b]" % setting.id.get_slice("|", 1) if setting.id.contains("|") else "[b]%s[/b]" % setting.id
	if not setting.unit.is_empty():
		title += "   [color=#8fc1ff]%s[/color]" % setting.unit
	lines.append(title)
	if setting.missing_description():
		lines.append("[color=#ff9b6b]No description yet. Add \"desc\" in code, meta.json or the file's _meta.[/color]")
	else:
		lines.append(setting.description)
	var facts: PackedStringArray = ["Saved: %s" % TpFormat.value(setting, setting.saved_value)]
	if setting.type in ["number", "whole"]:
		var span: Vector2 = TpSliderMath.soft_range(setting)
		facts.append("Slider: %s – %s" % [String.num(span.x, 3), String.num(span.y, 3)])
		if setting.has_low or setting.has_high:
			facts.append(
				"Limits: %s – %s" % [
					String.num(setting.low, 3) if setting.has_low else "…",
					String.num(setting.high, 3) if setting.has_high else "…"
				]
			)
	lines.append("[color=#aaaaaa]%s[/color]" % "  ·  ".join(facts))
	lines.append("[color=#777777]%s[/color]" % setting.id)
	return _box("\n".join(lines))


## Pop-up with [param title] and [param body] (debug commands, keys).
static func simple(title: String, body: String) -> Control:
	return _box(body if title.is_empty() else "[b]%s[/b]\n%s" % [title, body])


static func _box(bbcode: String) -> Control:
	var label: RichTextLabel = RichTextLabel.new()
	label.bbcode_enabled = true
	label.fit_content = true
	label.custom_minimum_size.x = WIDTH
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = bbcode
	return label
