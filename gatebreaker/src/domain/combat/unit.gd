extends RefCounted
## Unit pemain di lane. Diam di posisi x, menyerang musuh di depannya dalam jangkauan.

const Damage = preload("res://src/domain/combat/damage.gd")
const MAX_STARS: int = 5

var kind: String
var lane: int
var x: float
var hp: int
var hp_max: int = 1
var shield: int = 0
var atk: int
var atk_speed: float
var range: float
var armor: int
var can_hit_air: bool
var is_ground_only: bool
var cooldown: float = 0.0
var stars: int = 1
var absorbed: int = 0

func _init(p_kind: String, stats: Dictionary, p_lane: int, p_x: float) -> void:
	kind = p_kind
	lane = p_lane
	x = p_x
	hp = int(stats.get("hp", 1))
	hp_max = hp
	atk = int(stats.get("atk", 1))
	atk_speed = float(stats.get("atk_speed", 1.0))
	range = float(stats.get("range", 1.0))
	armor = int(stats.get("armor", 0))
	# Anti-air adalah peran eksplisit per unit (spec §9/§B3), bukan sekadar jangkauan.
	can_hit_air = bool(stats.get("can_hit_air", false))
	is_ground_only = not can_hit_air

func can_target(enemy) -> bool:
	if enemy == null:
		return false
	if enemy.lane != lane:
		return false
	if enemy.x <= x:
		return false
	if enemy.x - x > range:
		return false
	if enemy.is_flying and not can_hit_air:
		return false
	return true

func ready() -> bool:
	return cooldown <= 0.0

func tick(dt: float) -> void:
	cooldown = maxf(0.0, cooldown - dt)

## Musuh terdekat ke base (x terkecil) dalam jangkauan; seri → indeks terendah.
func select_target(enemies: Array):
	var best = null
	var best_x := INF
	for enemy in enemies:
		if not can_target(enemy):
			continue
		if enemy.x < best_x:
			best_x = enemy.x
			best = enemy
	return best

func attack(enemy, speed_mult: float = 1.0, atk_override: int = -1) -> int:
	var base_atk := atk if atk_override < 0 else atk_override
	var dealt := Damage.compute(base_atk, enemy.armor, enemy.mark_bonus())
	enemy.take_damage(dealt)
	cooldown = 1.0 / maxf(0.0001, atk_speed * speed_mult)
	return dealt

## Menaikkan bintang & stat (dok 07 §B4). Mengembalikan false bila sudah di cap.
func absorb_unit(bonus_pct: float = 0.0) -> bool:
	if stars >= MAX_STARS:
		return false
	stars += 1
	absorbed += 1
	var mult := 1.2 * (1.0 + bonus_pct / 100.0)
	atk = int(round(float(atk) * mult))
	hp = int(round(float(hp) * mult))
	hp_max = int(round(float(hp_max) * mult))
	return true

func take_damage(amount: int) -> void:
	var remaining := amount
	if shield > 0:
		var absorbed := mini(shield, remaining)
		shield -= absorbed
		remaining -= absorbed
	if remaining > 0:
		hp = maxi(0, hp - remaining)

func add_shield(amount: int) -> void:
	shield += maxi(0, amount)

func heal(amount: int) -> void:
	hp = mini(hp_max, hp + maxi(0, amount))

func is_dead() -> bool:
	return hp <= 0