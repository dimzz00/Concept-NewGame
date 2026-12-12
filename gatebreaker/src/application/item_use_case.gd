extends RefCounted
## Menjalankan efek satu Item konsumabel (design §7.4). Handler per tipe `effect`.

var _wallet
var _field
var _items_data: Dictionary

func _init(wallet, field, items_data: Dictionary) -> void:
	_wallet = wallet
	_field = field
	_items_data = items_data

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
						enemy.take_damage(int(value))
		_:
			return {"ok": false, "error": "no effect"}
	return {"ok": true, "error": ""}