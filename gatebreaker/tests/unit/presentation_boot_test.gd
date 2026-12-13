extends "res://tests/TestCase.gd"

func test_game_builds_session() -> void:
	var Game = load("res://src/presentation/game.gd")
	var PlayerProfile = load("res://src/domain/meta/player_profile.gd")
	var JsonSaveRepository = load("res://src/infrastructure/json_save_repository.gd")
	var path := "user://test_boot_%d.json" % Time.get_ticks_usec()
	var g = Game.new()
	g.configure(PlayerProfile.new(), JsonSaveRepository.new(path))
	var ctx = g.build_session("stage_1")
	assert_true(ctx["session"] != null, "Game membuat sesi")
	assert_eq(ctx["session"].current_wave(), 1, "mulai wave 1")
	g.free()
	DirAccess.remove_absolute(path)

func test_project_is_portrait() -> void:
	var cfg = ProjectSettings.get_setting("display/window/size/viewport_height")
	assert_eq(int(cfg), 1920, "tinggi viewport portrait")

func test_portrait_orientation_enforced() -> void:
	var o = ProjectSettings.get_setting("display/window/handheld/orientation")
	assert_eq(int(o), 1, "orientasi handheld = portrait")

func test_scenes_and_views_load() -> void:
	for p in ["res://scenes/main_menu.tscn", "res://scenes/battle.tscn"]:
		var ps = load(p)
		assert_true(ps != null and ps is PackedScene, p + " termuat sebagai PackedScene")

func test_view_scripts_parse() -> void:
	for p in [
		"res://src/presentation/hud_view.gd",
		"res://src/presentation/lane_view.gd",
		"res://src/presentation/slot_panel_view.gd",
		"res://src/presentation/result_overlay.gd",
	]:
		assert_true(load(p) != null, p + " parse")

func test_game_has_selected_stage() -> void:
	var Game = load("res://src/presentation/game.gd")
	var g = Game.new()
	assert_eq(str(g.selected_stage), "stage_1", "default stage_1")
	g.free()

func test_lab_scene_loads() -> void:
	var ps = load("res://scenes/lab.tscn")
	assert_true(ps is PackedScene, "lab termuat")

func test_slot_panel_has_skill_signal() -> void:
	var SlotPanelView = load("res://src/presentation/slot_panel_view.gd")
	var v = SlotPanelView.new()
	var got := [""]
	v.skill_used.connect(func(id): got[0] = id)
	v.skill_used.emit("airstrike")
	assert_eq(got[0], "airstrike", "signal skill_used")
	v.free()
