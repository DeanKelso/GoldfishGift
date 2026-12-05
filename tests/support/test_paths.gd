## Where tests keep their scratch files. When tests run in parallel, each Godot
## process gets its own folder from the TEST_SHARD environment variable, so one
## process deleting its scratch files can't pull them out from under another.
class_name TestPaths
extends RefCounted

## Set by tools/run_tests.sh for each parallel Godot process.
const SHARD_VARIABLE: String = "TEST_SHARD"


## Returns [param name] inside this process's scratch area, such as
## "user://saves" alone, or "user://test_shard_2/saves" in shard 2.
static func of(name: String) -> String:
	var shard: String = OS.get_environment(SHARD_VARIABLE)
	if shard.is_empty():
		return "user://%s" % name
	return "user://test_shard_%s/%s" % [shard, name]
