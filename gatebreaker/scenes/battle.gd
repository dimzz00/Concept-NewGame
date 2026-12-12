extends Control
## Layar Battle: memegang RunSession, menggerakkannya pada langkah tetap 30 Hz
## (dok 07 §D5), dan menyegarkan view tiap frame (pola polling). Domain tetap otoritas.

const Palette = preload("res://src/presentation/palette.gd")
const BattleViewModel = preload("res://src/presentation/battle_view_model.gd")
const HudView = preload("res://src/presentation/hud_view.gd")
const LaneView = preload("res://src/presentation/lane_view.gd")
const SlotPanelView = preload("res://src/presentation/slot_panel_view.gd")
const ResultOverlay = preload("res://src/presentation/result_overlay.gd")

const TICK := 1.0 / 30.0
const LANE_LENGTH := 10.0

var _ctx
var _vm
var _hud
var _lanes
var _slot
var _result
var _banner: Label
var _accum := 0.0
var _over := false
var _clearance_done := false

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Palette.get_color("bg_dark")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	_ctx = Game.build_session(Game.selected_stage)
	_vm = BattleViewModel.new(_ctx["session"], _ctx["field"], _ctx["wallet"], _ctx["base_hp_max"], _ctx["unit_cap"], Game.catalog.units(), Game.catalog.enemies(), Game.catalog.cores(), Game.catalog.items())

	_hud = HudView.new()
	_place(_hud, 0.0, 0.0, 1.0, 0.14)
	add_child(_hud)
	_lanes = LaneView.new()
	_place(_lanes, 0.0, 0.14, 1.0, 0.66)
	add_child(_lanes)
	_slot = SlotPanelView.new()
	_place(_slot, 0.0, 0.66, 1.0, 1.0)
	add_child(_slot)
	_result = ResultOverlay.new()
	_place(_result, 0.0, 0.0, 1.0, 1.0)
	add_child(_result)

	_banner = Label.new()
	_banner.add_theme_font_size_override("font_size", 48)
	_banner.add_theme_color_override("font_color", Palette.get_color("gold"))
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.anchor_left = 0.0
	_banner.anchor_right = 1.0
	_banner.anchor_top = 0.12
	_banner.anchor_bottom = 0.12
	_banner.offset_bottom = 60.0
	_banner.visible = false
	add_child(_banner)
	_ctx["bus"].subscribe("JudgementWave", _on_judgement_wave)

	_slot.spin_pressed.connect(_on_spin)
	_slot.absorb_pressed.connect(_on_absorb)
	_slot.item_used.connect(_on_item_used)
	_slot.skill_used.connect(_on_skill_used)
	_result.back_pressed.connect(_on_back)
	_refresh()

func _place(node: Control, l: float, t: float, r: float, b: float) -> void:
	node.anchor_left = l
	node.anchor_top = t
	node.anchor_right = r
	node.anchor_bottom = b
	node.offset_left = 0.0
	node.offset_top = 0.0
	node.offset_right = 0.0
	node.offset_bottom = 0.0

func _process(delta: float) -> void:
	if _over:
		return
	var session = _ctx["session"]
	if session.is_won() or session.is_lost():
		_over = true
		var intel := 0
		if not _clearance_done:
			_clearance_done = true
			if session.clearance_eligible():
				intel = Game.clearance(session.total_credits_earned())
		_result.show_result(session.is_won(), session.rating(), intel)
		return
	_accum += delta
	var steps := 0
	while _accum >= TICK and steps < 5:
		session.step(TICK)
		_accum -= TICK
		steps += 1
	_refresh()

func _refresh() -> void:
	_hud.refresh(_vm.hud())
	_lanes.refresh(_vm.lanes(), LANE_LENGTH)
	_slot.refresh(_vm.board(), int(_ctx["session"].spin_cost()), _ctx["session"].can_spin(), _ctx["session"].bench().size(), _vm.loadout(), _ctx["session"].skills_state())

func _on_spin() -> void:
	var r = _ctx["session"].spin()
	if r["ok"]:
		_vm.set_board(_ctx["session"].last_board())
	_refresh()

func _on_absorb() -> void:
	var units: Array = _ctx["session"].units()
	for i in range(units.size()):
		for j in range(units.size()):
			if i != j and units[i].kind == units[j].kind:
				if _ctx["session"].absorb(units[i], units[j])["ok"]:
					_refresh()
					return

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_item_used(item_id: String) -> void:
	_ctx["session"].use_item(item_id)
	_refresh()

func _on_skill_used(skill_id: String) -> void:
	_ctx["session"].use_skill(skill_id)
	_vm.set_board(_ctx["session"].last_board())
	_refresh()

func _on_judgement_wave(_payload: Dictionary) -> void:
	_banner.text = "JUDGEMENT WAVE"
	_banner.visible = true
	get_tree().create_timer(1.5).timeout.connect(func(): _banner.visible = false)
