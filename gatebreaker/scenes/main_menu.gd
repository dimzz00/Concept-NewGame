extends Control
## Hub (OP ROOM): Intel/Clearance + Deploy (pilih stage) + Lab.

const Palette = preload("res://src/presentation/palette.gd")

func _ready() -> void:
	Game.ensure_loaded()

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
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Palette.get_color("gold"))
	v.add_child(title)

	var info := Label.new()
	info.text = "Intel %d    Clearance %d" % [int(Game.profile.intel), int(Game.profile.clearance_count)]
	info.add_theme_color_override("font_color", Palette.get_color("text_primary"))
	v.add_child(info)

	for entry in [["Stage 1", "stage_1"], ["Stage 2", "stage_2"], ["Stage 3", "stage_3"]]:
		var b := Button.new()
		b.text = str(entry[0])
		b.custom_minimum_size = Vector2(0, 56)
		b.pressed.connect(_on_stage.bind(str(entry[1])))
		v.add_child(b)

	var lab := Button.new()
	lab.text = "Lab"
	lab.custom_minimum_size = Vector2(0, 56)
	lab.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/lab.tscn"))
	v.add_child(lab)

func _on_stage(stage_id: String) -> void:
	Game.selected_stage = stage_id
	get_tree().change_scene_to_file("res://scenes/battle.tscn")
