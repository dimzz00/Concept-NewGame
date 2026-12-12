extends "res://tests/TestCase.gd"

const EventBus = preload("res://src/core/event_bus.gd")
const SummonService = preload("res://src/application/summon_service.gd")
const DataLoader = preload("res://src/infrastructure/data_loader.gd")

func _units_data() -> Dictionary:
	return {
		"grunt": {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 2.0, "armor": 0},
		"sniper": {"hp": 70, "atk": 40, "atk_speed": 0.5, "range": 8.0, "armor": 0},
	}

func test_summon_appends_and_emits() -> void:
	var units: Array = []
	var bus = EventBus.new()
	var count: Array = [0]
	bus.subscribe("UnitSummoned", func(_p): count[0] += 1)
	var service = SummonService.new(units, _units_data(), bus)
	var unit = service.summon("grunt", 0, 1.0)
	assert_eq(units.size(), 1, "unit ditambahkan ke array")
	assert_eq(units[0], unit, "objek yang dikembalikan sama")
	assert_eq(unit.kind, "grunt", "jenis sesuai")
	assert_eq(count[0], 1, "event UnitSummoned sekali")

func test_unknown_kind_falls_back() -> void:
	var units: Array = []
	var bus = EventBus.new()
	var service = SummonService.new(units, _units_data(), bus)
	var unit = service.summon("tidak_ada", 1, 1.0)
	assert_eq(units.size(), 1, "tetap membuat satu unit")
	assert_true(unit != null, "fallback tidak crash")
	assert_eq(unit.hp, 100, "memakai stats unit pertama (grunt hp 100)")

## units.json asli berbentuk {"units":[{id,...}]}; harus dinormalisasi ke kunci id.
func test_real_units_json_is_normalized_and_usable() -> void:
	var loaded = DataLoader.load_json("res://data/units.json")
	assert_true(loaded["ok"], "units.json terbaca")
	var by_id = DataLoader.units_by_id(loaded["value"])
	assert_true(by_id.has("grunt"), "dinormalisasi ke kunci id")
	assert_true(typeof(by_id["grunt"]) == TYPE_DICTIONARY, "nilainya dict stats")
	var units: Array = []
	var bus = EventBus.new()
	var service = SummonService.new(units, by_id, bus)
	service.summon("grunt", 0, 1.0)
	assert_eq(units.size(), 1, "summon dari data asli berhasil")