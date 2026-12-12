extends "res://tests/TestCase.gd"

const Unit = preload("res://src/domain/combat/unit.gd")

func _stats() -> Dictionary:
	return {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 2.0, "armor": 0}

func test_starts_at_star_one() -> void:
	var unit = Unit.new("grunt", _stats(), 0, 1.0)
	assert_eq(unit.stars, 1, "bintang awal 1")
	assert_eq(unit.absorbed, 0, "belum menyerap")

func test_absorb_increments_star_and_stats() -> void:
	var unit = Unit.new("grunt", _stats(), 0, 1.0)
	assert_true(unit.absorb_unit(), "absorb berhasil")
	assert_eq(unit.stars, 2, "bintang naik")
	assert_eq(unit.absorbed, 1, "hitungan absorb naik")
	assert_true(unit.atk > 10, "atk naik")
	assert_true(unit.hp > 100, "hp naik")

func test_absorb_capped_at_max() -> void:
	var unit = Unit.new("grunt", _stats(), 0, 1.0)
	for _i in range(Unit.MAX_STARS - 1):
		unit.absorb_unit()
	assert_eq(unit.stars, Unit.MAX_STARS, "mencapai cap")
	assert_false(unit.absorb_unit(), "di cap tidak bisa naik lagi")
	assert_eq(unit.stars, Unit.MAX_STARS, "bintang tetap di cap")