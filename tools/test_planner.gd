## Plans a test run for tools/run_tests.sh: which test files to run, which go first
## because they're the likeliest to fail, and how to split the rest across
## parallel Godot processes so they finish together.
##
## Run with: godot --headless -s tools/test_planner.gd -- <options>
##   --changed=<file>  a list of changed files, one per line; omit to run all
##   --shards=<n>      how many processes to split into
##   --out=<file>      where to write the plan
##
## Picking: every script, scene and resource is read for what it uses (class
## names and res:// paths). A test runs if it uses a changed file, directly or
## through anything else. Changes the reading can't follow, such as the test
## setup, the engine settings or a deleted script, run everything.
##
## Order: test files that failed last time run first on their own, so a fix can be
## checked in seconds. Then the rest split across processes, balanced by the
## times of the last runs (in .godot/test_times.json), each process starting with
## the tests of the files that changed, the likeliest to fail.
extends SceneTree

const TIMES_PATH: String = "res://.godot/test_times.json"
const FAILED_PATH: String = "res://.godot/test_failed.txt"
const TEST_ROOT: String = "res://tests"
## Folders never read: Godot's cache, Git, third-party code and these tools.
const SKIPPED: Array[String] = ["res://.godot", "res://.git", "res://addons", "res://tools"]
const READ_EXTENSIONS: Array[String] = ["gd", "tscn", "tres", "cfg", "json"]
## Changing any of these can affect every test in ways reading can't see.
const RUN_ALL_FILES: Array[String] = [
	"res://project.godot",
	"res://.gutconfig.json",
	"res://tests/support/test_run_setup.gd",
]
## Set in tools/test_config.sh (RULES_DIR, WHOLE_GAME_TESTS), passed by run_tests.sh
## as TEST_RULES_DIR / TEST_WHOLE_GAME_DIRS. Tests that play the whole game also
## run on any change under the rules folder, since they cover rules working together.
var _whole_game_tests: Array[String] = _env_folders("TEST_WHOLE_GAME_DIRS")
var _rules_root: String = _first(_env_folders("TEST_RULES_DIR"))
## A guess for a test file with no time recorded yet, in seconds.
const UNKNOWN_SECONDS: float = 3.0
## Picking this share of the files or more just runs them all.
const ALL_SHARE: float = 0.7

## Every file read, to the files and class names it uses.
var _uses: Dictionary[String, PackedStringArray] = {}
## Class name to the script declaring it.
var _classes: Dictionary[String, String] = {}


func _init() -> void:
	var options: Dictionary = _options()
	var shards: int = maxi(int(options.get("shards", "4")), 1)
	var out: String = options.get("out", "res://.godot/test_plan.txt")
	var all_tests: PackedStringArray = _test_files()
	var picked: PackedStringArray = all_tests
	var reason: String = "all %d test files" % all_tests.size()
	var changed: PackedStringArray = PackedStringArray()
	if options.has("changed"):
		changed = _read_changed(options["changed"])
		var choice: Dictionary = _pick(changed, all_tests)
		picked = choice["tests"]
		reason = choice["reason"]

	var times: Dictionary = _times()
	var first: PackedStringArray = _last_failures(picked)
	var rest: PackedStringArray = PackedStringArray()
	for test: String in picked:
		if not first.has(test):
			rest.append(test)
	# A short retry batch of only failures is worth running on its own; when it's
	# everything, splitting it is faster.
	if first.size() == picked.size() and picked.size() > 1:
		rest = first
		first = PackedStringArray()

	var lines: PackedStringArray = PackedStringArray(["reason\t" + reason])
	if not first.is_empty():
		lines.append("first\t" + ",".join(first))
	for shard: PackedStringArray in _split(rest, shards, times):
		if not shard.is_empty():
			lines.append("shard\t" + ",".join(_direct_first(shard, changed, times)))
	var file: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	quit()


#region Picking


