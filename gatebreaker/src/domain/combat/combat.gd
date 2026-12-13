extends RefCounted
## Mesin tempur langkah tetap. Urutan resolusi tiap tick (mengikat):
## 1) naikkan elapsed, 2) spawn yang jatuh tempo, 3) unit tick + serang,
## 4) buang musuh mati + EnemyKilled, 5) musuh: cari blocker live -> serang bila
## dalam kontak (clamp) atau gerak, 6) buang unit tumbang + UnitDied,
## 7) cek base + EnemyReachedBase, 8) cek akhir (WaveLost / WaveWon sekali).

const Enemy = preload("res://src/domain/combat/enemy.gd")

var _battlefield
var _units: Array
var _wave
var _bus
var _enemies_data: Dictionary
var _lane_length: float
var _contact_distance: float
var _enemy_atk_speed: float
var _effects
var _buffs
var _elapsed: float = 0.0
var _won: bool = false
var _lost: bool = false
var _lost_emitted: bool = false
var _won_emitted: bool = false

func _init(battlefield, units: Array, wave, bus, enemies_data: Dictionary, lane_length: float = 10.0, contact_distance: float = 0.5, enemy_atk_speed: float = 1.0, effects = null, buffs = null) -> void:
	_battlefield = battlefield
	_units = units
	_wave = wave
	_bus = bus
	_enemies_data = enemies_data
	_lane_length = lane_length
	_contact_distance = contact_distance
	_enemy_atk_speed = enemy_atk_speed
	_effects = effects
	_buffs = buffs

func elapsed() -> float:
	return _elapsed

func is_won() -> bool:
	return _won

func is_lost() -> bool:
	return _lost

func step(dt: float) -> void:
	_elapsed += dt
	_battlefield.tick_barricades(dt)
	_spawn_due()
	_update_units(dt)
	_remove_dead_enemies()
	_update_enemies(dt)
	_remove_dead_units()
	_resolve_reached_base()
	_check_end()

func _spawn_due() -> void:
	for entry in _wave.spawn_due(_elapsed):
		var kind: String = str(entry.get("enemy_kind", ""))
		var stats: Dictionary = _enemies_data.get(kind, {})
		var lane: int = int(entry.get("lane", 0))
		_battlefield.add_combatant(lane, Enemy.new(kind, stats, lane, _lane_length, _enemy_atk_speed))

func _update_units(dt: float) -> void:
	for unit in _units:
		unit.tick(dt)
		if not unit.ready():
			continue
		var live: Array = []
		for enemy in _battlefield.combatants_in_lane(unit.lane):
			if not enemy.is_dead():
				live.append(enemy)
		var target = unit.select_target(live)
		if target != null:
			var speed_mult: float = _buffs.attack_speed() if _buffs != null else 1.0
			var atk_eff: int = int(round(float(unit.atk) * _damage_mult(unit)))
			var dealt: int = unit.attack(target, speed_mult, atk_eff)
			if _effects != null and _effects.lifesteal_pct > 0.0:
				unit.heal(int(round(float(dealt) * _effects.lifesteal_pct / 100.0)))
			if _effects != null and _effects.cryo_slow_pct > 0.0 and not target.is_dead():
				target.apply_slow(_effects.cryo_slow_pct, _effects.cryo_duration)
			if _effects != null and _effects.chain_pct > 0.0:
				_chain(unit, target, dealt)

## Swarm (per jumlah unit sejenis) & Command Link (per unit se-lane) — live per serangan.
func _damage_mult(unit) -> float:
	var mult := 1.0
	if _effects == null:
		return mult
	if _effects.swarm_pct > 0.0:
		var same := 0
		for u in _units:
			if u.kind == unit.kind and not u.is_dead():
				same += 1
		mult *= 1.0 + _effects.swarm_pct / 100.0 * float(maxi(0, same - 1))
	if _effects.command_link_pct > 0.0:
		var in_lane := 0
		for u in _units:
			if u.lane == unit.lane and not u.is_dead():
				in_lane += 1
		if in_lane >= 2:
			mult *= 1.0 + _effects.command_link_pct / 100.0
	return mult

