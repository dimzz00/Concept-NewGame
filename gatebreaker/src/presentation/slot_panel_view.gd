extends Control
## Panel slot 3x3 + tuas spin + reroll/lock (nonaktif) + bench + absorb (dok 05 §5.1).

signal spin_pressed
signal absorb_pressed
signal item_used(item_id)
signal skill_used(skill_id)

const Palette = preload("res://src/presentation/palette.gd")

var _cells: Array = []
var _cell_labels: Array = []
var _cost: Label
var _spin_btn: Button
var _bench: Label
var _cores_label: Label
var _items_box: HBoxContainer
var _loadout_sig: String = ""
var _skills_box: HBoxContainer
var _skills_sig: String = ""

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
		var lab := Label.new()
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lab.set_anchors_preset(Control.PRESET_FULL_RECT)
		lab.add_theme_font_size_override("font_size", 12)
		lab.add_theme_color_override("font_color", Palette.get_color("text_primary"))
		c.add_child(lab)
		grid.add_child(c)
		_cells.append(c)
		_cell_labels.append(lab)
	var row := HBoxContainer.new()
	root.add_child(row)
	_spin_btn = Button.new()
	_spin_btn.text = "TARIK TUAS"
	_spin_btn.custom_minimum_size = Vector2(0, 48)
	_spin_btn.pressed.connect(func(): spin_pressed.emit())
	row.add_child(_spin_btn)
	var reroll := Button.new()
	reroll.text = "Reroll"
	reroll.custom_minimum_size = Vector2(0, 48)
	reroll.disabled = true
	row.add_child(reroll)
	var lock := Button.new()
	lock.text = "Lock"
	lock.custom_minimum_size = Vector2(0, 48)
	lock.disabled = true
	row.add_child(lock)
	var absorb := Button.new()
	absorb.text = "Absorb"
	absorb.custom_minimum_size = Vector2(0, 48)
	absorb.pressed.connect(func(): absorb_pressed.emit())
	row.add_child(absorb)
	_cost = Label.new()
	root.add_child(_cost)
	_bench = Label.new()
	root.add_child(_bench)
	_cores_label = Label.new()
	root.add_child(_cores_label)
	_items_box = HBoxContainer.new()
	root.add_child(_items_box)
	_skills_box = HBoxContainer.new()
	root.add_child(_skills_box)

func refresh(board: Array, cost: int, can_spin: bool, bench_size: int, loadout: Dictionary = {}, skills_state: Array = []) -> void:
	if _cost == null:
		return
	for i in range(_cells.size()):
		var col := Palette.get_color("panel_hi")
		var txt := ""
		if i < board.size():
			col = _symbol_color(board[i])
			txt = _symbol_label(board[i])
		_cells[i].color = col
		_cell_labels[i].text = txt
	_spin_btn.disabled = not can_spin
	_cost.text = "biaya %d" % cost
	_bench.text = "bench %d" % bench_size
	_refresh_loadout(loadout)
	_refresh_skills(skills_state)

func _refresh_skills(skills_state: Array) -> void:
	if _skills_box == null:
		return
	var sig := _skills_signature(skills_state)
	if sig == _skills_sig:
		return
	_skills_sig = sig
	for child in _skills_box.get_children():
		_skills_box.remove_child(child)
		child.queue_free()
	for s in skills_state:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 48)
		var is_ready := bool(s.get("ready", false))
		var label := str(s.get("name", s.get("id", "")))
		var ec := int(s.get("energy_cost", 0))
		var cc := int(s.get("credit_cost", 0))
		if ec > 0:
			label += " E%d" % ec
		if cc > 0:
			label += " C%d" % cc
		if not is_ready:
			label += " (%.1fs)" % float(s.get("cooldown", 0.0))
		b.text = label
		b.disabled = not is_ready
		var sid := str(s.get("id", ""))
		b.pressed.connect(func(): skill_used.emit(sid))
		_skills_box.add_child(b)

func _refresh_loadout(loadout: Dictionary) -> void:
	var sig := str(loadout)
	if sig == _loadout_sig:
		return
	_loadout_sig = sig
	var names := PackedStringArray()
	for c in loadout.get("cores", []):
		names.append(str(c.get("name", "")))
	_cores_label.text = "Cores: " + (", ".join(names) if names.size() > 0 else "-")
	for child in _items_box.get_children():
		_items_box.remove_child(child)
		child.queue_free()
	for item in loadout.get("items", []):
		var b := Button.new()
		b.text = "%s x%d" % [str(item.get("name", "")), int(item.get("count", 0))]
		b.disabled = int(item.get("count", 0)) <= 0
		var iid := str(item.get("id", ""))
		b.pressed.connect(func(): item_used.emit(iid))
		_items_box.add_child(b)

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

## Label identitas sel (id tanpa prefix, dipotong) agar pemain bisa membedakan isi.
func _symbol_label(s) -> String:
	var id := ""
	if typeof(s) == TYPE_DICTIONARY:
		id = str(s.get("id", ""))
	else:
		id = str(s.id)
	for pre in ["unit_", "core_", "item_"]:
		if id.begins_with(pre):
			return id.substr(pre.length()).substr(0, 6)
	return ""

## Tanda tangan skills yang stabil (cooldown dibulatkan detik) agar tombol tak dibangun ulang tiap frame.
func _skills_signature(skills_state: Array) -> String:
	var parts := PackedStringArray()
	for s in skills_state:
		parts.append("%s|%s|%d|%d|%d" % [
			str(s.get("id", "")),
			str(s.get("ready", false)),
			int(s.get("energy_cost", 0)),
			int(s.get("credit_cost", 0)),
			int(ceil(float(s.get("cooldown", 0.0)))),
		])
	return ",".join(parts)
