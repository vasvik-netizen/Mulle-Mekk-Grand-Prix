class_name DragDrop3D
extends Node

## Handles 3D drag-and-drop and click-to-place onto SnapPoints, right-click detach,
## and paint-brush target picking on the build plane.

signal paint_target_clicked(slot_id: String)

const PREVIEW_PIXEL_SIZE: float = 0.005
const DRAG_MOVE_THRESHOLD_PX: float = 24.0
const CHASSIS_PICK_RADIUS: float = 1.4

@export var camera: Camera3D
@export var build_plane_z: float = 0.0
@export var snap_distance: float = 1.2

var paint_mode: bool = false
var chassis_target_pos: Vector3 = Vector3(0.0, 0.72, 0.0)

var _snap_points: Array[SnapPoint] = []
var _active_part: PartData = null
var _preview_sprite: Sprite3D = null
var _hovered_point: SnapPoint = null
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_moved: bool = false

func register_snap_points(points: Array[SnapPoint]) -> void:
	_snap_points = points

func start_drag(part: PartData) -> void:
	cancel_drag()
	if part == null:
		return
	_active_part = part
	_drag_start_pos = get_viewport().get_mouse_position()
	_drag_moved = false

	_preview_sprite = Sprite3D.new()
	_preview_sprite.top_level = true
	_preview_sprite.texture = part.texture
	_preview_sprite.modulate = Color(1.0, 1.0, 1.0, 0.78)
	_preview_sprite.pixel_size = PREVIEW_PIXEL_SIZE
	_preview_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	_preview_sprite.shaded = false
	add_child(_preview_sprite)

	var free_mode: bool = GameState.is_free_mekk_mode()
	for sp in _snap_points:
		sp.set_highlight(sp.can_accept(part, free_mode))

	_update_preview_position(_drag_start_pos)

func cancel_drag() -> void:
	if _preview_sprite != null:
		_preview_sprite.queue_free()
		_preview_sprite = null
	_active_part = null
	_hovered_point = null
	_drag_moved = false
	for sp in _snap_points:
		sp.set_highlight(false)

func _process(_delta: float) -> void:
	if _active_part == null or _preview_sprite == null or camera == null:
		return
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	if mouse_pos.distance_to(_drag_start_pos) > DRAG_MOVE_THRESHOLD_PX:
		_drag_moved = true
	_update_preview_position(mouse_pos)

func _input(event: InputEvent) -> void:
	if _active_part == null:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		cancel_drag()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			cancel_drag()
			get_viewport().set_input_as_handled()
			return

		if mb.button_index == MOUSE_BUTTON_LEFT:
			if not mb.pressed:
				if _hovered_point != null:
					_hovered_point.attach_part(_active_part)
					cancel_drag()
					get_viewport().set_input_as_handled()
				elif _drag_moved:
					cancel_drag()
					get_viewport().set_input_as_handled()
			elif _hovered_point != null:
				_hovered_point.attach_part(_active_part)
				cancel_drag()
				get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if _active_part != null:
		return
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if not mb.pressed:
		return

	if mb.button_index == MOUSE_BUTTON_RIGHT:
		_try_detach_under_mouse()
	elif mb.button_index == MOUSE_BUTTON_LEFT and paint_mode:
		_try_pick_paint_target()

func _update_preview_position(screen_pos: Vector2) -> void:
	if camera == null or _preview_sprite == null:
		return
	var hit: Variant = _intersect_build_plane(screen_pos)
	if hit == null:
		return
	var world_pos: Vector3 = hit as Vector3
	_hovered_point = _find_nearest_valid_snap(world_pos)
	if _hovered_point != null:
		_preview_sprite.global_position = _hovered_point.global_position + Vector3(0.0, 0.0, 0.1)
	else:
		_preview_sprite.global_position = world_pos + Vector3(0.0, 0.0, 0.1)

func _try_detach_under_mouse() -> void:
	if camera == null:
		return
	var hit: Variant = _intersect_build_plane(get_viewport().get_mouse_position())
	if hit == null:
		return
	var world_pos: Vector3 = hit as Vector3
	var best: SnapPoint = null
	var best_dist: float = snap_distance
	for sp in _snap_points:
		if sp.mounted_part == null:
			continue
		var d: float = sp.global_position.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best = sp
	if best != null:
		best.detach_part()

func _try_pick_paint_target() -> void:
	if camera == null:
		return
	var hit: Variant = _intersect_build_plane(get_viewport().get_mouse_position())
	if hit == null:
		return
	var world_pos: Vector3 = hit as Vector3
	var best: SnapPoint = null
	var best_dist: float = snap_distance
	for sp in _snap_points:
		if sp.mounted_part == null or not sp.mounted_part.paintable:
			continue
		var d: float = sp.global_position.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best = sp
	if best != null:
		paint_target_clicked.emit(best.slot_id)
		return
	if chassis_target_pos.distance_to(world_pos) <= CHASSIS_PICK_RADIUS:
		paint_target_clicked.emit("chassis")

func _intersect_build_plane(screen_pos: Vector2) -> Variant:
	var origin: Vector3 = camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera.project_ray_normal(screen_pos)
	var plane := Plane(Vector3.BACK, build_plane_z)
	return plane.intersects_ray(origin, dir)

func _find_nearest_valid_snap(world_pos: Vector3) -> SnapPoint:
	var free_mode: bool = GameState.is_free_mekk_mode()
	var best: SnapPoint = null
	var best_dist: float = snap_distance
	for sp in _snap_points:
		if not sp.can_accept(_active_part, free_mode):
			continue
		var d: float = sp.global_position.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best = sp
	return best
