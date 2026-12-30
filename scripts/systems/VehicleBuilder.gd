class_name VehicleBuilder
extends Node3D

## Spawns a chassis Sprite3D with SnapPoint nodes, evaluates VehicleStats,
## persists active builds to GameState/SaveManager, and manages paint colors.

const DEFAULT_PIXEL_SIZE: float = 0.005
const SNAP_RING_TEXTURE: String = "res://assets/art/ui/ui_snap_ring_green.png"
const PAINT_SHADER_PATH: String = "res://shaders/paint_tint.gdshader"
const SFX_ATTACH: String = "res://assets/audio/sfx/part_attach_thud.wav"
const SFX_DETACH: String = "res://assets/audio/sfx/part_detach_pop.wav"
const SFX_PAINT: String = "res://assets/audio/sfx/paint_spray.wav"

@export var chassis_data: ChassisData
@export var category: PartData.VehicleCategory = PartData.VehicleCategory.CAR
@export var chassis_offset: Vector3 = Vector3(0.0, 0.72, 0.0)
@export var chassis_scale: Vector3 = Vector3(1.55, 1.55, 1.0)
@export var auto_save: bool = true

var _chassis_sprite: Sprite3D = null
var _chassis_color: Color = Color.WHITE
var _snap_points: Array[SnapPoint] = []
var _snap_by_id: Dictionary = {}
var _current_stats: Dictionary = {}
var _build_name: String = "Gule Lynet"
var _plate_text: String = "MULLE 1"
var _is_restoring: bool = false

func _ready() -> void:
	if not EventBus.part_attached.is_connected(_on_part_attached):
		EventBus.part_attached.connect(_on_part_attached)
	if not EventBus.part_removed.is_connected(_on_part_removed):
		EventBus.part_removed.connect(_on_part_removed)
	if chassis_data != null:
		setup_chassis(chassis_data)

func setup_chassis(new_chassis: ChassisData) -> void:
	_clear_chassis_nodes()
	chassis_data = new_chassis
	if chassis_data == null:
		evaluate_and_emit()
		return

	category = chassis_data.category
	_chassis_color = Color.WHITE

	if chassis_data.base_part != null and chassis_data.base_part.texture != null:
		_chassis_sprite = Sprite3D.new()
		_chassis_sprite.name = "ChassisSprite"
		_chassis_sprite.texture = chassis_data.base_part.texture
		_chassis_sprite.pixel_size = DEFAULT_PIXEL_SIZE
		_chassis_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
		_chassis_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_chassis_sprite.shaded = true
		_chassis_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		_chassis_sprite.position = chassis_offset
		_chassis_sprite.scale = chassis_scale
		add_child(_chassis_sprite)

	var ring_tex: Texture2D = null
	if ResourceLoader.exists(SNAP_RING_TEXTURE):
		ring_tex = load(SNAP_RING_TEXTURE) as Texture2D

	for raw_def in chassis_data.snap_definitions:
		if not (raw_def is Dictionary):
			continue
		var def: Dictionary = raw_def
		var sp := SnapPoint.new()
		var sid: String = String(def.get("slot_id", "slot"))
		sp.name = "Snap_%s" % sid
		sp.slot_id = sid
		sp.accepted_slot = int(def.get("slot_type", PartData.SlotType.EXTRA)) as PartData.SlotType
		sp.position = def.get("position", Vector3.ZERO) as Vector3
		sp.visual_scale = def.get("visual_scale", Vector3.ONE) as Vector3
		sp.z_layer_offset = float(def.get("z_layer_offset", 0.02))

		if ring_tex != null:
			var ring := Sprite3D.new()
			ring.name = "HighlightRing"
			ring.texture = ring_tex
			ring.pixel_size = DEFAULT_PIXEL_SIZE
			ring.position = Vector3(0.0, 0.0, 0.12)
			ring.scale = Vector3(0.55, 0.55, 1.0)
			ring.modulate = Color(1.0, 1.0, 1.0, 0.85)
			ring.shaded = false
			ring.visible = false
			sp.add_child(ring)
			sp.highlight_sprite = ring

		add_child(sp)
		_snap_points.append(sp)
		_snap_by_id[sid] = sp

	evaluate_and_emit()

func evaluate_and_emit() -> Dictionary:
	var base: PartData = chassis_data.base_part if chassis_data != null else null
	_current_stats = VehicleStats.evaluate(_snap_points, category, base)
	EventBus.vehicle_stats_updated.emit(_current_stats)
	return _current_stats

func export_build_dict() -> Dictionary:
	var slots_dict: Dictionary = {}
	var colors_dict: Dictionary = {}
	if not _chassis_color.is_equal_approx(Color.WHITE):
		colors_dict["chassis"] = _chassis_color.to_html(false)
	for sp in _snap_points:
		if sp.mounted_part != null:
			slots_dict[sp.slot_id] = sp.mounted_part.id
			if not sp.paint_color.is_equal_approx(Color.WHITE):
				colors_dict[sp.slot_id] = sp.paint_color.to_html(false)
	return {
		"name": _build_name,
		"chassis_id": chassis_data.id if chassis_data != null else "",
		"plate_text": _plate_text,
		"slots": slots_dict,
		"slot_colors": colors_dict
	}

