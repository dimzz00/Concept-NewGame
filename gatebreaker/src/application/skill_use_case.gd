extends RefCounted
## Menjalankan satu skill aktif (design §7.3): cek biaya & cooldown, potong biaya,
## terapkan efek, lalu set cooldown. Efek data-driven via `effect`.

const Damage = preload("res://src/domain/combat/damage.gd")

var _wallet
var _field
var _buffs
var _skills_data: Dictionary
var _on_free_spin: Callable
var _cooldowns: Dictionary = {}

func _init(wallet, field, buffs, skills_data: Dictionary, on_free_spin: Callable = Callable()) -> void:
	_wallet = wallet
	_field = field
	_buffs = buffs
	_skills_data = skills_data
	_on_free_spin = on_free_spin

func tick(dt: float) -> void:
	for id in _cooldowns.keys():
		_cooldowns[id] = maxf(0.0, float(_cooldowns[id]) - dt)

func cooldown(id: String) -> float:
	return float(_cooldowns.get(id, 0.0))

func can_use(id: String) -> bool:
	if not _skills_data.has(id):
		return false
	if float(_cooldowns.get(id, 0.0)) > 0.0:
		return false
	var s: Dictionary = _skills_data[id]
	return _wallet.can_afford(int(s.get("credit_cost", 0)), int(s.get("energy_cost", 0)))

func use(id: String) -> Dictionary:
	if not can_use(id):
		return {"ok": false, "error": "not ready"}
	var s: Dictionary = _skills_data[id]
	_wallet.spend(int(s.get("credit_cost", 0)), int(s.get("energy_cost", 0)))
	match str(s.get("effect", "")):
		"damage_all":
			_damage_all(int(s.get("value", 0)))
		"temp_attack_speed":
			_buffs.apply_overclock(1.0 + float(s.get("value", 0)) / 100.0, float(s.get("duration", 0)))
		"barricade":
			_field.barricade(_busiest_lane(), float(s.get("value", 0)))
		"free_spin":
			if _on_free_spin.is_valid():
				_on_free_spin.call()
	_cooldowns[id] = float(s.get("cooldown", 0.0))
	return {"ok": true, "error": ""}

func _damage_all(value: int) -> void:
	for lane in range(_field.lane_count):
		for enemy in _field.combatants_in_lane(lane):
			if not enemy.is_dead():
				enemy.take_damage(Damage.compute(value, enemy.armor, enemy.mark_bonus()))

func _busiest_lane() -> int:
	var best := 0
	var best_n := -1
	for lane in range(_field.lane_count):
		var n: int = _field.combatants_in_lane(lane).size()
		if n > best_n:
			best_n = n
			best = lane
	return best