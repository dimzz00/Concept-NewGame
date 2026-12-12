extends "res://tests/TestCase.gd"

const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const MetaUpgrade = preload("res://src/domain/meta/meta_upgrade.gd")

func _catalog() -> Dictionary:
	return {"logistics": {"base_cost": 10, "growth": 1.5, "max_level": 2}}

func test_cost_scales() -> void:
	var meta = MetaUpgrade.new(_catalog())
	assert_eq(meta.cost_for_next(0, "logistics"), 10, "level 0 -> 10")
	assert_eq(meta.cost_for_next(1, "logistics"), 15, "level 1 -> 15")

func test_purchase_deducts_and_levels() -> void:
	var meta = MetaUpgrade.new(_catalog())
	var profile = PlayerProfile.new()
	profile.intel = 10
	var result = meta.purchase(profile, "logistics")
	assert_true(result["ok"], "beli berhasil")
	assert_eq(profile.intel, 0, "intel terpotong")
	assert_eq(meta.level_of(profile, "logistics"), 1, "level naik")

func test_purchase_insufficient_rejected() -> void:
	var meta = MetaUpgrade.new(_catalog())
	var profile = PlayerProfile.new()
	profile.intel = 9
	var result = meta.purchase(profile, "logistics")
	assert_false(result["ok"], "intel kurang -> ditolak")
	assert_eq(profile.intel, 9, "intel tak berubah")
	assert_eq(meta.level_of(profile, "logistics"), 0, "level tetap")

func test_purchase_at_max_rejected() -> void:
	var meta = MetaUpgrade.new(_catalog())
	var profile = PlayerProfile.new()
	profile.intel = 1000
	meta.purchase(profile, "logistics")
	meta.purchase(profile, "logistics")
	assert_eq(meta.level_of(profile, "logistics"), 2, "mencapai max")
	var result = meta.purchase(profile, "logistics")
	assert_false(result["ok"], "di max ditolak")
	assert_eq(meta.level_of(profile, "logistics"), 2, "level tetap max")

func test_unknown_id_rejected() -> void:
	var meta = MetaUpgrade.new(_catalog())
	var profile = PlayerProfile.new()
	profile.intel = 100
	var result = meta.purchase(profile, "tidak_ada")
	assert_false(result["ok"], "id tak dikenal ditolak")