func restore_from_build(build_dict: Dictionary) -> void:
	_is_restoring = true
	_build_name = String(build_dict.get("name", _build_name))
	_plate_text = String(build_dict.get("plate_text", _plate_text))

	var target_chassis_id: String = String(build_dict.get("chassis_id", ""))
	if not target_chassis_id.is_empty():
		var current_id: String = chassis_data.id if chassis_data != null else ""
		if target_chassis_id != current_id:
			var next_chassis: ChassisData = PartRegistry.get_chassis(target_chassis_id)
			if next_chassis != null:
				setup_chassis(next_chassis)

	for sp in _snap_points:
		sp.detach_part(true)

	var raw_colors: Variant = build_dict.get("slot_colors", {})
	var colors_dict: Dictionary = raw_colors as Dictionary if raw_colors is Dictionary else {}
	var chassis_hex: String = String(colors_dict.get("chassis", ""))
	if not chassis_hex.is_empty():
		_apply_chassis_paint(Color.from_string(chassis_hex, Color.WHITE))
	else:
		_apply_chassis_paint(Color.WHITE)

	var raw_slots: Variant = build_dict.get("slots", {})
	var slots_dict: Dictionary = raw_slots as Dictionary if raw_slots is Dictionary else {}
	for raw_slot_id in slots_dict.keys():
		var sid: String = String(raw_slot_id)
		if not _snap_by_id.has(sid):
			continue
		var part: PartData = PartRegistry.get_part(String(slots_dict[raw_slot_id]))
		if part == null:
			continue
		var slot_color: Color = Color.WHITE
		var hex: String = String(colors_dict.get(sid, ""))
		if not hex.is_empty():
			slot_color = Color.from_string(hex, Color.WHITE)
		var sp: SnapPoint = _snap_by_id[sid] as SnapPoint
		sp.attach_part(part, slot_color, true)

	_is_restoring = false
	evaluate_and_emit()
	_sync_to_game_state(false)

func apply_paint_to_slot(slot_id: String, color: Color, play_sfx: bool = true) -> bool:
	var painted: bool = false
	if slot_id == "chassis":
		painted = _apply_chassis_paint(color)
	elif _snap_by_id.has(slot_id):
		var sp: SnapPoint = _snap_by_id[slot_id] as SnapPoint
		if sp.mounted_part != null and sp.mounted_part.paintable:
			sp.apply_paint(color)
			painted = true
	if painted:
		if play_sfx:
			_play_sfx_path(SFX_PAINT)
		_sync_to_game_state()
	return painted

func apply_paint_to_all_paintable(color: Color) -> int:
	var count: int = 0
	if _apply_chassis_paint(color):
		count += 1
	for sp in _snap_points:
		if sp.mounted_part != null and sp.mounted_part.paintable:
			sp.apply_paint(color)
			count += 1
	if count > 0:
		_play_sfx_path(SFX_PAINT)
		_sync_to_game_state()
	return count

func set_plate_text(text: String) -> void:
	_plate_text = text.strip_edges().to_upper().substr(0, 10)
	_sync_to_game_state()

func set_build_name(new_name: String) -> void:
	var cleaned: String = new_name.strip_edges()
	if not cleaned.is_empty():
		_build_name = cleaned
		_sync_to_game_state()

func clear_all_parts() -> void:
	_is_restoring = true
	for sp in _snap_points:
		sp.detach_part(true)
	_apply_chassis_paint(Color.WHITE)
	_is_restoring = false
	evaluate_and_emit()
	_sync_to_game_state()

func get_category_key() -> String:
	match category:
		PartData.VehicleCategory.BOAT:
			return "boat"
		PartData.VehicleCategory.PLANE:
			return "plane"
		PartData.VehicleCategory.HOUSE:
			return "house"
		_:
			return "car"

func get_snap_points() -> Array[SnapPoint]:
	return _snap_points

func get_snap_point(slot_id: String) -> SnapPoint:
	return _snap_by_id.get(slot_id, null) as SnapPoint

func get_current_stats() -> Dictionary:
	return _current_stats

func get_chassis_color() -> Color:
	return _chassis_color

func get_plate_text() -> String:
	return _plate_text

func get_build_name() -> String:
	return _build_name

func get_chassis_world_position() -> Vector3:
	return global_position + chassis_offset

func _apply_chassis_paint(color: Color) -> bool:
	if chassis_data == null or chassis_data.base_part == null or not chassis_data.base_part.paintable:
		return false
	_chassis_color = color
	if _chassis_sprite == null:
		return true
	if color.is_equal_approx(Color.WHITE):
		_chassis_sprite.material_override = null
		_chassis_sprite.modulate = Color.WHITE
		return true
	if ResourceLoader.exists(PAINT_SHADER_PATH):
		var mat := ShaderMaterial.new()
		mat.shader = load(PAINT_SHADER_PATH) as Shader
		mat.set_shader_parameter("albedo_tex", chassis_data.base_part.texture)
		mat.set_shader_parameter("paint_color", color)
		_chassis_sprite.material_override = mat
	else:
		_chassis_sprite.modulate = color
	return true

func _clear_chassis_nodes() -> void:
	if _chassis_sprite != null:
		_chassis_sprite.queue_free()
		_chassis_sprite = null
	for sp in _snap_points:
		if is_instance_valid(sp):
			sp.queue_free()
	_snap_points.clear()
	_snap_by_id.clear()

func _on_part_attached(slot_id: String, _part: Resource) -> void:
	if _is_restoring or not _snap_by_id.has(slot_id):
		return
	_play_sfx_path(SFX_ATTACH)
	evaluate_and_emit()
	_sync_to_game_state()

func _on_part_removed(slot_id: String, _part: Resource) -> void:
	if _is_restoring or not _snap_by_id.has(slot_id):
		return
	_play_sfx_path(SFX_DETACH)
	evaluate_and_emit()
	_sync_to_game_state()

func _sync_to_game_state(persist_disk: bool = true) -> void:
	GameState.set_active_build(get_category_key(), export_build_dict())
	if persist_disk and auto_save:
		SaveManager.save_game(GameState.to_save_dict())

func _play_sfx_path(path: String) -> void:
	if is_inside_tree() and ResourceLoader.exists(path):
		AudioManager.play_sfx(load(path) as AudioStream)
