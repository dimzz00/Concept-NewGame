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
const SymbolPool = preload("res://src/application/symbol_pool.gd")

static func build(catalog, balance, stage_id: String, seed: int) -> Dictionary:
	var lanes := int(balance.get_number("run_lanes", 3))
	var base_hp := int(balance.get_number("run_base_hp", 100))
	var credits := int(balance.get_number("run_start_credits", 500))
	var field = Battlefield.new(lanes, base_hp)
	var bus = EventBus.new()
	var wallet = Wallet.new(credits, int(balance.get_number("energy_start", 0)), int(balance.get_number("energy_cap_base", 10)))
	var slot = Slot.new(RngSeeded.new(seed), build_symbols(catalog, balance), int(balance.get_number("pity_spins", 6)))
	var session = RunSession.new(field, slot, catalog.stage(stage_id), bus, catalog.units(), catalog.enemies(), wallet, balance, catalog.cores(), catalog.items(), catalog.skills())
	return {
		"session": session,
		"field": field,
		"wallet": wallet,
		"bus": bus,
		"base_hp_max": base_hp,
		"unit_cap": RunSession.MAX_BOARD,
	}

## Pool simbol = SymbolPool bersama (unit + void + Core/Item ber-effect).
static func build_symbols(catalog, balance) -> Array:
	return SymbolPool.build(catalog, balance)
