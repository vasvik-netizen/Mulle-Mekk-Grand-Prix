extends Node3D

## Coordinates the 2.5D Workshop hub, VehicleBuilder, DragDrop3D,
## clickable characters, and workshop UI panels.

@onready var vehicle_builder: VehicleBuilder = $VehicleBuilder
@onready var drag_drop: DragDrop3D = $DragDrop3D
@onready var ui_layer: CanvasLayer = $UILayer

var _active_paint_color: Color = Color.WHITE
var _parts_tray: Node = null
var _workshop_hud: Node = null

func _ready() -> void:
	drag_drop.chassis_target_pos = vehicle_builder.get_chassis_world_position()
	drag_drop.register_snap_points(vehicle_builder.get_snap_points())
	drag_drop.paint_target_clicked.connect(_on_paint_target_clicked)

	var saved_car: Dictionary = GameState.get_active_build("car")
	vehicle_builder.restore_from_build(saved_car)
	drag_drop.register_snap_points(vehicle_builder.get_snap_points())

	_parts_tray = ui_layer.get_node_or_null("PartsTray")
	if _parts_tray != null:
		if _parts_tray.has_signal("part_drag_requested"):
			_parts_tray.connect("part_drag_requested", Callable(self, "_on_part_drag_requested"))
		if _parts_tray.has_signal("chassis_selected"):
			_parts_tray.connect("chassis_selected", Callable(self, "_on_chassis_selected"))

	_workshop_hud = ui_layer.get_node_or_null("WorkshopHUD")
	if _workshop_hud != null:
		if _workshop_hud.has_signal("paint_mode_changed"):
			_workshop_hud.connect("paint_mode_changed", Callable(self, "_on_paint_mode_changed"))
		if _workshop_hud.has_signal("paint_all_requested"):
			_workshop_hud.connect("paint_all_requested", Callable(self, "_on_paint_all_requested"))
		if _workshop_hud.has_signal("plate_text_changed"):
			_workshop_hud.connect("plate_text_changed", Callable(self, "_on_plate_text_changed"))
		if _workshop_hud.has_signal("clear_parts_requested"):
			_workshop_hud.connect("clear_parts_requested", Callable(self, "_on_clear_parts_requested"))
		if _workshop_hud.has_signal("blueprint_load_requested"):
			_workshop_hud.connect("blueprint_load_requested", Callable(self, "_on_blueprint_load_requested"))
		if _workshop_hud.has_signal("settings_changed"):
			_workshop_hud.connect("settings_changed", Callable(self, "_on_settings_changed"))
		if _workshop_hud.has_signal("launch_requested"):
			_workshop_hud.connect("launch_requested", Callable(self, "_on_launch_requested"))
		if _workshop_hud.has_method("sync_initial_state"):
			_workshop_hud.call("sync_initial_state", vehicle_builder.get_plate_text(), vehicle_builder.get_current_stats())

func _on_part_drag_requested(part: PartData) -> void:
	drag_drop.start_drag(part)

func _on_chassis_selected(part: PartData) -> void:
	if part == null:
		return
	var chassis: ChassisData = PartRegistry.get_chassis(part.id)
	if chassis == null:
		return
	var prev_build: Dictionary = vehicle_builder.export_build_dict()
	prev_build["chassis_id"] = chassis.id
	vehicle_builder.restore_from_build(prev_build)
	drag_drop.chassis_target_pos = vehicle_builder.get_chassis_world_position()
	drag_drop.register_snap_points(vehicle_builder.get_snap_points())

func _on_paint_mode_changed(active: bool, color: Color) -> void:
	_active_paint_color = color
	drag_drop.paint_mode = active

func _on_paint_target_clicked(slot_id: String) -> void:
	vehicle_builder.apply_paint_to_slot(slot_id, _active_paint_color)

func _on_paint_all_requested(color: Color) -> void:
	_active_paint_color = color
	vehicle_builder.apply_paint_to_all_paintable(color)

func _on_plate_text_changed(text: String) -> void:
	vehicle_builder.set_plate_text(text)

func _on_clear_parts_requested() -> void:
	drag_drop.cancel_drag()
	vehicle_builder.clear_all_parts()

func _on_blueprint_load_requested(build_dict: Dictionary) -> void:
	drag_drop.cancel_drag()
	vehicle_builder.restore_from_build(build_dict)
	drag_drop.chassis_target_pos = vehicle_builder.get_chassis_world_position()
	drag_drop.register_snap_points(vehicle_builder.get_snap_points())
	if _workshop_hud != null and _workshop_hud.has_method("sync_initial_state"):
		_workshop_hud.call("sync_initial_state", vehicle_builder.get_plate_text(), vehicle_builder.get_current_stats())

func _on_settings_changed() -> void:
	if _parts_tray != null and _parts_tray.has_method("refresh_parts"):
		_parts_tray.call("refresh_parts")
	SaveManager.save_game(GameState.to_save_dict())

func _on_launch_requested() -> void:
	var stats: Dictionary = vehicle_builder.evaluate_and_emit()
	if not bool(stats.get("can_launch", false)):
		return
	SaveManager.save_game(GameState.to_save_dict())
	if ResourceLoader.exists("res://scenes/world/OpenWorld.tscn"):
		SceneManager.change_scene("res://scenes/world/OpenWorld.tscn")
	else:
		EventBus.prop_clicked.emit("workshop_launch", "Fin bil! Testkjøring på bygdeveien kommer i Fase 2!")
