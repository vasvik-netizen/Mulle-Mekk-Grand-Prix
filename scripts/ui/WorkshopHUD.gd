class_name WorkshopHUD
extends Control

## Workshop overlay with vehicle stats, launch button, license plate editor,
## paint station, settings toggles, blueprints modal, and Mulle speech bubble.

signal paint_mode_changed(active: bool, color: Color)
signal paint_all_requested(color: Color)
signal plate_text_changed(text: String)
signal clear_parts_requested()
signal blueprint_load_requested(build_dict: Dictionary)
signal settings_changed()
signal launch_requested()

const PAINT_SWATCHES: Array[Dictionary] = [
	{"name": "Original", "color": Color.WHITE}, {"name": "Låverød", "color": Color("#b83b2a")},
	{"name": "Solgul", "color": Color("#e0a92b")}, {"name": "Fjordblå", "color": Color("#2e6b8a")},
	{"name": "Skoggrønn", "color": Color("#3e6e44")}, {"name": "Kobber", "color": Color("#c26a2d")},
	{"name": "Midnatt", "color": Color("#2d3b5c")}, {"name": "Lavendel", "color": Color("#7b6394")}
]
const OBSTACLE_LABELS: Dictionary = {
	"mud": "Gjørme", "cows": "Kuer", "sheep": "Sauer", "steep_hill": "Bratt bakke",
	"fog": "Tåke", "snow": "Snø", "heavy_cargo": "Tung last", "rain": "Regn",
	"dark_tunnel": "Mørk tunnel", "low_bridge": "Lav bro"
}
const STAT_DEFS: Array[Dictionary] = [
	{"key": "weight", "label": "Vekt", "icon": "res://assets/art/ui/icon_weight_anvil.png"},
	{"key": "power", "label": "Kraft", "icon": "res://assets/art/ui/icon_power_bolt.png"},
	{"key": "grip", "label": "Grep", "icon": "res://assets/art/ui/icon_gear.png"},
	{"key": "fuel_capacity", "label": "Drivstoff", "icon": "res://assets/art/ui/icon_fuel_drop.png"},
	{"key": "coziness", "label": "Kos", "icon": "res://assets/art/ui/icon_cozy_heart.png"}
]
const PORTRAIT_SMILE: String = "res://assets/art/characters/portraits/portrait_mulle_smile.png"
const PORTRAIT_THINK: String = "res://assets/art/characters/portraits/portrait_mulle_think.png"
const PORTRAIT_LAUGH: String = "res://assets/art/characters/portraits/portrait_mulle_laugh.png"
const PLATE_BG: String = "res://assets/art/ui/ui_license_plate.png"

var _selected_color: Color = Color.WHITE
var _paint_active: bool = false
var _swatch_buttons: Array[Button] = []
var _stat_labels: Dictionary = {}
var _obstacles_label: Label = null
var _launch_btn: Button = null
var _plate_edit: LineEdit = null
var _paint_hint: Label = null
var _free_toggle: CheckButton = null
var _cozy_toggle: CheckButton = null
var _portrait_rect: TextureRect = null
var _speech_label: Label = null
var _blueprints_modal: GarageBlueprintsModal = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_stats_panel()
	_build_license_plate()
	_build_tools_panel()
	_build_speech_bubble()
	_blueprints_modal = GarageBlueprintsModal.new()
	_blueprints_modal.blueprint_load_requested.connect(func(b: Dictionary) -> void: blueprint_load_requested.emit(b))
	_blueprints_modal.blueprint_save_requested.connect(_on_modal_save)
	add_child(_blueprints_modal)
	EventBus.vehicle_stats_updated.connect(_on_stats_updated)
	EventBus.prop_clicked.connect(_on_prop_clicked)

func sync_initial_state(plate_text: String, stats: Dictionary) -> void:
	if _plate_edit != null:
		_plate_edit.text = plate_text
	if _free_toggle != null:
		_free_toggle.button_pressed = GameState.is_free_mekk_mode()
	if _cozy_toggle != null:
		_cozy_toggle.button_pressed = GameState.is_cozy_mode()
	if not stats.is_empty():
		_on_stats_updated(stats)

func _make_box(bg: Color, border: Color, border_w: int = 3, radius: int = 12, pad_x: int = 14, pad_y: int = 10) -> StyleBoxFlat:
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

