extends "res://tests/TestCase.gd"

const SkillUseCase = preload("res://src/application/skill_use_case.gd")
const RunBuffs = preload("res://src/domain/effects/run_buffs.gd")
const Wallet = preload("res://src/application/wallet.gd")
const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const Enemy = preload("res://src/domain/combat/enemy.gd")

const SKILLS := {
	"airstrike": {"effect": "damage_all", "value": 40, "energy_cost": 3, "credit_cost": 0, "cooldown": 8.0},
	"overclock": {"effect": "temp_attack_speed", "value": 50, "energy_cost": 2, "credit_cost": 0, "cooldown": 10.0, "duration": 4.0},
	"barricade": {"effect": "barricade", "value": 5, "energy_cost": 0, "credit_cost": 20, "cooldown": 12.0},
}

func test_cost_and_cooldown() -> void:
	var w = Wallet.new(100, 10, 100)
	var f = Battlefield.new(3, 100)
	var uc = SkillUseCase.new(w, f, RunBuffs.new(), SKILLS)
	assert_true(uc.use("airstrike")["ok"], "pakai airstrike")
	assert_eq(w.energy(), 7, "energy terpotong 3")
	assert_false(uc.use("airstrike")["ok"], "cooldown menolak")
	uc.tick(99.0)
	assert_true(uc.can_use("airstrike"), "cooldown habis")

func test_overclock_buff_and_barricade() -> void:
	var w = Wallet.new(100, 10, 100)
	var f = Battlefield.new(3, 100)
	var buffs = RunBuffs.new()
	var uc = SkillUseCase.new(w, f, buffs, SKILLS)
	uc.use("overclock")
	assert_almost_eq(buffs.attack_speed(), 1.5, 0.0001, "buff 1.5x")
	uc.use("barricade")
	assert_eq(w.credits(), 80, "barricade potong kredit")
	assert_true(f.is_lane_blocked(0), "lane terblok")

func test_airstrike_damages_all() -> void:
	var w = Wallet.new(100, 10, 100)
	var f = Battlefield.new(3, 100)
	var e = Enemy.new("goblin", {"hp": 100, "atk": 1, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 5.0)
	f.add_combatant(0, e)
	SkillUseCase.new(w, f, RunBuffs.new(), SKILLS).use("airstrike")
	assert_eq(e.hp, 60, "airstrike 40")

func test_insufficient_energy_rejected() -> void:
	var w = Wallet.new(100, 0, 100)
	var uc = SkillUseCase.new(w, Battlefield.new(3, 100), RunBuffs.new(), SKILLS)
	assert_false(uc.use("airstrike")["ok"], "energy kurang -> ditolak")