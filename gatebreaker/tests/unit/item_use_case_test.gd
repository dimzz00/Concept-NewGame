extends "res://tests/TestCase.gd"

const ItemUseCase = preload("res://src/application/item_use_case.gd")
const Wallet = preload("res://src/application/wallet.gd")
const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const Enemy = preload("res://src/domain/combat/enemy.gd")

const ITEMS := {
	"credit_chip": {"effect": "gain_credits", "value": 50},
	"energy_cell": {"effect": "gain_energy", "value": 5},
	"medkit": {"effect": "heal_base", "value": 50},
	"airstrike": {"effect": "damage_all", "value": 40},
	"noop": {"name": "x", "desc": "y"},
}

func test_credit_and_energy() -> void:
	var w = Wallet.new(0, 0)
	var f = Battlefield.new(3, 20)
	var uc = ItemUseCase.new(w, f, ITEMS)
	uc.use("credit_chip")
	uc.use("energy_cell")
	assert_eq(w.credits(), 50, "credits")
	assert_eq(w.energy(), 5, "energy")

func test_medkit_heals_base() -> void:
	var w = Wallet.new(0, 0)
	var f = Battlefield.new(3, 100)
	f.damage_base(30)  # hp 70
	ItemUseCase.new(w, f, ITEMS).use("medkit")
	assert_eq(f.base_hp, 100, "heal 50 dari 70, clamp ke max 100")

func test_airstrike_damages_all() -> void:
	var w = Wallet.new(0, 0)
	var f = Battlefield.new(3, 20)
	var e = Enemy.new("goblin", {"hp": 100, "atk": 1, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 5.0)
	f.add_combatant(0, e)
	ItemUseCase.new(w, f, ITEMS).use("airstrike")
	assert_eq(e.hp, 60, "airstrike 40 damage")

func test_no_effect_rejected() -> void:
	var uc = ItemUseCase.new(Wallet.new(0, 0), Battlefield.new(3, 20), ITEMS)
	assert_false(uc.use("noop")["ok"], "tanpa effect ditolak")