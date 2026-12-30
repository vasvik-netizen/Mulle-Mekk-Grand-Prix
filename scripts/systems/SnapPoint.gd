@tool
class_name SnapPoint
extends Marker3D

const DEFAULT_PIXEL_SIZE: float = 0.005
const PAINT_SHADER_PATH: String = "res://shaders/paint_tint.gdshader"

@export var slot_id: String = "wheel_front_left"
@export var accepted_slot: PartData.SlotType = PartData.SlotType.WHEEL
@export var highlight_sprite: Sprite3D
@export var visual_scale: Vector3 = Vector3.ONE
@export var z_layer_offset: float = 0.0

var mounted_part: PartData = null
var mounted_sprite: Sprite3D = null
var paint_color: Color = Color.WHITE

func _ready() -> void:
	if not Engine.is_editor_hint() and highlight_sprite != null:
		highlight_sprite.visible = false

func can_accept(part: PartData, free_mekk_mode: bool = false) -> bool:
	if part == null or mounted_part != null:
		return false
	return free_mekk_mode or part.slot_type == accepted_slot

func set_highlight(active: bool) -> void:
	if highlight_sprite != null:
		highlight_sprite.visible = active

func attach_part(part: PartData, color: Color = Color.WHITE, silent: bool = false) -> void:
	if part == null:
		return
	mounted_part = part
	paint_color = color
	set_highlight(false)

	if mounted_sprite != null:
		mounted_sprite.queue_free()

	mounted_sprite = Sprite3D.new()
	mounted_sprite.texture = part.texture
	mounted_sprite.pixel_size = DEFAULT_PIXEL_SIZE
	mounted_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	mounted_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	mounted_sprite.shaded = true
	mounted_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mounted_sprite.position = Vector3(0.0, 0.0, z_layer_offset)
	if is_inside_tree():
		mounted_sprite.scale = Vector3(visual_scale.x * 1.22, visual_scale.y * 0.78, visual_scale.z)
	else:
		mounted_sprite.scale = visual_scale
	add_child(mounted_sprite)

	if part.paintable and not color.is_equal_approx(Color.WHITE):
		apply_paint(color)

	if is_inside_tree():
		var tween: Tween = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(mounted_sprite, "scale", visual_scale, 0.35)

	if not silent:
		EventBus.part_attached.emit(slot_id, part)

func detach_part(silent: bool = false) -> PartData:
	if mounted_part == null:
		return null
	var removed: PartData = mounted_part
	mounted_part = null
	paint_color = Color.WHITE
	if mounted_sprite != null:
		mounted_sprite.queue_free()
		mounted_sprite = null
	if not silent:
		EventBus.part_removed.emit(slot_id, removed)
	return removed

func apply_paint(color: Color) -> void:
	if mounted_part == null or mounted_sprite == null or not mounted_part.paintable:
		return
	paint_color = color
	if color.is_equal_approx(Color.WHITE):
		mounted_sprite.material_override = null
		mounted_sprite.modulate = Color.WHITE
		return
	if ResourceLoader.exists(PAINT_SHADER_PATH):
		var mat := ShaderMaterial.new()
		mat.shader = load(PAINT_SHADER_PATH) as Shader
		mat.set_shader_parameter("albedo_tex", mounted_part.texture)
		mat.set_shader_parameter("paint_color", color)
		mounted_sprite.material_override = mat
	else:
		mounted_sprite.modulate = color