func _make_label(text: String, color: Color = Color("#2c1a0e"), font_size: int = 14) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", font_size)
	return lbl

func _make_button(text: String, on_press: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.pressed.connect(on_press)
	return btn

func _build_stats_panel() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(275, 0)
	panel.add_theme_stylebox_override("panel", _make_box(Color("#f4ead5e8"), Color("#5a3d28")))
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)
	vbox.add_child(_make_label("Verkstedstatus", Color("#2c1a0e"), 18))

	for d in STAT_DEFS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(22, 22)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_path: String = String(d["icon"])
		if ResourceLoader.exists(icon_path):
			icon.texture = load(icon_path) as Texture2D
		row.add_child(icon)
		var name_lbl: Label = _make_label("%s:" % String(d["label"]), Color("#3b2516"))
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_lbl)
		var val_lbl: Label = _make_label("0")
		row.add_child(val_lbl)
		_stat_labels[String(d["key"])] = val_lbl
		vbox.add_child(row)

	_obstacles_label = _make_label("Løser: Ingen ennå", Color("#3e6e44"), 13)
	_obstacles_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_obstacles_label)
	_launch_btn = _make_button("Ut på prøvetur!", func() -> void: launch_requested.emit())
	_launch_btn.disabled = true
	vbox.add_child(_launch_btn)

func _build_license_plate() -> void:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_TOP_WIDE)
	holder.offset_top = 14
	holder.offset_bottom = 86
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)

	var plate_tex := TextureRect.new()
	plate_tex.set_anchors_preset(Control.PRESET_CENTER_TOP)
	plate_tex.offset_left = -125
	plate_tex.offset_right = 125
	plate_tex.offset_bottom = 68
	plate_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(PLATE_BG):
		plate_tex.texture = load(PLATE_BG) as Texture2D
	holder.add_child(plate_tex)

	_plate_edit = LineEdit.new()
	_plate_edit.text = "MULLE 1"
	_plate_edit.max_length = 10
	_plate_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_plate_edit.set_anchors_preset(Control.PRESET_FULL_RECT)
	_plate_edit.offset_left = 26
	_plate_edit.offset_right = -26
	_plate_edit.offset_top = 14
	_plate_edit.offset_bottom = -14
	_plate_edit.flat = true
	_plate_edit.add_theme_color_override("font_color", Color("#1e1a14"))
	_plate_edit.add_theme_font_size_override("font_size", 22)
	_plate_edit.text_changed.connect(_on_plate_text_changed)
	plate_tex.add_child(_plate_edit)

func _build_tools_panel() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -330
	panel.offset_right = -20
	panel.offset_top = 18
	panel.add_theme_stylebox_override("panel", _make_box(Color("#f4ead5e8"), Color("#5a3d28")))
	add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	panel.add_child(vbox)
	vbox.add_child(_make_label("Lakk-stasjon & Verktøy", Color("#2c1a0e"), 17))

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(grid)
	for i in range(PAINT_SWATCHES.size()):
		var sw: Dictionary = PAINT_SWATCHES[i]
		var btn: Button = _make_button("", _on_swatch_clicked.bind(i))
		btn.custom_minimum_size = Vector2(62, 30)
		btn.tooltip_text = String(sw["name"])
		btn.add_theme_stylebox_override("normal", _make_box(sw["color"] as Color, Color("#5a3d28"), 2, 6, 0, 0))
		grid.add_child(btn)
		_swatch_buttons.append(btn)

	_paint_hint = _make_label("Velg farge for å lakkere", Color("#5c4430"), 12)
	_paint_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_paint_hint)
	vbox.add_child(_make_button("Mal alt", func() -> void: paint_all_requested.emit(_selected_color)))
	vbox.add_child(_make_button("Garasje-blåkopier", func() -> void: _blueprints_modal.open_with_build(GameState.get_active_build("car"))))
	vbox.add_child(_make_button("Tøm ramme", func() -> void: clear_parts_requested.emit()))

	_free_toggle = _make_toggle("Fri Mekk", GameState.is_free_mekk_mode(), _on_free_toggled)
	_cozy_toggle = _make_toggle("Kosemodus", GameState.is_cozy_mode(), _on_cozy_toggled)
	vbox.add_child(_free_toggle)
	vbox.add_child(_cozy_toggle)

