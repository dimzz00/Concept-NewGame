extends "res://tests/TestCase.gd"

const RunEffects = preload("res://src/domain/effects/run_effects.gd")

const CORES := {
	"overclock": {"effect": "attack_speed_pct", "value": 10},
	"vampiric": {"effect": "lifesteal_pct", "value": 8},
	"aegis_grid": {"effect": "wave_shield", "value": 20},
	"absorb_matrix": {"effect": "absorb_bonus_pct", "value": 25},
}

func test_empty() -> void:
	var e = RunEffects.new([], {})
	assert_almost_eq(e.attack_speed_mult, 1.0, 0.0001, "tanpa core = 1x")
	assert_eq(e.wave_shield, 0, "tanpa shield")

func test_stack_and_kinds() -> void:
	var e = RunEffects.new(["overclock", "overclock", "vampiric", "aegis_grid", "absorb_matrix"], CORES)
	assert_almost_eq(e.attack_speed_mult, 1.2, 0.0001, "stack attack speed")
	assert_almost_eq(e.lifesteal_pct, 8.0, 0.0001, "lifesteal")
	assert_eq(e.wave_shield, 20, "shield")
	assert_almost_eq(e.absorb_bonus_pct, 25.0, 0.0001, "absorb bonus")

func test_recompute_resets() -> void:
	var e = RunEffects.new(["overclock"], CORES)
	e.recompute([], CORES)
	assert_almost_eq(e.attack_speed_mult, 1.0, 0.0001, "recompute kosong")

func test_new_core_fields() -> void:
	var cores := {
		"volatile": {"effect": "volatile_damage", "value": 10},
		"cryo": {"effect": "cryo_slow_pct", "value": 40, "duration": 2.0},
		"chain": {"effect": "chain_pct", "value": 50},
		"swarm": {"effect": "swarm_pct", "value": 10},
		"command_link": {"effect": "command_link_pct", "value": 15},
		"jackpot": {"effect": "jackpot_pct", "value": 25},
	}
	var e = RunEffects.new(["volatile", "cryo", "chain", "swarm", "command_link", "jackpot"], cores)
	assert_eq(e.volatile_damage, 10, "volatile")
	assert_almost_eq(e.cryo_slow_pct, 40.0, 0.0001, "cryo pct")
	assert_almost_eq(e.cryo_duration, 2.0, 0.0001, "cryo dur")
	assert_almost_eq(e.chain_pct, 50.0, 0.0001, "chain")
	assert_almost_eq(e.swarm_pct, 10.0, 0.0001, "swarm")
	assert_almost_eq(e.command_link_pct, 15.0, 0.0001, "cmd")
	assert_almost_eq(e.jackpot_pct, 25.0, 0.0001, "jackpot")