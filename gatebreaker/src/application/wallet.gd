extends RefCounted
## Dompet sesi: Credits (spin/belanja) & Energy (skill). Membungkus Dictionary
## {"credits", "energy"} agar kompatibel dengan SpinUseCase (Plan 01).

var data: Dictionary
var energy_cap: int
var total_earned: int = 0

const DEFAULT_ENERGY_CAP: int = 1000000000

func _init(credits_amount: int = 0, energy_amount: int = 0, p_energy_cap: int = DEFAULT_ENERGY_CAP) -> void:
	data = {"credits": credits_amount, "energy": energy_amount}
	energy_cap = p_energy_cap

func credits() -> int:
	return int(data.get("credits", 0))

func energy() -> int:
	return int(data.get("energy", 0))

func can_afford(credits_cost: int, energy_cost: int) -> bool:
	return credits() >= credits_cost and energy() >= energy_cost

func spend(credits_cost: int, energy_cost: int) -> bool:
	if not can_afford(credits_cost, energy_cost):
		return false
	data["credits"] = credits() - credits_cost
	data["energy"] = energy() - energy_cost
	return true

func earn_credits(amount: int) -> void:
	data["credits"] = credits() + maxi(0, amount)
	total_earned += maxi(0, amount)

func total_earned_credits() -> int:
	return total_earned

func earn_energy(amount: int) -> void:
	data["energy"] = mini(energy_cap, energy() + maxi(0, amount))