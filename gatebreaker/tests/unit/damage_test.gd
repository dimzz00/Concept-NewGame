extends "res://tests/TestCase.gd"

const Damage = preload("res://src/domain/combat/damage.gd")

func test_subtracts_armor() -> void:
	assert_eq(Damage.compute(10, 3), 7, "10 serang - 3 armor = 7")

func test_floor_one() -> void:
	assert_eq(Damage.compute(5, 9), 1, "damage minimal 1, tidak 0/negatif")

func test_negative_armor_increases() -> void:
	assert_eq(Damage.compute(10, -2), 12, "armor negatif menambah damage")

func test_mark_bonus_applied() -> void:
	assert_eq(Damage.compute(10, 0, 50.0), 15, "10*(1.5) = 15")
