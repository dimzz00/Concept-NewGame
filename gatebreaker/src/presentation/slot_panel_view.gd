extends Control
## Panel slot 3x3 + tuas spin + reroll/lock (nonaktif) + bench + absorb (dok 05 §5.1).

signal spin_pressed
signal absorb_pressed

const Palette = preload("res://src/presentation/palette.gd")

var _cells: Array = []
var _cost: Label
var _spin_btn: Button
var _bench: Label

func _ready() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	var grid := GridContainer.new()
	grid.columns = 3
	root.add_child(grid)
	for _i in range(9):
		var c := ColorRect.new()
		c.custom_minimum_size = Vector2(64, 64)
		c.color = Palette.get_color("panel_hi")
		grid.add_child(c)
		_cells.append(c)
	var row := HBoxContainer.new()
	root.add_child(row)
	_spin_btn = Button.new()
	_spin_btn.text = "TARIK TUAS"
	_spin_btn.pressed.connect(func(): spin_pressed.emit())
	row.add_child(_spin_btn)
	var reroll := Button.new()
	reroll.text = "Reroll"
	reroll.disabled = true
	row.add_child(reroll)
	var lock := Button.new()
	lock.text = "Lock"
	lock.disabled = true
	row.add_child(lock)
	var absorb := Button.new()
	absorb.text = "Absorb"
	absorb.pressed.connect(func(): absorb_pressed.emit())
	row.add_child(absorb)
	_cost = Label.new()
	root.add_child(_cost)
	_bench = Label.new()
	root.add_child(_bench)

func refresh(board: Array, cost: int, can_spin: bool, bench_size: int) -> void:
	if _cost == null:
		return
	for i in range(_cells.size()):
		var col := Palette.get_color("panel_hi")
		if i < board.size():
			col = _symbol_color(board[i])
		_cells[i].color = col
	_spin_btn.disabled = not can_spin
	_cost.text = "biaya %d" % cost
	_bench.text = "bench %d" % bench_size

func _symbol_color(s) -> Color:
	var kind := "void"
	if typeof(s) == TYPE_DICTIONARY:
		kind = str(s.get("kind", "void"))
	else:
		kind = str(s.kind)
	match kind:
		"unit":
			return Palette.get_color("gold")
		"item":
			return Palette.get_color("accent_droid")
		"core":
			return Palette.get_color("accent_mecha")
		"wild":
			return Palette.get_color("toxic")
		_:
			return Palette.get_color("panel")
