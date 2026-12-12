extends Control
## Overlay hasil run: Menang / Kalah + tombol kembali ke menu.

signal back_pressed

var _label: Label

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
	var btn := Button.new()
	btn.text = "Kembali ke Menu"
	btn.pressed.connect(func(): back_pressed.emit())
	v.add_child(btn)

func show_result(won: bool, stars: int = 0) -> void:
	_label.text = ("MENANG " + "★".repeat(stars)) if won else "KALAH"
	visible = true