## Returns {"tests", "reason"}: the test files that use any of [param changed].
func _pick(changed: PackedStringArray, all_tests: PackedStringArray) -> Dictionary:
	if changed.is_empty():
		return {"tests": PackedStringArray(), "reason": "nothing changed"}
	for path: String in changed:
		if (
			RUN_ALL_FILES.has(path)
			or path.begins_with("res://addons/")
			or path.begins_with("res://tools/")
		):
			return {"tests": all_tests, "reason": "%s changed, so all of them" % path}
		var is_code: bool = path.get_extension() in ["gd", "tscn", "tres"]
		if is_code and not FileAccess.file_exists(path):
			return {"tests": all_tests, "reason": "%s was deleted, so all of them" % path}

	_read_project()
	var users: Dictionary[String, PackedStringArray] = _users()
	var reached: Dictionary[String, bool] = {}
	var queue: Array[String] = []
	var starts: PackedStringArray = changed.duplicate()
	for path: String in changed:
		# A resource file stands for the script it holds values for, so
		# changing its values runs that script's tests.
		if path.get_extension() == "tres":
			starts.append_array(_uses.get(path, PackedStringArray()))
		# Code often names a folder rather than each file in it (the game data is
		# loaded as "res://design"), so a changed file also counts as a change to
		# every folder above it that something mentions.
		var folder: String = path.get_base_dir()
		while folder.length() > "res://".length():
			if _mentioned(folder):
				starts.append(folder)
			folder = folder.get_base_dir()
	for path: String in starts:
		reached[path] = true
		queue.append(path)
	while not queue.is_empty():
		var path: String = queue.pop_back()
		for user: String in users.get(path, PackedStringArray()):
			if not reached.has(user):
				reached[user] = true
				queue.append(user)

	var touches_sim: bool = false
	for path: String in starts:
		touches_sim = touches_sim or (_rules_root != "" and path.begins_with(_rules_root))
	var picked: PackedStringArray = PackedStringArray()
	for test: String in all_tests:
		var plays_whole_game: bool = false
		for folder: String in _whole_game_tests:
			plays_whole_game = plays_whole_game or test.begins_with(folder)
		if reached.has(test) or (touches_sim and plays_whole_game):
			picked.append(test)
	if picked.size() >= all_tests.size() * ALL_SHARE:
		return {"tests": all_tests, "reason": "the change reaches most tests, so all of them"}
	return {
		"tests": picked,
		"reason":
		"the %d of %d test files that use what changed" % [picked.size(), all_tests.size()],
	}


## True when any file read mentions [param path] (a file or folder).
func _mentioned(path: String) -> bool:
	for used: PackedStringArray in _uses.values():
		if used.has(path):
			return true
	return false


## Returns each file to the files that use it, the reverse of [member _uses].
func _users() -> Dictionary[String, PackedStringArray]:
	var users: Dictionary[String, PackedStringArray] = {}
	for path: String in _uses:
		for used: String in _uses[path]:
			if not users.has(used):
				users[used] = PackedStringArray()
			users[used].append(path)
	return users


## Reads every file for the res:// paths and class names it mentions.
func _read_project() -> void:
	var files: PackedStringArray = _all_files("res://")
	var texts: Dictionary[String, String] = {}
	var class_line: RegEx = RegEx.create_from_string(
		r"(?m)^(?:@\w+\s+)*class_name\s+([A-Za-z_]\w*)"
	)
	for path: String in files:
		if path.get_extension() not in READ_EXTENSIONS:
			continue
		texts[path] = FileAccess.get_file_as_string(path)
		if path.get_extension() == "gd":
			var found: RegExMatch = class_line.search(texts[path])
			if found != null:
				_classes[found.get_string(1)] = path

	var res_path: RegEx = RegEx.create_from_string(r"res://[^\"'\s\)]+")
	var word: RegEx = RegEx.create_from_string(r"\b[A-Z][A-Za-z0-9_]*\b")
	for path: String in texts:
		var used: Dictionary[String, bool] = {}
		for found: RegExMatch in res_path.search_all(texts[path]):
			used[found.get_string().trim_suffix(".uid")] = true
		if path.get_extension() == "gd":
			for found: RegExMatch in word.search_all(texts[path]):
				var script: String = _classes.get(found.get_string(), "")
				if not script.is_empty() and script != path:
					used[script] = true
		_uses[path] = PackedStringArray(used.keys())


#endregion
#region Ordering and splitting