## Chain: satu lompatan ke musuh terdekat (bukan target), tanpa rekursi/side-effect.
func _chain(unit, target, dealt: int) -> void:
	var best = null
	var best_d := INF
	for enemy in _battlefield.combatants_in_lane(unit.lane):
		if enemy == target or enemy.is_dead():
			continue
		var d: float = absf(enemy.x - target.x)
		if d < best_d:
			best_d = d
			best = enemy
	if best != null:
		best.take_damage(int(round(float(dealt) * _effects.chain_pct / 100.0)))

func _remove_dead_enemies() -> void:
	for lane in range(_battlefield.lane_count):
		for enemy in _battlefield.combatants_in_lane(lane).duplicate():
			if enemy.is_dead():
				_battlefield.remove_combatant(enemy)
				_bus.emit("EnemyKilled", {"enemy_kind": enemy.kind, "lane": lane})

## Tiap musuh: cari blocker terdepan (live, kandidat hp > 0), clamp bila akan
## menyentuh titik kontak lalu serang (bila cooldown siap), selain itu bergerak.
func _update_enemies(dt: float) -> void:
	for lane in range(_battlefield.lane_count):
		var blocked: bool = _battlefield.is_lane_blocked(lane)
		for enemy in _battlefield.combatants_in_lane(lane).duplicate():
			enemy.tick(dt)
			enemy.tick_status(dt)
			var blocker = _find_blocker(enemy)
			if blocker == null:
				if not blocked:
					enemy.move(dt)
				continue
			var contact_x: float = blocker.x + _contact_distance
			if enemy.x - enemy.effective_speed() * dt <= contact_x:
				enemy.x = contact_x
				if enemy.ready():
					enemy.attack(blocker)
			elif not blocked:
				enemy.move(dt)

## Unit hidup di lane sama, di depan/arah base musuh (unit.x <= enemy.x), yang
## boleh memblokir (terbang hanya diblok anti-air). Terdepan = x terbesar; seri -> indeks terendah.
func _find_blocker(enemy):
	var best = null
	var best_x := -INF
	for unit in _units:
		if unit.is_dead() or unit.lane != enemy.lane:
			continue
		if unit.x > enemy.x:
			continue
		if enemy.is_flying and unit.is_ground_only:
			continue
		if unit.x > best_x:
			best_x = unit.x
			best = unit
	return best

func _remove_dead_units() -> void:
	for unit in _units.duplicate():
		if unit.is_dead():
			_units.erase(unit)
			_bus.emit("UnitDied", {"unit_kind": unit.kind, "lane": unit.lane})
			if _effects != null and _effects.volatile_damage > 0:
				for enemy in _battlefield.combatants_in_lane(unit.lane):
					if not enemy.is_dead():
						enemy.take_damage(_effects.volatile_damage)

func _resolve_reached_base() -> void:
	for lane in range(_battlefield.lane_count):
		for enemy in _battlefield.combatants_in_lane(lane).duplicate():
			if enemy.reached_base():
				_battlefield.remove_combatant(enemy)
				_battlefield.damage_base(enemy.atk)
				_bus.emit("EnemyReachedBase", {"enemy_kind": enemy.kind, "lane": lane})

func _check_end() -> void:
	if _battlefield.is_base_destroyed():
		if not _lost_emitted:
			_lost = true
			_lost_emitted = true
			_bus.emit("WaveLost", {})
		return
	if _won or _lost:
		return
	if _wave.is_finished(_elapsed) and _enemy_count() == 0:
		_won = true
		if not _won_emitted:
			_won_emitted = true
			_bus.emit("WaveWon", {})

func _enemy_count() -> int:
	var count := 0
	for lane in range(_battlefield.lane_count):
		count += _battlefield.combatants_in_lane(lane).size()
	return count
