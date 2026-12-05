## Sums up a run of tools/run_tests.sh: totals over every process, which tests
## failed and why, and what to remember for next time (each test file's time, so
## shards balance, and the files that failed, so they run first).
##
## Run with: godot --headless -s tools/test_results.gd -- --dir=<run folder>
## A process stopped early at a failure leaves no report, so its log is read too.
extends SceneTree

const TIMES_PATH: String = "res://.godot/test_times.json"
const FAILED_PATH: String = "res://.godot/test_failed.txt"

var _tests: int = 0
var _passed: int = 0
var _times: Dictionary = {}
var _failed_files: PackedStringArray = PackedStringArray()
var _failures: PackedStringArray = PackedStringArray()


func _init() -> void:
	var folder: String = ""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--dir="):
			folder = argument.trim_prefix("--dir=")
	_load_times()
	for name: String in DirAccess.get_files_at(folder):
		if name.ends_with(".xml"):
			_read_report(folder.path_join(name))
		elif name.begins_with("shard_") and name.ends_with(".log"):
			_read_log(folder.path_join(name))
	_save()
	print("=== RESULTS")
	for line: String in _failures:
		print(line)
	print("%d tests, %d passed, in %d files timed." % [_tests, _passed, _times.size()])
	quit()


## GUT's JUnit report: a testsuite per file with its time, and a testcase per
## test, holding a failure if it failed.
func _read_report(path: String) -> void:
	var parser: XMLParser = XMLParser.new()
	if parser.open(path) != OK:
		return
	var file: String = ""
	var test: String = ""
	while parser.read() == OK:
		if parser.get_node_type() != XMLParser.NODE_ELEMENT:
			continue
		match parser.get_node_name():
			"testsuite":
				file = parser.get_named_attribute_value_safe("name")
				var seconds: String = parser.get_named_attribute_value_safe("time")
				if not file.begins_with("res://"):
					file = "res://" + file
				if seconds.is_valid_float():
					_times[file] = snappedf(seconds.to_float(), 0.01)
			"testcase":
				test = parser.get_named_attribute_value_safe("name")
				_tests += 1
				_passed += 1
			"failure":
				_passed -= 1
				# The reason is the text inside, the message is just "failed". Godot
				# hands back CDATA text as the node name.
				var why: String = parser.get_named_attribute_value_safe("message")
				if parser.read() == OK and parser.get_node_type() == XMLParser.NODE_CDATA:
					why = parser.get_node_name().strip_edges().replace("\n", "\n    ")
				_fail(file, test, why)


## A log stopped early has no report: its failures are found in the text.
## GUT prints a file's path, then "* test_name", then "[Failed]: why".
func _read_log(path: String) -> void:
	var report: String = path.get_basename() + ".xml"
	if FileAccess.file_exists(report):
		return
	var file: String = ""
	var test: String = ""
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		var text: String = line.strip_edges()
		if text.begins_with("res://") and text.ends_with(".gd"):
			file = text
		elif text.begins_with("* "):
			test = text.trim_prefix("* ")
		elif text.begins_with("[Failed]"):
			_fail(file, test, text.trim_prefix("[Failed]:").strip_edges())
		elif text.contains("Parse Error") or text.contains("Failed to load script"):
			_fail(file, "(script didn't compile)", text)


func _fail(file: String, test: String, why: String) -> void:
	if not _failed_files.has(file) and not file.is_empty():
		_failed_files.append(file)
	_failures.append("FAILED %s  %s\n    %s" % [file.trim_prefix("res://"), test, why])


func _load_times() -> void:
	if FileAccess.file_exists(TIMES_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIMES_PATH))
		if parsed is Dictionary:
			_times = parsed


## Times merge into the old ones, since a picked run only times some files.
func _save() -> void:
	var times_file: FileAccess = FileAccess.open(TIMES_PATH, FileAccess.WRITE)
	times_file.store_string(JSON.stringify(_times, "\t", true))
	times_file.close()
	var failed_file: FileAccess = FileAccess.open(FAILED_PATH, FileAccess.WRITE)
	failed_file.store_string(
		"\n".join(_failed_files) + ("\n" if not _failed_files.is_empty() else "")
	)
	failed_file.close()
