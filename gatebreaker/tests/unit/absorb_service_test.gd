extends "res://tests/TestCase.gd"

const EventBus = preload("res://src/core/event_bus.gd")
const Unit = preload("res://src/domain/combat/unit.gd")
const AbsorbService = preload("res://src/application/absorb_service.gd")

func _make_unit(kind: String):
	return Unit.new(kind, {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 2.0, "armor": 0}, 0, 1.0)

func test_absorb_removes_source_and_emits() -> void:
	var source = _make_unit("grunt")
	var target = _make_unit("grunt")
	var units: Array = [source, target]
	var bus = EventBus.new()
	var count: Array = [0]
	bus.subscribe("UnitAbsorbed", func(_p): count[0] += 1)
	var service = AbsorbService.new(units, bus)
	var result = service.absorb(source, target)
	assert_true(result["ok"], "absorb berhasil")
	assert_eq(units.size(), 1, "sumber dihapus")
	assert_eq(units[0], target, "target tersisa")
	assert_eq(target.stars, 2, "target naik bintang")
	assert_eq(count[0], 1, "event UnitAbsorbed sekali")

func test_reject_same_unit() -> void:
	var unit = _make_unit("grunt")
	var units: Array = [unit]
	var bus = EventBus.new()
	var service = AbsorbService.new(units, bus)
	var result = service.absorb(unit, unit)
	assert_false(result["ok"], "sumber == target ditolak")
	assert_eq(units.size(), 1, "tak ada yang berubah")

func test_reject_absent_unit() -> void:
	var member = _make_unit("grunt")
	var outsider = _make_unit("grunt")
	var units: Array = [member]
	var bus = EventBus.new()
	var service = AbsorbService.new(units, bus)
	var result = service.absorb(outsider, member)
	assert_false(result["ok"], "unit di luar daftar ditolak")
	assert_eq(units.size(), 1, "tak ada yang berubah")

func test_reject_at_cap() -> void:
	var source = _make_unit("grunt")
	var target = _make_unit("grunt")
	for _i in range(Unit.MAX_STARS - 1):
		target.absorb_unit()
	var units: Array = [source, target]
	var bus = EventBus.new()
	var service = AbsorbService.new(units, bus)
	var result = service.absorb(source, target)
	assert_false(result["ok"], "target di cap ditolak")
	assert_eq(units.size(), 2, "sumber tetap ada")