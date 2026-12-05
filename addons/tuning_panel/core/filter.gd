## Which settings the tree shows: search words plus the Changed only, Pinned only
## and Missing descriptions filters.
class_name TpFilter
extends RefCounted


## True when [param setting] should show. Every word in [param words] must be in
## its id, description or unit. [param options]: changed_only, pinned_only,
## missing_only (bools) and pins (id → true).
static func matches(setting: TpSetting, words: String, options: Dictionary) -> bool:
	if options.get("changed_only", false) and not setting.is_changed():
		return false
	if options.get("pinned_only", false) and not options.get("pins", {}).has(setting.id):
		return false
	if options.get("missing_only", false) and not setting.missing_description():
		return false
	var text: String = ("%s %s %s" % [setting.id, setting.description, setting.unit]).to_lower()
	for word: String in words.to_lower().split(" ", false):
		if not text.contains(word):
			return false
	return true
