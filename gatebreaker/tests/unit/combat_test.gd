extends "res://tests/TestCase.gd"

const Battlefield = preload("res://src/domain/combat/battlefield.gd")
const Unit = preload("res://src/domain/combat/unit.gd")
const Enemy = preload("res://src/domain/combat/enemy.gd")
const Wave = preload("res://src/domain/combat/wave.gd")
const EventBus = preload("res://src/core/event_bus.gd")
const Combat = preload("res://src/domain/combat/combat.gd")

const ENEMIES := {
	"goblin": {"hp": 40, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false},
	"wyvern": {"hp": 30, "atk": 6, "armor": 0, "speed": 1.6, "is_flying": true},
	"orc": {"hp": 120, "atk": 12, "armor": 3, "speed": 0.6, "is_flying": false},
	"tank": {"hp": 100000, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false},
}

func _unit(x: float, atk: int, unit_range: float, lane: int = 0):
	return Unit.new("grunt", {"hp": 100, "atk": atk, "atk_speed": 10.0, "range": unit_range, "armor": 0}, lane, x)

func _setup(units: Array, entries: Array, base_hp: int = 20) -> Dictionary:
	var field = Battlefield.new(3, base_hp)
	var bus = EventBus.new()
	var wave = Wave.new(entries)
	var combat = Combat.new(field, units, wave, bus, ENEMIES)
	return {"combat": combat, "field": field, "bus": bus}

func test_step_spawns_due_enemies() -> void:
	var s := _setup([], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}])
	s["combat"].step(0.1)
	assert_eq(s["field"].combatants_in_lane(0).size(), 1, "musuh jatuh tempo muncul")

func test_step_moves_enemies() -> void:
	var s := _setup([], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}])
	s["combat"].step(0.1)
	var before: float = s["field"].combatants_in_lane(0)[0].x
	s["combat"].step(1.0)
	var after: float = s["field"].combatants_in_lane(0)[0].x
	assert_true(after < before, "musuh bergerak mendekati base")

func test_unit_kills_enemy_and_emits() -> void:
	var killed: Array = [0]
	var s := _setup([_unit(1.0, 100, 10.0)], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}])
	s["bus"].subscribe("EnemyKilled", func(_p): killed[0] += 1)
	s["combat"].step(0.1)
	assert_eq(killed[0], 1, "EnemyKilled sekali")
	assert_eq(s["field"].combatants_in_lane(0).size(), 0, "musuh lenyap")

func test_dead_enemy_not_hit_twice() -> void:
	var killed: Array = [0]
	var s := _setup([_unit(1.0, 100, 10.0), _unit(1.0, 100, 10.0)], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}])
	s["bus"].subscribe("EnemyKilled", func(_p): killed[0] += 1)
	s["combat"].step(0.1)
	assert_eq(killed[0], 1, "tidak ada kill ganda pada musuh yang sama")

func test_enemy_reaching_base_damages_and_emits() -> void:
	var reached: Array = [0]
	var s := _setup([], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}], 20)
	s["bus"].subscribe("EnemyReachedBase", func(_p): reached[0] += 1)
	for _i in range(15):
		s["combat"].step(1.0)
	assert_eq(reached[0], 1, "satu musuh mencapai base sekali")
	assert_eq(s["field"].base_hp, 15, "base berkurang 5")
	assert_eq(s["field"].combatants_in_lane(0).size(), 0, "musuh dihapus setelah mencapai base")

func test_lost_emitted_once() -> void:
	var lost: Array = [0]
	var s := _setup([], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}], 5)
	s["bus"].subscribe("WaveLost", func(_p): lost[0] += 1)
	for _i in range(25):
		s["combat"].step(1.0)
	assert_true(s["combat"].is_lost(), "base hancur -> kalah")
	assert_eq(lost[0], 1, "RunLost tepat sekali")

func test_won_when_wave_finished_and_clear() -> void:
	var won: Array = [0]
	var s := _setup([_unit(1.0, 100, 10.0)], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}])
	s["bus"].subscribe("WaveWon", func(_p): won[0] += 1)
	s["combat"].step(0.1)
	assert_true(s["combat"].is_won(), "menang setelah wave bersih")
	assert_eq(won[0], 1, "RunWon sekali")

func test_flying_enemy_passes_ground_units() -> void:
	var killed: Array = [0]
	var s := _setup([_unit(2.0, 100, 1.0)], [{"time": 0.0, "lane": 0, "enemy_kind": "wyvern"}], 20)
	s["bus"].subscribe("EnemyKilled", func(_p): killed[0] += 1)
	for _i in range(20):
		s["combat"].step(1.0)
	assert_eq(killed[0], 0, "unit darat tidak bisa membunuh musuh terbang")
	assert_true(s["field"].base_hp < 20, "wyvern lolos dan mencapai base")

