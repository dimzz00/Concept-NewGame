extends RefCounted
## Membangun konteks run pemain (Battlefield + Slot + RunSession + Wallet + EventBus)
## dari katalog & balance. Murni (tanpa node) agar bisa diuji headless.

const SymbolPool = preload("res://src/application/symbol_pool.gd")
const RunBuilder = preload("res://src/application/run_builder.gd")

static func build(catalog, balance, stage_id: String, seed: int, bonuses: Dictionary = {}) -> Dictionary:
	var lanes := int(balance.get_number("run_lanes", 3))
	var base_hp := int(balance.get_number("run_base_hp", 100))
	var credits := int(balance.get_number("run_start_credits", 500))
	return RunBuilder.build(catalog, balance, stage_id, seed, base_hp, credits, lanes, bonuses)

## Pool simbol = SymbolPool bersama (unit + void + Core/Item ber-effect).
static func build_symbols(catalog, balance) -> Array:
	return SymbolPool.build(catalog, balance)
