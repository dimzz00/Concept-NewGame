extends Control
## Menu minimal: backdrop key-art + tombol "Operasi Baru" -> Battle.

const Palette = preload("res://src/presentation/palette.gd")

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.get_color("bg_dark")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists("res://assets/art/key/key-art.png"):
		art.texture = load("res://assets/art/key/key-art.png")
	add_child(art)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	var title := Label.new()
	title.text = "GATEBREAKER"
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Palette.get_color("gold"))
	v.add_child(title)

	var btn := Button.new()
	btn.text = "OPERASI BARU"
	btn.custom_minimum_size = Vector2(0, 64)
	btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/battle.tscn"))
	v.add_child(btn)