## Returns the picked test files that failed last run. They run on their own
## before the rest, so fixing a failure and running again shows the answer in
## seconds.
func _last_failures(picked: PackedStringArray) -> PackedStringArray:
	var failed: PackedStringArray = PackedStringArray()
	if FileAccess.file_exists(FAILED_PATH):
		for line: String in FileAccess.get_file_as_string(FAILED_PATH).split("\n", false):
			if picked.has(line.strip_edges()):
				failed.append(line.strip_edges())
	return failed


## Puts the tests that changed, or use a changed file directly, at the front of
## [param shard], quickest first, since they're the likeliest to fail. A failure
## then shows up early, while a pass takes no longer.
func _direct_first(
	shard: PackedStringArray, changed: PackedStringArray, times: Dictionary
) -> PackedStringArray:
	var direct: Array = []
	var others: Array = []
	for test: String in shard:
		var is_direct: bool = changed.has(test)
		for path: String in changed:
			is_direct = is_direct or _uses.get(test, PackedStringArray()).has(path)
		if is_direct:
			direct.append(test)
		else:
			others.append(test)
	direct.sort_custom(
		func(a: String, b: String) -> bool:
			return times.get(a, UNKNOWN_SECONDS) < times.get(b, UNKNOWN_SECONDS)
	)
	return PackedStringArray(direct + others)


## Splits [param tests] into [param count] groups of about equal time: longest
## first, each into the group with the least so far.
func _split(tests: PackedStringArray, count: int, times: Dictionary) -> Array[PackedStringArray]:
	var sorted: Array = Array(tests)
	sorted.sort_custom(
		func(a: String, b: String) -> bool:
			return times.get(a, UNKNOWN_SECONDS) > times.get(b, UNKNOWN_SECONDS)
	)
	var groups: Array[PackedStringArray] = []
	var totals: Array[float] = []
	for index: int in count:
		groups.append(PackedStringArray())
		totals.append(0.0)
	for test: String in sorted:
		var lightest: int = totals.find(totals.min())
		groups[lightest].append(test)
		totals[lightest] += times.get(test, UNKNOWN_SECONDS)
	return groups


#endregion
#region Files


func _test_files() -> PackedStringArray:
	var tests: PackedStringArray = PackedStringArray()
	for path: String in _all_files(TEST_ROOT):
		var name: String = path.get_file()
		# Helpers in tests/support, such as test_paths.gd, aren't tests.
		var is_helper: bool = path.begins_with(TEST_ROOT + "/support/")
		if name.begins_with("test_") and name.ends_with(".gd") and not is_helper:
			tests.append(path)
	tests.sort()
	return tests


func _all_files(folder: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if SKIPPED.has(folder.trim_suffix("/")):
		return found
	var base: String = folder if folder.ends_with("/") else folder + "/"
	for name: String in DirAccess.get_files_at(folder):
		found.append(base + name)
	for sub: String in DirAccess.get_directories_at(folder):
		if not sub.begins_with("."):
			found.append_array(_all_files(base + sub))
	return found


## Changed paths from the shell come relative to the project, like
## "source/sim/merge_rules.gd". A .uid file stands for its script.
func _read_changed(list_path: String) -> PackedStringArray:
	var changed: PackedStringArray = PackedStringArray()
	for line: String in FileAccess.get_file_as_string(list_path).split("\n", false):
		var path: String = line.strip_edges().trim_suffix(".uid")
		if not path.is_empty():
			changed.append("res://" + path)
	return changed


## Seconds each test file took on its last run, by path.
func _times() -> Dictionary:
	if not FileAccess.file_exists(TIMES_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIMES_PATH))
	return parsed if parsed is Dictionary else {}


## Space-separated folders from an environment variable, as res:// paths ending in "/".
static func _env_folders(variable: String) -> Array[String]:
	var out: Array[String] = []
	for part: String in OS.get_environment(variable).split(" ", false):
		out.append("res://" + part.trim_prefix("res://").trim_suffix("/") + "/")
	return out


static func _first(list: Array[String]) -> String:
	return list[0] if not list.is_empty() else ""


func _options() -> Dictionary:
	var options: Dictionary = {}
	for argument: String in OS.get_cmdline_user_args():
		var parts: PackedStringArray = argument.trim_prefix("--").split("=", true, 1)
		options[parts[0]] = parts[1] if parts.size() > 1 else ""
	return options

#endregion
