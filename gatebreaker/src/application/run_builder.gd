extends RefCounted
## Membangun konteks run (Battlefield + Slot + RunSession + Wallet + EventBus) dari
## katalog & balance. Satu sumber untuk game (SessionFactory) dan simulator. Murni.

const RngSeeded = preload("res://src/core/rng_seeded.gd")
const Slot = preload("res://src/domain/slot/slot.gd")
const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const Wallet = preload("res://src/application/wallet.gd")
const RunSession = preload("res://src/application/run_session.gd")
const SymbolPool = preload("res://src/application/symbol_pool.gd")

static func build(catalog, balance, stage_id: String, seed: int, base_hp: int, credits: int, lanes: int, bonuses: Dictionary = {}) -> Dictionary:
	var bh := base_hp + int(bonuses.get("base_hp_add", 0))
	var cr := credits + int(bonuses.get("start_credits_add", 0))
	var ecap := int(balance.get_number("energy_cap_base", 10)) + int(bonuses.get("energy_cap_add", 0))
	var field = Battlefield.new(lanes, bh)
	var bus = EventBus.new()
	var wallet = Wallet.new(cr, int(balance.get_number("energy_start", 0)), ecap)
	var slot = Slot.new(RngSeeded.new(seed), SymbolPool.build(catalog, balance), int(balance.get_number("pity_spins", 6)))
	var session = RunSession.new(field, slot, catalog.stage(stage_id), bus, catalog.units(), catalog.enemies(), wallet, balance, catalog.cores(), catalog.items(), catalog.skills())
	return {
		"session": session,
		"field": field,
		"wallet": wallet,
		"bus": bus,
		"base_hp_max": bh,
		"unit_cap": RunSession.MAX_BOARD,
	}