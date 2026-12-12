extends RefCounted
## RNG deterministik. Semua sumber acak dalam simulasi harus lewat kelas ini
## (bukan randi()/randf() global) agar run bisa direproduksi dari seed.

var _rng := RandomNumberGenerator.new()

func _init(rng_seed: int = 0) -> void:
	_rng.seed = rng_seed

func next_int(max_exclusive: int) -> int:
	if max_exclusive <= 0:
		return 0
	return _rng.randi_range(0, max_exclusive - 1)

func next_float() -> float:
	return _rng.randf()

## Memilih indeks berdasarkan bobot. Mengembalikan -1 bila total bobot <= 0.
func weighted_index(weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += maxf(0.0, float(w))
	if total <= 0.0:
		return -1
	var pick := next_float() * total
	var acc := 0.0
	for i in range(weights.size()):
		acc += maxf(0.0, float(weights[i]))
		if pick < acc:
			return i
	return weights.size() - 1

func state() -> int:
	return _rng.state

func from_state(s: int) -> void:
	_rng.state = s
