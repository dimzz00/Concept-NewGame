extends RefCounted
## Membangun konteks run pemain (Battlefield + Slot + RunSession + Wallet + EventBus)
## dari katalog & balance. Murni (tanpa node) agar bisa diuji headless.

const RngSeeded = preload("res://src/core/rng_seeded.gd")
const Symbol = preload("res://src/domain/slot/symbol.gd")
const Slot = preload("res://src/domain/slot/slot.gd")
const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const Wallet = preload("res://src/application/wallet.gd")
const RunSession = preload("res://src/application/run_session.gd")

static func build(catalog, balance, stage_id: String, seed: int) -> Dictionary:
	var lanes := int(balance.get_number("run_lanes", 3))
	var base_hp := int(balance.get_number("run_base_hp", 100))
	var credits := int(balance.get_number("run_start_credits", 500))
	var field = Battlefield.new(lanes, base_hp)
	var bus = EventBus.new()
	var wallet = Wallet.new(credits, 0)
	var slot = Slot.new(RngSeeded.new(seed), _build_symbols(catalog, balance), int(balance.get_number("pity_spins", 6)))
	var session = RunSession.new(field, slot, catalog.stage(stage_id), bus, catalog.units(), catalog.enemies(), wallet, balance)
	return {
		"session": session,
		"field": field,
		"wallet": wallet,
		"bus": bus,
		"base_hp_max": base_hp,
		"unit_cap": RunSession.MAX_BOARD,
	}

## Pool simbol = seluruh roster berbobot rarity + void (spec §3.4; pola BalanceSimulator).
static func _build_symbols(catalog, balance) -> Array:
	var symbols: Array = []
	var weights := {
		"common": balance.get_number("run_weight_common", 60.0),
		"rare": balance.get_number("run_weight_rare", 28.0),
		"epic": balance.get_number("run_weight_epic", 10.0),
		"prism": balance.get_number("run_weight_prism", 2.0),
	}
	var units: Dictionary = catalog.units()
	for id in units:
		var rarity := str(units[id].get("rarity", "common"))
		symbols.append(Symbol.new("unit_" + str(id), "unit", float(weights.get(rarity, 10.0)), rarity))
	symbols.append(Symbol.new("void", "void", balance.get_number("run_weight_void", 40.0), "common"))
	return symbols