func _make_toggle(text: String, initial: bool, on_toggle: Callable) -> CheckButton:
	var cb := CheckButton.new()
	cb.text = text
	cb.focus_mode = Control.FOCUS_NONE
	cb.button_pressed = initial
	cb.add_theme_color_override("font_color", Color("#2c1a0e"))
	cb.toggled.connect(on_toggle)
	return cb

func _build_speech_bubble() -> void:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.offset_left = 20
	panel.offset_right = 560
	panel.offset_top = -345
	panel.offset_bottom = -234
	panel.add_theme_stylebox_override("panel", _make_box(Color("#fff9edf0"), Color("#8c6239")))
	add_child(panel)
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	panel.add_child(hbox)
	_portrait_rect = TextureRect.new()
	_portrait_rect.custom_minimum_size = Vector2(82, 82)
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hbox.add_child(_portrait_rect)
	_speech_label = _make_label("Velkommen til verkstedet!", Color("#2c1a0e"), 15)
	_speech_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speech_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hbox.add_child(_speech_label)
	_set_portrait(PORTRAIT_THINK)

func _on_swatch_clicked(index: int) -> void:
	var chosen: Color = PAINT_SWATCHES[index]["color"] as Color
	_paint_active = not (_paint_active and _selected_color.is_equal_approx(chosen))
	if _paint_active:
		_selected_color = chosen
	for i in range(_swatch_buttons.size()):
		var active: bool = _paint_active and i == index
		var sw_color: Color = PAINT_SWATCHES[i]["color"] as Color
		_swatch_buttons[i].add_theme_stylebox_override("normal", _make_box(sw_color, Color("#1e1a14") if active else Color("#5a3d28"), 4 if active else 2, 6, 0, 0))
	_paint_hint.text = "Lakkeringsmodus: klikk på en del eller klikk Mal alt" if _paint_active else "Velg farge for å lakkere"
	paint_mode_changed.emit(_paint_active, _selected_color)

func _on_plate_text_changed(new_text: String) -> void:
	var up: String = new_text.to_upper()
	if _plate_edit.text != up:
		_plate_edit.text = up
		_plate_edit.caret_column = up.length()
	plate_text_changed.emit(up)

func _on_free_toggled(enabled: bool) -> void:
	GameState.settings["free_mekk_mode"] = enabled
	settings_changed.emit()

func _on_cozy_toggled(enabled: bool) -> void:
	GameState.settings["cozy_mode"] = enabled
	settings_changed.emit()

func _on_stats_updated(stats: Dictionary) -> void:
	for key in _stat_labels.keys():
		(_stat_labels[key] as Label).text = "%d" % int(round(float(stats.get(key, 0.0))))
	var nice_obs: Array[String] = []
	for obs in stats.get("solved_obstacles", []):
		nice_obs.append(String(OBSTACLE_LABELS.get(String(obs), String(obs))))
	_obstacles_label.text = "Løser: %s" % (", ".join(nice_obs) if not nice_obs.is_empty() else "Ingen ennå")
	var can_launch: bool = bool(stats.get("can_launch", false))
	_launch_btn.disabled = not can_launch
	var fallback: String = String(stats.get("mulle_feedback", ""))
	var line: String = DialogueMatcher.pick_comment(stats.get("mounted_part_ids", []), fallback)
	_speech_label.text = line
	_set_portrait(PORTRAIT_LAUGH if (line != fallback and not line.is_empty()) else (PORTRAIT_SMILE if can_launch else PORTRAIT_THINK))

func _on_prop_clicked(_prop_id: String, comment: String) -> void:
	if not comment.is_empty():
		_speech_label.text = comment
		_set_portrait(PORTRAIT_LAUGH)

func _on_modal_save(build_name: String) -> void:
	var current: Dictionary = GameState.get_active_build("car")
	current["name"] = build_name
	GameState.save_garage_blueprint(current)
	SaveManager.save_game(GameState.to_save_dict())

func _set_portrait(path: String) -> void:
	if _portrait_rect != null and ResourceLoader.exists(path):
		_portrait_rect.texture = load(path) as Texture2D
