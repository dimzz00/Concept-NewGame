extends Control
## Lab: beli meta-upgrade permanen dengan Intel.

const Palette = preload("res://src/presentation/palette.gd")
const MetaUpgrade = preload("res://src/domain/meta/meta_upgrade.gd")

func _ready() -> void:
	Game.ensure_loaded()

	var bg := ColorRect.new()
	bg.color = Palette.get_color("bg_dark")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)

	var title := Label.new()
	title.text = "LAB"
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Palette.get_color("accent_droid"))
	v.add_child(title)

	var intel := Label.new()
	intel.text = "Intel: %d" % int(Game.profile.intel)
	intel.add_theme_color_override("font_color", Palette.get_color("text_primary"))
	v.add_child(intel)

	var ups: Dictionary = Game.catalog.meta_upgrades()
	var meta = MetaUpgrade.new(ups)
	for id in ups:
		var up: Dictionary = ups[id]
		var lvl: int = meta.level_of(Game.profile, id)
		var maxl := int(up.get("max_level", 0))
		var cost: int = meta.cost_for_next(lvl, id)
		var row := HBoxContainer.new()
		var lab := Label.new()
		lab.text = "%s Lv.%d/%d\n%s" % [str(up.get("name", id)), lvl, maxl, str(up.get("desc", ""))]
		lab.custom_minimum_size = Vector2(320, 0)
		row.add_child(lab)
		var btn := Button.new()
		if lvl >= maxl:
			btn.text = "MAX"
			btn.disabled = true
		else:
			btn.text = "Beli (%d)" % cost
			btn.disabled = Game.profile.intel < cost
			btn.pressed.connect(_buy.bind(id))
		row.add_child(btn)
		v.add_child(row)

	var back := Button.new()
	back.text = "Kembali"
	back.custom_minimum_size = Vector2(0, 56)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	v.add_child(back)

func _buy(id: String) -> void:
	Game.purchase_upgrade(id)
	get_tree().reload_current_scene()
