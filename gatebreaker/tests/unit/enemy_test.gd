extends "res://tests/TestCase.gd"

const Enemy = preload("res://src/domain/combat/enemy.gd")
const Unit = preload("res://src/domain/combat/unit.gd")

func _goblin_stats() -> Dictionary:
	return {"hp": 40, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}

func test_move_decreases_x() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 10.0)
	enemy.move(1.0)
	assert_almost_eq(enemy.x, 9.0, 0.0001, "speed 1 x 1 dt -> 9.0")

func test_move_floors_at_zero() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 0.5)
	enemy.move(10.0)
	assert_eq(enemy.x, 0.0, "x tidak lewat di bawah 0")

func test_reached_base() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 0.0)
	assert_true(enemy.reached_base(), "x <= 0 berarti mencapai base")

func test_take_damage_and_death() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 5.0)
	enemy.take_damage(1000)
	assert_eq(enemy.hp, 0, "HP tidak negatif")
	assert_true(enemy.is_dead(), "HP 0 berarti mati")

func test_slow_reduces_speed_and_expires() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 10.0)
	enemy.apply_slow(50.0, 2.0)
	assert_almost_eq(enemy.effective_speed(), 0.5, 0.0001, "slow 50%")
	enemy.tick_status(3.0)
	assert_almost_eq(enemy.effective_speed(), 1.0, 0.0001, "habis -> normal")

func test_mark_bonus_and_expire() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 5.0)
	enemy.mark(2.0, 25.0)
	assert_almost_eq(enemy.mark_bonus(), 25.0, 0.0001, "tertandai")
	enemy.tick_status(3.0)
	assert_almost_eq(enemy.mark_bonus(), 0.0, 0.0001, "kadaluarsa")

func test_enemy_cooldown_ticks_and_ready() -> void:
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 5.0, 1.0)
	assert_true(enemy.ready(), "mulai siap (cooldown 0)")
	enemy.cooldown = 1.0
	enemy.tick(0.25)
	assert_false(enemy.ready(), "belum siap")
	enemy.tick(1.0)
	assert_true(enemy.ready(), "cooldown habis -> siap")

func test_enemy_attack_damages_unit_and_sets_cooldown() -> void:
	var unit = Unit.new("grunt", {"hp": 100, "atk": 1, "atk_speed": 1.0, "range": 1.0, "armor": 2}, 0, 1.0)
	var enemy = Enemy.new("goblin", _goblin_stats(), 0, 1.5, 2.0)  # atk 5, atk_speed 2
	var dealt = enemy.attack(unit)
	assert_eq(dealt, 3, "damage = atk 5 - armor 2")
	assert_eq(unit.hp, 97, "hp unit turun")
	assert_almost_eq(enemy.cooldown, 0.5, 0.0001, "cooldown = 1/atk_speed")