extends RefCounted
## Pool simbol bersama (unit + void + Core/Item ber-`effect`) — satu sumber untuk
## game (SessionFactory) dan simulator (BalanceSimulator). Design §7.1.

const Symbol = preload("res://src/domain/slot/symbol.gd")

static func build(catalog, balance) -> Array:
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
	var core_weight: float = balance.get_number("run_weight_core", 10.0)
	var cores: Dictionary = catalog.cores()
	for id in cores:
		if cores[id].has("effect"):
			symbols.append(Symbol.new("core_" + str(id), "core", core_weight, "core"))
	var item_weight: float = balance.get_number("run_weight_item", 8.0)
	var items: Dictionary = catalog.items()
	for id in items:
		if items[id].has("effect"):
			symbols.append(Symbol.new("item_" + str(id), "item", item_weight, "item"))
	return symbols