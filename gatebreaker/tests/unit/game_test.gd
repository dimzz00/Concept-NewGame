extends "res://tests/TestCase.gd"

const GameScript = preload("res://src/presentation/game.gd")
const PlayerProfile = preload("res://src/domain/meta/player_profile.gd")
const JsonSaveRepository = preload("res://src/infrastructure/json_save_repository.gd")

func test_clearance_awards_and_saves() -> void:
	var path := "user://test_meta_%d.json" % Time.get_ticks_usec()
	var g = GameScript.new()
	g.configure(PlayerProfile.new(), JsonSaveRepository.new(path))
	var gained = g.clearance(4000)
	assert_true(gained >= 1, "min 1 intel")
	assert_eq(g.profile.clearance_count, 1, "clearance naik")
	var reloaded = JsonSaveRepository.new(path).load_profile()["value"]
	assert_eq(reloaded.clearance_count, 1, "tersimpan")
	g.free()
	DirAccess.remove_absolute(path)

func test_purchase_persists_and_bonuses() -> void:
	var path := "user://test_meta_%d.json" % Time.get_ticks_usec()
	var g = GameScript.new()
	var p = PlayerProfile.new()
	p.intel = 10
	g.configure(p, JsonSaveRepository.new(path))
	assert_true(g.purchase_upgrade("fortify")["ok"], "beli fortify")
	assert_true(int(g.meta_bonuses()["base_hp_add"]) > 0, "bonus base hp")
	g.free()
	DirAccess.remove_absolute(path)