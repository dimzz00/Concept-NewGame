extends "res://tests/TestCase.gd"

const ContentCatalog = preload("res://src/domain/content/content_catalog.gd")

func test_load_all_ok() -> void:
	var catalog = ContentCatalog.new()
	var result = catalog.load_all()
	assert_true(result["ok"], "data nyata valid: " + str(result.get("error", "")))
	assert_eq(catalog.units().size(), 12, "12 unit dimuat")
	assert_eq(catalog.enemies().size(), 9, "9 musuh dimuat")

func test_stage_has_fifteen_waves() -> void:
	var catalog = ContentCatalog.new()
	catalog.load_all()
	assert_eq(catalog.stage("stage_1").size(), 15, "15 wave")

func test_unknown_enemy_kind_rejected() -> void:
	var enemies := {"goblin": {"hp": 1, "atk": 1, "armor": 0, "speed": 1.0, "is_flying": false}}
	var units := {"grunt": {"hp": 1, "atk": 1, "atk_speed": 1.0, "range": 1}}
	var problems = ContentCatalog.validate(units, enemies, [[{"time": 0.0, "lane": 0, "enemy_kind": "naga"}]])
	assert_true(problems.size() >= 1, "kind tak dikenal dilaporkan")
	assert_true(str(problems).contains("naga"), "pesan menyebut kind")

func test_missing_field_rejected() -> void:
	var enemies := {"goblin": {"hp": 1, "atk": 1, "armor": 0, "speed": 1.0, "is_flying": false}}
	var units := {"grunt": {"hp": 1, "range": 1}}
	var problems = ContentCatalog.validate(units, enemies, [[{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}]])
	assert_true(problems.size() >= 1, "field hilang dilaporkan")

func test_core_and_item_fields_validated() -> void:
	var problems = ContentCatalog.validate({}, {}, [], {"x": {"name": "X"}}, {"y": {"desc": "Y"}})
	assert_true(problems.size() >= 2, "core/item tanpa field wajib dilaporkan")

func test_meta_upgrade_invalid_rejected() -> void:
	var bad := {"fortify": {"name": "F", "desc": "d", "effect": "base_hp_add", "base_cost": 2, "growth": 0.0, "max_level": 5, "value": 4}}
	var problems = ContentCatalog.validate({}, {}, [], {}, {}, {}, bad)
	assert_true(problems.size() >= 1, "growth invalid dilaporkan")