extends RefCounted
## Use case satu putaran slot: cek & potong biaya, spin, nilai garis, pancarkan event.

const LineEvaluator = preload("res://src/domain/slot/line_evaluator.gd")

var _slot
var _bus
var _balance
var _wallet: Dictionary
var _spins_this_run: int = 0

func _init(slot, bus, balance, wallet: Dictionary) -> void:
	_slot = slot
	_bus = bus
	_balance = balance
	_wallet = wallet

func spin_cost() -> float:
	var base: float = _balance.get_number("spin_cost_base", 10.0)
	var growth: float = _balance.get_number("spin_cost_growth", 0.0)
	return roundf(base * (1.0 + growth * float(_spins_this_run)))

func can_spin() -> bool:
	return float(_wallet.get("credits", 0.0)) >= spin_cost()

func spin() -> Dictionary:
	var cost := spin_cost()
	if float(_wallet.get("credits", 0.0)) < cost:
		return {"ok": false, "value": null, "error": "insufficient credits"}
	_wallet["credits"] = float(_wallet["credits"]) - cost
	_spins_this_run += 1
	var board: Array = _slot.spin()
	var evaluation := LineEvaluator.evaluate(board)
	_bus.emit("SlotSpun", {"board": board, "cost": cost})
	if int(evaluation["line_count"]) > 0:
		_bus.emit("LineMatched", evaluation)
	return {"ok": true, "value": {"board": board, "evaluation": evaluation}, "error": ""}

func spin_free() -> Dictionary:
	var board: Array = _slot.spin()
	var evaluation := LineEvaluator.evaluate(board)
	_bus.emit("SlotSpun", {"board": board, "cost": 0})
	if int(evaluation["line_count"]) > 0:
		_bus.emit("LineMatched", evaluation)
	return {"ok": true, "value": {"board": board, "evaluation": evaluation}, "error": ""}