## Focus #7: musuh yang bisa dibunuh sekaligus "mencapai base" pada tick yang sama
## harus mati dulu (EnemyKilled), BUKAN merusak base. Unit di x<0 membuat musuh di
## x=0.0 sekaligus berada dalam jangkauan (x > unit.x) — satu-satunya konfigurasi
## yang memicu dua kondisi tersebut bersamaan.
func test_kill_takes_priority_over_reaching_base_same_tick() -> void:
	var killed: Array = [0]
	var reached: Array = [0]
	var s := _setup([_unit(-1.0, 100, 1.0)], [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}], 20)
	s["combat"].step(0.0)
	var enemy = s["field"].combatants_in_lane(0)[0]
	enemy.x = 0.0
	s["bus"].subscribe("EnemyKilled", func(_p): killed[0] += 1)
	s["bus"].subscribe("EnemyReachedBase", func(_p): reached[0] += 1)
	s["combat"].step(1.0)
	assert_eq(killed[0], 1, "musuh mati lebih dulu")
	assert_eq(reached[0], 0, "musuh yang mati tidak boleh merusak base")
	assert_eq(s["field"].base_hp, 20, "base utuh")

func test_ground_enemy_stops_at_blocker_without_reaching_base() -> void:
	var blocker = Unit.new("grunt", {"hp": 100000, "atk": 1, "atk_speed": 1.0, "range": 1.0, "armor": 0}, 0, 1.0)
	var s := _setup([blocker], [{"time": 0.0, "lane": 0, "enemy_kind": "tank"}], 100)
	for _i in range(30):
		s["combat"].step(1.0)
	var enemies = s["field"].combatants_in_lane(0)
	assert_eq(enemies.size(), 1, "musuh tak lolos")
	assert_true(enemies[0].x > blocker.x, "musuh berhenti di depan blocker")
	assert_true(enemies[0].hp < 100000, "musuh yang diblokir terkena tembakan balik unit")
	assert_eq(s["field"].base_hp, 100, "base utuh saat diblokir")

func test_enemy_clamped_never_passes_blocker_with_large_dt() -> void:
	var blocker = Unit.new("grunt", {"hp": 100000, "atk": 1, "atk_speed": 0.1, "range": 1.0, "armor": 0}, 0, 1.0)
	var s := _setup([blocker], [{"time": 0.0, "lane": 0, "enemy_kind": "tank"}], 100)
	for _i in range(30):
		s["combat"].step(1.0)  # speed 1.0 * dt 1.0 > contact_distance 0.5
	var e = s["field"].combatants_in_lane(0)[0]
	assert_true(e.x >= blocker.x + 0.5 - 0.0001, "tidak pernah lewat blocker")
	assert_eq(s["field"].base_hp, 100, "base utuh")

func test_enemy_kills_blocker_then_advances() -> void:
	var died: Array = [0]
	var blocker = Unit.new("grunt", {"hp": 3, "atk": 0, "atk_speed": 0.0, "range": 1.0, "armor": 0}, 0, 1.0)
	var units: Array = [blocker]
	var s := _setup(units, [{"time": 0.0, "lane": 0, "enemy_kind": "goblin"}], 100)
	s["bus"].subscribe("UnitDied", func(_p): died[0] += 1)
	for _i in range(40):
		s["combat"].step(1.0)
	assert_eq(died[0], 1, "unit tumbang sekali")
	assert_true(units.is_empty(), "unit dibuang dari _units")
	assert_true(s["field"].base_hp < 100, "setelah blocker tumbang, musuh lolos ke base")

func test_anti_air_unit_blocks_flying_enemy() -> void:
	var aa = Unit.new("kestrel", {"hp": 100000, "atk": 0, "atk_speed": 0.0, "range": 1.0, "armor": 0, "can_hit_air": true}, 0, 1.0)
	var s := _setup([aa], [{"time": 0.0, "lane": 0, "enemy_kind": "wyvern"}], 100)
	for _i in range(30):
		s["combat"].step(1.0)
	assert_eq(s["field"].base_hp, 100, "wyvern diblok unit anti-air")

