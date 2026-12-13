extends RefCounted
## Menjalankan efek satu Item konsumabel (design §7.4). Handler per tipe `effect`.

const Damage = preload("res://src/domain/combat/damage.gd")

var _wallet
var _field
var _items_data: Dictionary
var _slot
var _on_random_summon: Callable

func _init(wallet, field, items_data: Dictionary, slot = null, on_random_summon: Callable = Callable()) -> void:
	_wallet = wallet
	_field = field
	_items_data = items_data
	_slot = slot
	_on_random_summon = on_random_summon

func use(item_id: String) -> Dictionary:
	var item: Dictionary = _items_data.get(item_id, {})
	var effect := str(item.get("effect", ""))
	var value := float(item.get("value", 0))
	match effect:
		"gain_credits":
			_wallet.earn_credits(int(value))
		"gain_energy":
			_wallet.earn_energy(int(value))
		"heal_base":
			_field.heal_base(int(value))
		"damage_all":
			for lane in range(_field.lane_count):
				for enemy in _field.combatants_in_lane(lane):
					if not enemy.is_dead():
						enemy.take_damage(Damage.compute(int(value), enemy.armor, enemy.mark_bonus()))
		"summon_random":
			if _on_random_summon.is_valid():
				_on_random_summon.call()
		"mark_all":
			var duration := float(item.get("duration", 0.0))
			for lane in range(_field.lane_count):
				for enemy in _field.combatants_in_lane(lane):
					if not enemy.is_dead():
						enemy.mark(duration, value)
		"raise_pity":
			if _slot != null:
				_slot.boost_pity(int(value))
		_:
			return {"ok": false, "error": "no effect"}
	return {"ok": true, "error": ""}