extends RefCounted
## Musuh di lane. Posisi x diukur dari base (x=0) menaik ke sisi musuh.

const Damage = preload("res://src/domain/combat/damage.gd")

var kind: String
var lane: int
var x: float
var hp: int
var atk: int
var armor: int
var speed: float
var is_flying: bool
var atk_speed: float
var cooldown: float = 0.0

func _init(p_kind: String, stats: Dictionary, p_lane: int, p_x: float, p_atk_speed: float = 1.0) -> void:
	kind = p_kind
	lane = p_lane
	x = p_x
	hp = int(stats.get("hp", 1))
	atk = int(stats.get("atk", 1))
	armor = int(stats.get("armor", 0))
	speed = float(stats.get("speed", 1.0))
	is_flying = bool(stats.get("is_flying", false))
	atk_speed = p_atk_speed

func move(dt: float) -> void:
	x = maxf(0.0, x - speed * dt)

func reached_base() -> bool:
	return x <= 0.0

func take_damage(amount: int) -> void:
	hp = maxi(0, hp - amount)

func is_dead() -> bool:
	return hp <= 0

## Cooldown serang berkurang tiap tick (jalan maupun menyerang) — tidak di-reset
## saat mendapat kontak, hanya setelah benar-benar menyerang.
func tick(dt: float) -> void:
	cooldown = maxf(0.0, cooldown - dt)

func ready() -> bool:
	return cooldown <= 0.0

func attack(unit) -> int:
	var dealt := Damage.compute(atk, unit.armor)
	unit.take_damage(dealt)
	cooldown = 1.0 / maxf(0.0001, atk_speed)
	return dealt