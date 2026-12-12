extends "res://tests/TestCase.gd"

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const JsonSaveRepository = preload("res://src/infrastructure/json_save_repository.gd")

const PATH := "user://gb_save_test.json"

func _clean() -> void:
	for p in [PATH, PATH + ".tmp", PATH + ".corrupt"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

func test_load_missing_file_returns_default() -> void:
	_clean()
	var repo = JsonSaveRepository.new(PATH)
	var result = repo.load_profile()
	assert_true(result["ok"], "file tak ada -> ok")
	assert_eq(result["value"].intel, 0, "profil default")
	_clean()

func test_save_then_load_round_trip() -> void:
	_clean()
	var repo = JsonSaveRepository.new(PATH)
	var profile = PlayerProfile.new()
	profile.intel = 7
	profile.clearance_count = 2
	profile.upgrades = {"logistics": 1}
	assert_true(repo.save(profile)["ok"], "save ok")
	var loaded = repo.load_profile()
	assert_true(loaded["ok"], "load ok")
	assert_eq(loaded["value"].intel, 7, "intel utuh")
	assert_eq(loaded["value"].clearance_count, 2, "clearance utuh")
	assert_eq(loaded["value"].upgrades, {"logistics": 1}, "upgrades utuh")
	_clean()

func test_saved_file_is_valid_json() -> void:
	_clean()
	var repo = JsonSaveRepository.new(PATH)
	repo.save(PlayerProfile.new())
	var text := FileAccess.get_file_as_string(PATH)
	assert_true(JSON.parse_string(text) != null, "file adalah JSON valid")
	_clean()

func test_temp_file_cleaned() -> void:
	_clean()
	var repo = JsonSaveRepository.new(PATH)
	repo.save(PlayerProfile.new())
	assert_false(FileAccess.file_exists(PATH + ".tmp"), "tmp dibersihkan setelah rename")
	_clean()

func test_save_overwrites_existing() -> void:
	_clean()
	var repo = JsonSaveRepository.new(PATH)
	var first = PlayerProfile.new()
	first.intel = 1
	repo.save(first)
	var second = PlayerProfile.new()
	second.intel = 9
	assert_true(repo.save(second)["ok"], "save kedua ok")
	var loaded = repo.load_profile()
	assert_eq(loaded["value"].intel, 9, "rename menimpa file lama")
	_clean()

func test_load_migrates_field_poor_file() -> void:
	_clean()
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string('{"display_name":"Z"}')
	file.close()
	var repo = JsonSaveRepository.new(PATH)
	var loaded = repo.load_profile()
	assert_true(loaded["ok"], "dokumen miskin field tetap ok")
	assert_eq(loaded["value"].intel, 0, "default terisi")
	assert_eq(loaded["value"].save_version, 1, "versi dimigrasi")
	_clean()

func test_load_corrupt_file_recovers() -> void:
	_clean()
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("not json {{{")
	file.close()
	var repo = JsonSaveRepository.new(PATH)
	var loaded = repo.load_profile()
	assert_true(loaded["ok"], "JSON korup -> pulih ke default, bukan dead-end")
	assert_true(bool(loaded.get("recovered", false)), "ditandai recovered")
	assert_eq(loaded["value"].intel, 0, "profil default")
	_clean()