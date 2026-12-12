extends "res://tests/TestCase.gd"

const RunBuffs = preload("res://src/domain/effects/run_buffs.gd")

func test_overclock_boost_and_expire() -> void:
	var b = RunBuffs.new()
	assert_almost_eq(b.attack_speed(), 1.0, 0.0001, "tanpa buff = 1x")
	b.apply_overclock(1.5, 4.0)
	assert_almost_eq(b.attack_speed(), 1.5, 0.0001, "buff aktif")
	b.tick(3.0)
	assert_almost_eq(b.attack_speed(), 1.5, 0.0001, "masih aktif")
	b.tick(2.0)
	assert_almost_eq(b.attack_speed(), 1.0, 0.0001, "habis -> normal")