extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const RunBuilder = preload("res://src/application/run_builder.gd")

func test_build_respects_overrides() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = RunBuilder.build(catalog, Balance.new(), "stage_1", 9, 123, 400, 2)
	assert_eq(ctx["base_hp_max"], 123, "base override")
	assert_eq(ctx["wallet"].credits(), 400, "credits override")
	assert_eq(ctx["field"].lane_count, 2, "lanes override")
	assert_eq(ctx["session"].current_wave(), 1, "wave 1")

func test_bonus_meta_applied() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	var ctx = RunBuilder.build(catalog, Balance.new(), "stage_1", 1, 100, 300, 3, {"base_hp_add": 20, "start_credits_add": 50, "energy_cap_add": 1})
	assert_eq(ctx["base_hp_max"], 120, "fortify +20")
	assert_eq(ctx["wallet"].credits(), 350, "war chest +50")
	assert_eq(ctx["wallet"].energy_cap, 11, "logistics +1 cap")