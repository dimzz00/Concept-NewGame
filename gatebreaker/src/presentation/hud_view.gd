extends Control
## HUD atas: Wave, Credits, Energy, Base HP, cap unit (dok 05 §5.1).

const Palette = preload("res://src/presentation/palette.gd")
const Fmt = preload("res://src/presentation/fmt.gd")

var _wave: Label
var _credits: Label
var _energy: Label
var _cap: Label
var _hp: ProgressBar

func _ready() -> void:
	var box := HBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	_wave = _label()
	_credits = _label()
	_energy = _label()
	_cap = _label()
	box.add_child(_wave)
	box.add_child(_credits)
	box.add_child(_energy)
	box.add_child(_cap)
	_hp = ProgressBar.new()
	_hp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hp.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Palette.get_color("danger")
	_hp.add_theme_stylebox_override("fill", fill)
	box.add_child(_hp)

func _label() -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", Palette.get_color("text_primary"))
	return l

func refresh(h: Dictionary) -> void:
	if _wave == null:
		return
	_wave.text = "Wave %d/%d" % [int(h["wave"]), int(h.get("wave_total", 0))]
	_credits.text = "C " + Fmt.short(float(h["credits"]))
	_energy.text = "E " + Fmt.short(float(h["energy"]))
	_cap.text = "cap %d/%d" % [int(h["unit_count"]), int(h["unit_cap"])]
	_hp.max_value = maxf(1.0, float(h["base_hp_max"]))
	_hp.value = float(h["base_hp"])
