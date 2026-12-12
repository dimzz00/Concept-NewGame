extends RefCounted
## Simulator balancing headless: menjalankan satu stage dengan kebijakan sederhana
## (spin bila mampu & papan belum penuh, absorb pasangan sejenis, lalu step tempur).
## Semua angka gameplay dibaca dari balance.json (tanpa magic number).

const RngSeeded = preload("res://src/core/rng_seeded.gd")
const Symbol = preload("res://src/domain/slot/symbol.gd")
const Slot = preload("res://src/domain/slot/slot.gd")
const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const Wallet = preload("res://src/application/wallet.gd")
const RunSession = preload("res://src/application/run_session.gd")

var _catalog
var _balance

func _init(catalog, balance) -> void:
	_catalog = catalog
	_balance = balance

func simulate(seed: int, max_steps: int = 2000, base_hp_override: int = 0) -> Dictionary:
	var base_hp := base_hp_override if base_hp_override > 0 else int(_balance.get_number("sim_base_hp", 100))
	var start_credits := int(_balance.get_number("sim_start_credits", 500))
	var lanes := int(_balance.get_number("sim_lanes", 3))
	var cap := int(_balance.get_number("sim_board_cap", 6))
	var dt: float = _balance.get_number("sim_dt", 0.25)
	var rng = RngSeeded.new(seed)
	var slot = Slot.new(rng, _build_symbols(), int(_balance.get_number("pity_spins", 6)))
	var field = Battlefield.new(lanes, base_hp)
	var bus = EventBus.new()
	var wallet = Wallet.new(start_credits, 0)
	var session = RunSession.new(field, slot, _catalog.stage("stage_1"), bus, _catalog.units(), _catalog.enemies(), wallet, _balance)
	var spin_cost := int(_balance.get_number("spin_cost_base", 10))
	var steps := 0
	while not session.is_won() and not session.is_lost() and steps < max_steps:
		if session.units().size() < cap and wallet.credits() >= spin_cost:
			session.spin()
		_try_absorb(session)
		session.step(dt)
		steps += 1
	return {"won": session.is_won(), "wave": session.current_wave(), "credits": wallet.credits()}

func run_batch(count: int, base_seed: int) -> Dictionary:
	if count <= 0:
		return {"runs": 0, "wins": 0, "win_rate": 0.0, "avg_wave": 0.0}
	var wins := 0
	var total_wave := 0
	for i in range(count):
		var result = simulate(base_seed + i)
		if result["won"]:
			wins += 1
		total_wave += int(result["wave"])
	return {
		"runs": count,
		"wins": wins,
		"win_rate": float(wins) / float(count),
		"avg_wave": float(total_wave) / float(count),
	}

func _try_absorb(session) -> void:
	var units: Array = session.units()
	for i in range(units.size()):
		for j in range(units.size()):
			if i == j:
				continue
			if units[i].kind == units[j].kind:
				if session.absorb(units[i], units[j])["ok"]:
					return

## Pool simbol mencakup SELURUH roster, dibobot menurut rarity (spec §3.4).
func _build_symbols() -> Array:
	var symbols: Array = []
	var units: Dictionary = _catalog.units()
	var weights := {
		"common": _balance.get_number("sim_weight_common", 60.0),
		"rare": _balance.get_number("sim_weight_rare", 28.0),
		"epic": _balance.get_number("sim_weight_epic", 10.0),
		"prism": _balance.get_number("sim_weight_prism", 2.0),
	}
	for id in units:
		var rarity := str(units[id].get("rarity", "common"))
		symbols.append(Symbol.new("unit_" + str(id), "unit", float(weights.get(rarity, 10.0)), rarity))
	symbols.append(Symbol.new("void", "void", _balance.get_number("sim_weight_void", 40.0), "common"))
	return symbols
