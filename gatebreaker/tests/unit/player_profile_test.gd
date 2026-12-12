extends "res://tests/TestCase.gd"

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")

func test_defaults() -> void:
	var profile = PlayerProfile.new()
	assert_eq(profile.intel, 0, "intel default 0")
	assert_eq(profile.clearance_count, 0, "clearance default 0")
	assert_eq(profile.upgrades, {}, "upgrades default kosong")
	assert_eq(profile.save_version, 1, "versi default 1")

func test_round_trip() -> void:
	var profile = PlayerProfile.new()
	profile.intel = 7
	profile.clearance_count = 2
	profile.upgrades = {"logistics": 1}
	profile.display_name = "A"
	var restored = PlayerProfile.new()
	restored.from_dict(profile.to_dict())
	assert_eq(restored.intel, 7, "intel utuh")
	assert_eq(restored.clearance_count, 2, "clearance utuh")
	assert_eq(restored.upgrades, {"logistics": 1}, "upgrades utuh")
	assert_eq(restored.display_name, "A", "nama utuh")

func test_from_dict_missing_fields_uses_defaults() -> void:
	var profile = PlayerProfile.new()
	profile.from_dict({"display_name": "B"})
	assert_eq(profile.intel, 0, "field hilang -> default")
	assert_eq(profile.upgrades, {}, "upgrades default")
	assert_eq(profile.save_version, 1, "versi default")