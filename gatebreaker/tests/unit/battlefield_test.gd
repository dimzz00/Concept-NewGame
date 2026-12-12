extends "res://tests/TestCase.gd"

const Battlefield = preload("res://src/domain/combat/battlefield.gd")

func test_add_and_list_in_lane() -> void:
	var field = Battlefield.new(3, 20)
	var dummy = RefCounted.new()
	field.add_combatant(1, dummy)
	assert_eq(field.combatants_in_lane(1).size(), 1, "lane 1 memuat 1 combatant")
	assert_eq(field.combatants_in_lane(0).size(), 0, "lane lain kosong")
	assert_eq(field.combatants_in_lane(1)[0], dummy, "objek yang sama")

func test_remove_combatant() -> void:
	var field = Battlefield.new(3, 20)
	var dummy = RefCounted.new()
	field.add_combatant(2, dummy)
	field.remove_combatant(dummy)
	assert_eq(field.combatants_in_lane(2).size(), 0, "lane kosong setelah dihapus")

func test_damage_base_and_destroyed() -> void:
	var field = Battlefield.new(3, 20)
	field.damage_base(20)
	assert_true(field.is_base_destroyed(), "base hancur saat HP 0")
	assert_eq(field.base_hp, 0, "HP tidak negatif")

func test_heal_base_clamped_to_max() -> void:
	var field = Battlefield.new(3, 20)
	field.damage_base(5)
	field.heal_base(1000)
	assert_eq(field.base_hp, 20, "heal base clamp ke max")
	assert_eq(field.base_hp_max, 20, "base_hp_max = nilai awal")

func test_barricade_blocks_and_expires() -> void:
	var field = Battlefield.new(3, 20)
	field.barricade(1, 2.0)
	assert_true(field.is_lane_blocked(1), "lane terblok")
	assert_false(field.is_lane_blocked(0), "lane lain bebas")
	field.tick_barricades(3.0)
	assert_false(field.is_lane_blocked(1), "blok habis")
