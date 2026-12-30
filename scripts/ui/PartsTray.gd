class_name PartsTray
extends PanelContainer

## Bottom wooden drawer UI displaying unlocked parts grouped into 5 tabs.
## Emits part_drag_requested for normal parts and chassis_selected for chassis frames.

signal part_drag_requested(part: PartData)
signal chassis_selected(part: PartData)

const TAB_DEFS: Array[Dictionary] = [
	{"id": "RAMME", "label": "RAMME", "slots": [PartData.SlotType.CHASSIS, PartData.SlotType.HULL, PartData.SlotType.FOUNDATION]},
	{"id": "HJUL", "label": "HJUL", "slots": [PartData.SlotType.WHEEL]},
	{"id": "MOTOR", "label": "MOTOR", "slots": [PartData.SlotType.ENGINE, PartData.SlotType.FUEL, PartData.SlotType.SAIL, PartData.SlotType.PROPELLER]},
	{"id": "KAROSSERI", "label": "KAROSSERI", "slots": [PartData.SlotType.BODY, PartData.SlotType.WING, PartData.SlotType.TAIL, PartData.SlotType.RUDDER, PartData.SlotType.WALL, PartData.SlotType.ROOF, PartData.SlotType.CHIMNEY]},
	{"id": "EKSTRA", "label": "EKSTRA", "slots": [PartData.SlotType.EXTRA, PartData.SlotType.STEERING, PartData.SlotType.GARDEN]}
]

const OBSTACLE_LABELS: Dictionary = {
	"mud": "Gjørme",
	"cows": "Kuer",
	"sheep": "Sauer",
	"steep_hill": "Bratt bakke",
	"fog": "Tåke",
	"snow": "Snø",
	"heavy_cargo": "Tung last",
	"rain": "Regn",
	"dark_tunnel": "Mørk tunnel",
	"low_bridge": "Lav bro"
}

@export var vehicle_category: PartData.VehicleCategory = PartData.VehicleCategory.CAR

var _active_tab_id: String = "MOTOR"
var _tab_buttons: Dictionary = {}
var _cards_row: HBoxContainer = null
var _empty_label: Label = null

var _drawer_style: StyleBoxFlat = null
var _tab_normal_style: StyleBoxFlat = null
var _tab_active_style: StyleBoxFlat = null
var _card_style: StyleBoxFlat = null
var _card_hover_style: StyleBoxFlat = null

func _ready() -> void:
	_build_styles()
	_build_layout()
	select_tab(_active_tab_id)

func set_category(new_category: PartData.VehicleCategory) -> void:
	vehicle_category = new_category
	refresh_parts()

func select_tab(tab_id: String) -> void:
	_active_tab_id = tab_id
	for tid in _tab_buttons.keys():
		var btn: Button = _tab_buttons[tid] as Button
		var active: bool = (String(tid) == _active_tab_id)
		btn.add_theme_stylebox_override("normal", _tab_active_style if active else _tab_normal_style)
		btn.add_theme_stylebox_override("hover", _tab_active_style if active else _tab_normal_style)
		btn.add_theme_color_override("font_color", Color("#2c1a0e") if active else Color("#f4ead5"))
	refresh_parts()

func refresh_parts() -> void:
	if _cards_row == null:
		return
	for child in _cards_row.get_children():
		child.queue_free()

	var allowed_slots: Array = _get_active_tab_slots()
	var parts: Array[PartData] = PartRegistry.get_unlocked_parts(vehicle_category, GameState.is_free_mekk_mode())
	var shown: int = 0
	for part in parts:
		if not allowed_slots.has(part.slot_type):
			continue
		var card: Button = _create_part_card(part)
		_cards_row.add_child(card)
		shown += 1

	if _empty_label != null:
		_empty_label.visible = (shown == 0)

func _build_styles() -> void:
	_drawer_style = StyleBoxFlat.new()
	_drawer_style.bg_color = Color("#5a3d28")
	_drawer_style.border_color = Color("#3b2516")
	_drawer_style.border_width_top = 4
	_drawer_style.border_width_left = 3
	_drawer_style.border_width_right = 3
	_drawer_style.corner_radius_top_left = 14
	_drawer_style.corner_radius_top_right = 14
	_drawer_style.content_margin_left = 16
	_drawer_style.content_margin_right = 16
	_drawer_style.content_margin_top = 10
	_drawer_style.content_margin_bottom = 10
	add_theme_stylebox_override("panel", _drawer_style)

	_tab_normal_style = _make_box(Color("#3b2516"), Color("#29180d"), 2, 8, 16, 6)
	_tab_active_style = _make_box(Color("#f4ead5"), Color("#8c6239"), 2, 8, 16, 6)
	_card_style = _make_box(Color("#f4ead5"), Color("#8c6239"), 2, 10, 8, 6)
	_card_hover_style = _make_box(Color("#fff8e7"), Color("#3f8245"), 3, 10, 8, 6)

