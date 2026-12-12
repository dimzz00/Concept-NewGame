extends "res://tests/TestCase.gd"

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const SaveMigrations = preload("res://src/infrastructure/save_migrations.gd")

func test_missing_version_becomes_current() -> void:
	var out = SaveMigrations.migrate({"display_name": "A"})
	assert_eq(int(out["save_version"]), PlayerProfile.CURRENT_VERSION, "versi naik ke current")

func test_missing_fields_filled() -> void:
	var out = SaveMigrations.migrate({"display_name": "A"})
	assert_eq(int(out.get("intel", -1)), 0, "intel diisi default")
	assert_eq(int(out.get("clearance_count", -1)), 0, "clearance diisi default")
	assert_eq(out.get("upgrades", null), {}, "upgrades diisi default")

func test_existing_values_preserved() -> void:
	var out = SaveMigrations.migrate({"save_version": 1, "intel": 9})
	assert_eq(int(out["intel"]), 9, "nilai lama dipertahankan")