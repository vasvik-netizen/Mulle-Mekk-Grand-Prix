class_name GarageBlueprintsModal
extends PanelContainer

## Modal panel for saving, loading, deleting, and sharing garage blueprints.

signal blueprint_load_requested(build_dict: Dictionary)
signal blueprint_save_requested(build_name: String)
signal modal_closed()

var _current_build: Dictionary = {}
var _name_edit: LineEdit = null
var _code_edit: LineEdit = null
var _status_label: Label = null
var _list_vbox: VBoxContainer = null

func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(560, 440)
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left = -280
	offset_right = 280
	offset_top = -220
	offset_bottom = 220
	_build_style()
	_build_ui()

func open_with_build(current_build: Dictionary) -> void:
	_current_build = current_build.duplicate(true)
	if _name_edit != null:
		_name_edit.text = String(_current_build.get("name", "Gule Lynet"))
	if _status_label != null:
		_status_label.text = ""
	refresh_list()
	show()

func refresh_list() -> void:
	if _list_vbox == null:
		return
	for child in _list_vbox.get_children():
		child.queue_free()

	var bps: Array[Dictionary] = GameState.saved_garage_blueprints
	if bps.is_empty():
		var empty := Label.new()
		empty.text = "Ingen lagrede blåkopier ennå."
		empty.add_theme_color_override("font_color", Color("#6b533b"))
		_list_vbox.add_child(empty)
		return

	for i in range(bps.size()):
		var bp: Dictionary = bps[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var title := Label.new()
		var bp_name: String = String(bp.get("name", "Uten navn"))
		var bp_plate: String = String(bp.get("plate_text", ""))
		title.text = "%s (%s)" % [bp_name, bp_plate] if not bp_plate.is_empty() else bp_name
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.add_theme_color_override("font_color", Color("#2c1a0e"))
		row.add_child(title)

		var load_btn := Button.new()
		load_btn.text = "Last inn"
		load_btn.pressed.connect(_on_load_clicked.bind(bp))
		row.add_child(load_btn)

		var del_btn := Button.new()
		del_btn.text = "Slett"
		del_btn.pressed.connect(_on_delete_clicked.bind(i))
		row.add_child(del_btn)

		_list_vbox.add_child(row)

func _build_style() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("#f4ead5")
	box.border_color = Color("#5a3d28")
	box.set_border_width_all(4)
	box.set_corner_radius_all(12)
	box.content_margin_left = 18
	box.content_margin_right = 18
	box.content_margin_top = 14
	box.content_margin_bottom = 14
	add_theme_stylebox_override("panel", box)

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var header := HBoxContainer.new()
	var title := Label.new()
	title.text = "Garasje-blåkopier"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("#2c1a0e"))
	title.add_theme_font_size_override("font_size", 22)
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "Lukk"
	close_btn.pressed.connect(_on_close_clicked)
	header.add_child(close_btn)
	root.add_child(header)

	var save_row := HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 8)
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "Navn på bygget..."
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_row.add_child(_name_edit)

	var save_btn := Button.new()
	save_btn.text = "Lagre blåkopi"
	save_btn.pressed.connect(_on_save_clicked)
	save_row.add_child(save_btn)
	root.add_child(save_row)

	var list_scroll := ScrollContainer.new()
	list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_scroll.custom_minimum_size = Vector2(0, 170)
	root.add_child(list_scroll)

	_list_vbox = VBoxContainer.new()
	_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_vbox.add_theme_constant_override("separation", 6)
	list_scroll.add_child(_list_vbox)

	var share_label := Label.new()
	share_label.text = "Delbar blåkopi-kode:"
	share_label.add_theme_color_override("font_color", Color("#2c1a0e"))
	root.add_child(share_label)

	var code_row := HBoxContainer.new()
	code_row.add_theme_constant_override("separation", 8)
	_code_edit = LineEdit.new()
	_code_edit.placeholder_text = "Lim inn eller eksporter kode..."
	_code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	code_row.add_child(_code_edit)

	var export_btn := Button.new()
	export_btn.text = "Eksporter kode"
	export_btn.pressed.connect(_on_export_clicked)
	code_row.add_child(export_btn)

	var import_btn := Button.new()
	import_btn.text = "Importer kode"
	import_btn.pressed.connect(_on_import_clicked)
	code_row.add_child(import_btn)
	root.add_child(code_row)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_color_override("font_color", Color("#5c4430"))
	root.add_child(_status_label)

func _on_save_clicked() -> void:
	var chosen_name: String = _name_edit.text.strip_edges()
	if chosen_name.is_empty():
		chosen_name = "Uten navn"
	blueprint_save_requested.emit(chosen_name)
	_status_label.text = "Lagret blåkopien «%s»!" % chosen_name
	refresh_list()

func _on_load_clicked(bp: Dictionary) -> void:
	blueprint_load_requested.emit(bp.duplicate(true))
	hide()
	modal_closed.emit()

func _on_delete_clicked(index: int) -> void:
	if GameState.delete_garage_blueprint(index):
		SaveManager.save_game(GameState.to_save_dict())
		refresh_list()

func _on_export_clicked() -> void:
	var code: String = SaveManager.export_blueprint_code(_current_build)
	_code_edit.text = code
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(code)
	_status_label.text = "Blåkopi-kode klar (kopiert til utklippstavle)!"

func _on_import_clicked() -> void:
	var restored: Dictionary = SaveManager.import_blueprint_code(_code_edit.text)
	if restored.is_empty():
		_status_label.text = "Ugyldig blåkopi-kode — sjekk at hele koden er kopiert."
		return
	blueprint_load_requested.emit(restored)
	hide()
	modal_closed.emit()

func _on_close_clicked() -> void:
	hide()
	modal_closed.emit()
