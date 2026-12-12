extends "res://tests/TestCase.gd"

func test_game_builds_session() -> void:
	var Game = load("res://src/presentation/game.gd")
	var g = Game.new()
	var ctx = g.build_session("stage_1")
	assert_true(ctx["session"] != null, "Game membuat sesi")
	assert_eq(ctx["session"].current_wave(), 1, "mulai wave 1")
	g.free()

func test_project_is_portrait() -> void:
	var cfg = ProjectSettings.get_setting("display/window/size/viewport_height")
	assert_eq(int(cfg), 1920, "tinggi viewport portrait")
