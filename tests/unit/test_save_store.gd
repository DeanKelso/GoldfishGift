extends GutTest
## Saving to disk: round trip, missing/corrupt file gives defaults, backup file kept.

var DIR := TestPaths.of("test_saves")  # own folder per parallel test process


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(DIR.path_join(f))


func test_round_trip() -> void:
	var path := DIR.path_join("save.json")
	assert_true(SaveStore.write(path, {coins = 42, name = "Gilligin"}))
	assert_eq(SaveStore.read(path), {coins = 42, name = "Gilligin"})


func test_missing_file_returns_empty() -> void:
	assert_eq(SaveStore.read(DIR.path_join("nope.json")), {})


func test_corrupt_file_falls_back_to_backup() -> void:
	var path := DIR.path_join("save.json")
	SaveStore.write(path, {coins = 1})
	SaveStore.write(path, {coins = 2})  # previous save becomes .bak
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	assert_eq(SaveStore.read(path), {coins = 1})
