extends Control
## Overlay hasil run: Menang/Kalah + bintang + Intel didapat + tombol kembali ke Hub.

signal back_pressed

const Palette = preload("res://src/presentation/palette.gd")

var _label: Label
var _intel: Label

func _ready() -> void:
	visible = false
	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	center.add_child(v)
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 64)
	v.add_child(_label)
	_intel = Label.new()
	_intel.add_theme_font_size_override("font_size", 32)
	_intel.add_theme_color_override("font_color", Palette.get_color("gold"))
	v.add_child(_intel)
	var btn := Button.new()
	btn.text = "Kembali ke Hub"
	btn.pressed.connect(func(): back_pressed.emit())
	v.add_child(btn)

func show_result(won: bool, stars: int = 0, intel_gained: int = 0) -> void:
	_label.text = ("MENANG " + "★".repeat(stars)) if won else "KALAH"
	_intel.text = ("Intel +%d" % intel_gained) if intel_gained > 0 else ""
	visible = true