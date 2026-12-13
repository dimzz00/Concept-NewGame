extends "res://tests/TestCase.gd"

const Unit = preload("res://src/domain/combat/unit.gd")
const Enemy = preload("res://src/domain/combat/enemy.gd")

func _unit_stats(p_range: float = 3.0) -> Dictionary:
	return {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": p_range, "armor": 0}

func _make_enemy(p_x: float, p_lane: int = 0, p_flying: bool = false, p_hp: int = 40):
	return Enemy.new("goblin", {"hp": p_hp, "atk": 1, "armor": 0, "speed": 0.0, "is_flying": p_flying}, p_lane, p_x)

func test_can_target_in_range_same_lane() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	assert_true(unit.can_target(_make_enemy(4.0, 0)), "musuh di depan dalam range")

func test_cannot_target_out_of_range() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	assert_false(unit.can_target(_make_enemy(6.0, 0)), "di luar range")
	assert_false(unit.can_target(_make_enemy(4.0, 1)), "lane berbeda")

func test_range_boundary_is_inclusive() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	assert_true(unit.can_target(_make_enemy(5.0, 0)), "jarak == range dihitung masuk")

func test_ground_only_cannot_target_flying() -> void:
	var unit = Unit.new("riot", _unit_stats(1.0), 0, 2.0)
	assert_true(unit.is_ground_only, "range <= 1 = unit darat")
	assert_false(unit.can_target(_make_enemy(4.0, 0, true)), "unit darat tak bisa menarget terbang")

func test_attack_applies_damage_and_resets_cooldown() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	var enemy = _make_enemy(4.0, 0, false, 40)
	var dealt = unit.attack(enemy)
	assert_eq(dealt, 10, "damage = atk - armor")
	assert_eq(enemy.hp, 30, "HP musuh turun")
	assert_true(unit.cooldown > 0.0, "cooldown terisi setelah menyerang")

func test_select_target_breaks_ties_by_index() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	var first = _make_enemy(4.0, 0)
	var second = _make_enemy(4.0, 0)
	assert_eq(unit.select_target([first, second]), first, "seri -> indeks terendah")

func test_selects_nearest_by_x() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	var far = _make_enemy(4.5, 0)
	var near = _make_enemy(3.0, 0)
	assert_eq(unit.select_target([far, near]), near, "pilih musuh dengan x terkecil")

## Spec §9/§B3: anti-air adalah peran unit tertentu, bukan sekadar jangkauan panjang.
func test_long_range_unit_cannot_hit_air_by_default() -> void:
	var stats := {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 5.0, "armor": 0}
	var unit = Unit.new("sniper", stats, 0, 2.0)
	assert_false(unit.can_target(_make_enemy(4.0, 0, true)), "range panjang bukan berarti anti-air")

func test_anti_air_flag_allows_hitting_air() -> void:
	var stats := {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 5.0, "armor": 0, "can_hit_air": true}
	var unit = Unit.new("kestrel", stats, 0, 2.0)
	assert_true(unit.can_target(_make_enemy(4.0, 0, true)), "unit anti-air bisa menarget musuh terbang")

func test_take_damage_reduces_hp_and_floors_at_zero() -> void:
	var unit = Unit.new("grunt", _unit_stats(), 0, 2.0)
	unit.take_damage(30)
	assert_eq(unit.hp, 70, "hp turun 30")
	unit.take_damage(1000)
	assert_eq(unit.hp, 0, "hp tidak negatif")
	assert_true(unit.is_dead(), "hp 0 berarti tumbang")

func test_fresh_unit_is_alive() -> void:
	assert_false(Unit.new("grunt", _unit_stats(), 0, 2.0).is_dead(), "unit baru hidup")

func test_heal_clamped_to_hp_max() -> void:
	var u = Unit.new("grunt", _unit_stats(), 0, 1.0)
	u.take_damage(40)
	u.heal(1000)
	assert_eq(u.hp, 100, "heal clamp ke hp_max")

func test_shield_absorbs_before_hp() -> void:
	var u = Unit.new("grunt", _unit_stats(), 0, 1.0)
	u.add_shield(30)
	u.take_damage(50)
	assert_eq(u.shield, 0, "shield habis dulu")
	assert_eq(u.hp, 80, "sisa 20 ke hp")

func test_absorb_raises_hp_max() -> void:
	var u = Unit.new("grunt", _unit_stats(), 0, 1.0)
	u.absorb_unit()
	assert_eq(u.hp_max, 120, "hp_max +20%")
	var u2 = Unit.new("grunt", _unit_stats(), 0, 1.0)
	u2.absorb_unit(50.0)
	assert_eq(u2.hp_max, 180, "bonus 50% -> 1.8x")

func test_attack_speed_multiplier_shortens_cooldown() -> void:
	var u = Unit.new("grunt", {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 1.0, "armor": 0}, 0, 2.0)
	var e = Enemy.new("goblin", {"hp": 100, "atk": 1, "armor": 0, "speed": 0.0, "is_flying": false}, 0, 4.0)
	u.attack(e, 2.0)
	assert_almost_eq(u.cooldown, 0.5, 0.0001, "mult 2x -> cooldown 0.5")

func test_attack_uses_mark_bonus() -> void:
	var u = Unit.new("grunt", {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 1.0, "armor": 0}, 0, 1.0)
	var e = Enemy.new("goblin", {"hp": 100, "atk": 1, "armor": 0, "speed": 0.0, "is_flying": false}, 0, 2.0)
	e.mark(5.0, 50.0)
	assert_eq(u.attack(e), 15, "mark +50% -> 15")