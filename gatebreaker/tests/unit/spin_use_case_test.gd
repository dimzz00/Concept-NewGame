extends "res://tests/TestCase.gd"

const RngSeeded = preload("res://src/core/rng_seeded.gd")
const Symbol = preload("res://src/domain/slot/symbol.gd")
const Slot = preload("res://src/domain/slot/slot.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const Balance = preload("res://src/infrastructure/balance.gd")
const SpinUseCase = preload("res://src/application/spin_use_case.gd")

func _setup(wallet: Dictionary) -> Dictionary:
	var symbols: Array = [
		Symbol.new("unit_grunt", "unit", 40.0, "common"),
		Symbol.new("void", "void", 60.0, "common"),
	]
	var slot = Slot.new(RngSeeded.new(3), symbols, 6)
	var bus = EventBus.new()
	var balance = Balance.new()
	return {"use": SpinUseCase.new(slot, bus, balance, wallet), "bus": bus}

func test_rejects_when_insufficient_credits() -> void:
	var wallet := {"credits": 0.0, "energy": 0.0}
	var setup := _setup(wallet)
	var result = setup["use"].spin()
	assert_false(result["ok"], "saldo kurang -> spin ditolak")
	assert_eq(wallet["credits"], 0.0, "saldo tidak berubah")

func test_deducts_cost_and_emits() -> void:
	var wallet := {"credits": 100.0, "energy": 0.0}
	var setup := _setup(wallet)
	var emitted: Array = [0]
	setup["bus"].subscribe("SlotSpun", func(_payload): emitted[0] += 1)
	var result = setup["use"].spin()
	assert_true(result["ok"], "spin berhasil")
	assert_eq(wallet["credits"], 90.0, "biaya dasar 10 terpotong")
	assert_eq(emitted[0], 1, "event SlotSpun dipancarkan")

func test_spin_free_no_cost() -> void:
	var wallet := {"credits": 0.0, "energy": 0.0}
	var setup := _setup(wallet)
	var r = setup["use"].spin_free()
	assert_true(r["ok"], "spin gratis berhasil walau saldo 0")
	assert_eq(wallet["credits"], 0.0, "tanpa potong kredit")