func _make_box(bg: Color, border: Color, border_w: int, radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_w)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	return box

func _build_layout() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 8)
	add_child(root_vbox)

	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 8)
	root_vbox.add_child(tabs_row)

	for tab_def in TAB_DEFS:
		var tid: String = String(tab_def["id"])
		var btn := Button.new()
		btn.text = String(tab_def["label"])
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 16)
		btn.pressed.connect(select_tab.bind(tid))
		tabs_row.add_child(btn)
		_tab_buttons[tid] = btn

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs_row.add_child(spacer)

	var hint_label := Label.new()
	hint_label.text = "Dra del til grønn ring  •  Høyreklikk for å fjerne"
	hint_label.add_theme_color_override("font_color", Color("#f4ead5"))
	hint_label.add_theme_font_size_override("font_size", 14)
	tabs_row.add_child(hint_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)

	_cards_row = HBoxContainer.new()
	_cards_row.add_theme_constant_override("separation", 12)
	_cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_cards_row)

	_empty_label = Label.new()
	_empty_label.text = "Ingen opplåste deler i denne skuffen ennå."
	_empty_label.add_theme_color_override("font_color", Color("#ead8bb"))
	_empty_label.add_theme_font_size_override("font_size", 15)
	_empty_label.visible = false
	root_vbox.add_child(_empty_label)

func _create_part_card(part: PartData) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(158, 138)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _card_style)
	btn.add_theme_stylebox_override("hover", _card_hover_style)
	btn.add_theme_stylebox_override("pressed", _card_hover_style)
	btn.tooltip_text = _build_tooltip(part)
	btn.button_down.connect(_on_card_pressed.bind(part))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 6
	vbox.offset_right = -6
	vbox.offset_top = 4
	vbox.offset_bottom = -4
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vbox)

	var icon := TextureRect.new()
	icon.texture = part.icon_texture if part.icon_texture != null else part.texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(0, 74)
	icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(icon)

	var name_lbl := Label.new()
	name_lbl.text = part.display_name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.clip_text = true
	name_lbl.add_theme_color_override("font_color", Color("#2c1a0e"))
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(name_lbl)

	var stat_lbl := Label.new()
	stat_lbl.text = _format_stat_summary(part)
	stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat_lbl.add_theme_color_override("font_color", Color("#5c4430"))
	stat_lbl.add_theme_font_size_override("font_size", 11)
	stat_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(stat_lbl)

	return btn

func _on_card_pressed(part: PartData) -> void:
	if part.slot_type == PartData.SlotType.CHASSIS and not GameState.is_free_mekk_mode():
		chassis_selected.emit(part)
	else:
		part_drag_requested.emit(part)

func _get_active_tab_slots() -> Array:
	for tab_def in TAB_DEFS:
		if String(tab_def["id"]) == _active_tab_id:
			return tab_def["slots"] as Array
	return []

func _format_stat_summary(part: PartData) -> String:
	var bits: Array[String] = ["Vekt %d" % int(round(part.weight))]
	if part.power > 0.0:
		bits.append("Kraft %d" % int(round(part.power)))
	elif part.grip > 0.0:
		bits.append("Grep %d" % int(round(part.grip)))
	elif part.fuel_capacity > 0.0:
		bits.append("Tank %d" % int(round(part.fuel_capacity)))
	elif part.buoyancy > 0.0:
		bits.append("Oppdrift %d" % int(round(part.buoyancy)))
	elif part.lift > 0.0:
		bits.append("Løft %d" % int(round(part.lift)))
	elif part.coziness > 0.0:
		bits.append("Kos %d" % int(round(part.coziness)))
	return " · ".join(bits)

func _build_tooltip(part: PartData) -> String:
	var text: String = "%s\n%s" % [part.display_name, part.description]
	if not part.solves_obstacles.is_empty():
		var nice_obs: Array[String] = []
		for obs in part.solves_obstacles:
			nice_obs.append(String(OBSTACLE_LABELS.get(obs, obs)))
		text += "\nLøser: %s" % ", ".join(nice_obs)
	return text
