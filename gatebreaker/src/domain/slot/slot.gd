extends RefCounted
## Mesin slot 3x3: generator hasil murni (dok. 07 §B2).
## spin() mengembalikan 9 Symbol (baris-mayor: indeks 0..2 baris atas).
## Pity: bila N spin beruntun tanpa unit, spin berikutnya dipaksa memuat unit.

const Symbol = preload("res://src/domain/slot/symbol.gd")
const LineEvaluator = preload("res://src/domain/slot/line_evaluator.gd")

var _rng
var _symbols: Array
var _pity_spins: int
var _pity_counter: int = 0

func _init(rng, symbols: Array, pity_spins: int) -> void:
	_rng = rng
	_symbols = symbols
	_pity_spins = pity_spins

func pity_active() -> bool:
	return _pity_counter >= _pity_spins

## Skala bobot simbol yang `kind` atau `rarity`-nya cocok (persisten untuk run).
func add_weight(key: String, mult: float) -> void:
	for s in _symbols:
		if s.kind == key or s.rarity == key:
			s.weight = s.weight * mult

## Tambah hitungan pity (aproksimasi "pity Prism"), clamp ke ambang.
func boost_pity(n: int) -> void:
	_pity_counter = mini(_pity_spins, _pity_counter + maxi(0, n))

func spin() -> Array:
	if _symbols.is_empty():
		var empty_board: Array = []
		for _i in range(9):
			empty_board.append(Symbol.new("void", "void", 0.0, "common"))
		_pity_counter += 1
		return empty_board

	var weights: Array = []
	for s in _symbols:
		weights.append(s.weight)

	var board: Array = []
	for _i in range(9):
		var idx: int = _rng.weighted_index(weights)
		var symbol = _symbols[idx] if idx >= 0 else Symbol.new("void", "void", 0.0, "common")
		board.append(_clone(symbol))

	# Pity berbasis GARIS unit (dok. 03 §4.1), bukan sekadar sel unit.
	var evaluation := LineEvaluator.evaluate(board)
	var has_unit_line := _has_unit_line(evaluation)

	if has_unit_line:
		_pity_counter = 0
	elif _pity_counter >= _pity_spins:
		var unit_index := _first_unit_index()
		if unit_index >= 0:
			# paksa satu garis unit pada baris atas
			for col in range(3):
				board[col] = _clone(_symbols[unit_index])
		_pity_counter = 0
	else:
		_pity_counter += 1
	return board

func _clone(symbol):
	# salinan per-sel agar mutasi sel (lock/reroll/wildcard) tidak merusak pool master
	return Symbol.new(symbol.id, symbol.kind, symbol.weight, symbol.rarity)

func _has_unit_line(evaluation: Dictionary) -> bool:
	for line in evaluation["lines"]:
		if line["kind"] == "unit":
			return true
	return false

func _first_unit_index() -> int:
	for i in range(_symbols.size()):
		if _symbols[i].kind == "unit":
			return i
	return -1