func test_lifesteal_heals_unit() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["vampiric"], {"vampiric": {"effect": "lifesteal_pct", "value": 50}})
	var u = Unit.new("grunt", {"hp": 100, "atk": 40, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	u.take_damage(50)  # hp 50
	var field = Battlefield.new(3, 100)
	var combat = Combat.new(field, [u], Wave.new([{"time": 0.0, "lane": 0, "enemy_kind": "tank"}]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, eff)
	combat.step(0.1)
	assert_true(u.hp > 50, "lifesteal menyembuhkan")

func test_barricade_stops_enemy_movement() -> void:
	var s := _setup([], [{"time": 0.0, "lane": 0, "enemy_kind": "tank"}], 100)
	s["field"].barricade(0, 5.0)
	s["combat"].step(0.001)
	var x0: float = s["field"].combatants_in_lane(0)[0].x
	s["combat"].step(1.0)
	var x1: float = s["field"].combatants_in_lane(0)[0].x
	assert_almost_eq(x1, x0, 0.0001, "musuh berhenti saat lane terblok")

func test_barricade_stops_flying_enemy() -> void:
	var s := _setup([], [{"time": 0.0, "lane": 0, "enemy_kind": "wyvern"}], 100)
	s["field"].barricade(0, 5.0)
	s["combat"].step(0.001)
	var x0: float = s["field"].combatants_in_lane(0)[0].x
	s["combat"].step(1.0)
	var x1: float = s["field"].combatants_in_lane(0)[0].x
	assert_almost_eq(x1, x0, 0.0001, "musuh terbang pun berhenti saat lane terblok")

func test_buff_speeds_up_attacks() -> void:
	var RunBuffs = preload("res://src/domain/effects/run_buffs.gd")
	var buffs = RunBuffs.new()
	buffs.apply_overclock(2.0, 5.0)
	var u = Unit.new("grunt", {"hp": 100, "atk": 10, "atk_speed": 1.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var field = Battlefield.new(3, 100)
	var combat = Combat.new(field, [u], Wave.new([{"time": 0.0, "lane": 0, "enemy_kind": "tank"}]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, null, buffs)
	combat.step(0.1)
	assert_almost_eq(u.cooldown, 0.5, 0.0001, "cooldown terpangkas buff 2x")

func test_cryo_slows_target() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["cryo"], {"cryo": {"effect": "cryo_slow_pct", "value": 50, "duration": 2.0}})
	var u = Unit.new("grunt", {"hp": 100, "atk": 10, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var field = Battlefield.new(3, 100)
	var combat = Combat.new(field, [u], Wave.new([{"time": 0.0, "lane": 0, "enemy_kind": "tank"}]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, eff)
	combat.step(0.1)
	assert_true(field.combatants_in_lane(0)[0].effective_speed() < 1.0, "musuh diperlambat")

func test_volatile_damages_lane_on_unit_death() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["volatile"], {"volatile": {"effect": "volatile_damage", "value": 30}})
	var weak = Unit.new("grunt", {"hp": 1, "atk": 0, "atk_speed": 0.0, "range": 1.0, "armor": 0}, 0, 1.0)
	var units: Array = [weak]
	var field = Battlefield.new(3, 100)
	var e = Enemy.new("goblin", {"hp": 100, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 2.0)
	field.add_combatant(0, e)
	var combat = Combat.new(field, units, Wave.new([]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, eff)
	weak.take_damage(100)
	combat.step(0.1)
	assert_true(e.hp < 100, "volatile melukai musuh se-lane")

func test_slowed_enemy_delayed_contact() -> void:
	var blocker = Unit.new("grunt", {"hp": 100000, "atk": 0, "atk_speed": 0.0, "range": 1.0, "armor": 0}, 0, 1.0)
	var s := _setup([blocker], [{"time": 0.0, "lane": 0, "enemy_kind": "tank"}], 100)
	s["combat"].step(0.001)
	var e = s["field"].combatants_in_lane(0)[0]
	e.x = blocker.x + 0.6
	e.apply_slow(100.0, 10.0)
	s["combat"].step(1.0)
	assert_almost_eq(e.x, blocker.x + 0.6, 0.0001, "slow menunda kontak")

func test_chain_hits_other_enemy() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["chain"], {"chain": {"effect": "chain_pct", "value": 100}})
	var u = Unit.new("grunt", {"hp": 100, "atk": 10, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var field = Battlefield.new(3, 100)
	var e1 = Enemy.new("tank", {"hp": 100000, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 5.0)
	var e2 = Enemy.new("tank", {"hp": 100000, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 8.0)
	field.add_combatant(0, e1)
	field.add_combatant(0, e2)
	var combat = Combat.new(field, [u], Wave.new([]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, eff)
	combat.step(0.1)
	assert_true(e2.hp < 100000, "chain melukai musuh lain")

func test_swarm_scales_with_same_kind() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["swarm"], {"swarm": {"effect": "swarm_pct", "value": 100}})
	var u1 = Unit.new("grunt", {"hp": 1000, "atk": 10, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var u2 = Unit.new("grunt", {"hp": 1000, "atk": 10, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var field = Battlefield.new(3, 100)
	var e = Enemy.new("tank", {"hp": 100000, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 5.0)
	field.add_combatant(0, e)
	var combat = Combat.new(field, [u1, u2], Wave.new([]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, eff)
	combat.step(0.1)
	assert_eq(e.hp, 100000 - 40, "swarm +100%/extra: 2 unit x20")

func test_command_link_buffs_lane() -> void:
	var RunEffects = preload("res://src/domain/effects/run_effects.gd")
	var eff = RunEffects.new(["command_link"], {"command_link": {"effect": "command_link_pct", "value": 100}})
	var u1 = Unit.new("grunt", {"hp": 1000, "atk": 10, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var u2 = Unit.new("sniper", {"hp": 1000, "atk": 10, "atk_speed": 10.0, "range": 10.0, "armor": 0}, 0, 1.0)
	var field = Battlefield.new(3, 100)
	var e = Enemy.new("tank", {"hp": 100000, "atk": 5, "armor": 0, "speed": 1.0, "is_flying": false}, 0, 5.0)
	field.add_combatant(0, e)
	var combat = Combat.new(field, [u1, u2], Wave.new([]), EventBus.new(), ENEMIES, 10.0, 0.5, 1.0, eff)
	combat.step(0.1)
	assert_eq(e.hp, 100000 - 40, "command link +100%: 2 unit x20")