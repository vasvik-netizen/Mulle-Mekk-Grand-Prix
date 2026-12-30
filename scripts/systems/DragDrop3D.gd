class_name DragDrop3D
extends Node

const PREVIEW_PIXEL_SIZE: float = 0.005

@export var camera: Camera3D
@export var build_plane_z: float = 0.0
@export var snap_distance: float = 1.2

var _snap_points: Array[SnapPoint] = []
var _active_part: PartData = null
var _preview_sprite: Sprite3D = null
var _hovered_point: SnapPoint = null

func register_snap_points(points: Array[SnapPoint]) -> void:
	_snap_points = points

func start_drag(part: PartData) -> void:
	cancel_drag()
	if part == null:
		return
	_active_part = part

	_preview_sprite = Sprite3D.new()
	_preview_sprite.texture = part.texture
	_preview_sprite.modulate = Color(1.0, 1.0, 1.0, 0.78)
	_preview_sprite.pixel_size = PREVIEW_PIXEL_SIZE
	_preview_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	add_child(_preview_sprite)

	var free_mode: bool = GameState.is_free_mekk_mode()
	for sp in _snap_points:
		sp.set_highlight(sp.can_accept(part, free_mode))

func cancel_drag() -> void:
	if _preview_sprite != null:
		_preview_sprite.queue_free()
		_preview_sprite = null
	_active_part = null
	_hovered_point = null
	for sp in _snap_points:
		sp.set_highlight(false)

func _process(_delta: float) -> void:
	if _active_part == null or _preview_sprite == null or camera == null:
		return

	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var hit: Variant = _intersect_build_plane(mouse_pos)
	if hit == null:
		return

	var world_pos: Vector3 = hit
	_hovered_point = _find_nearest_valid_snap(world_pos)
	if _hovered_point != null:
		_preview_sprite.global_position = _hovered_point.global_position
	else:
		_preview_sprite.global_position = world_pos

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if _active_part != null:
			cancel_drag()
		else:
			_try_detach_under_mouse()
		return

	if _active_part == null:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _hovered_point != null:
			_hovered_point.attach_part(_active_part)
		cancel_drag()

func _try_detach_under_mouse() -> void:
	if camera == null:
		return
	var hit: Variant = _intersect_build_plane(get_viewport().get_mouse_position())
	if hit == null:
		return
	var world_pos: Vector3 = hit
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
