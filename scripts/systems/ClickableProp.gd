class_name ClickableProp
extends Area3D

@export var prop_id: String = "workshop_radio"
@export var target_sprite: Sprite3D
@export var click_sfx: AudioStream
@export var mulle_lines: Array[String] = ["Der våknet den gamle traveren!"]

func _ready() -> void:
	input_event.connect(_on_input_event)

func _on_input_event(_camera: Node, event: InputEvent, _pos: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_play_bounce()
		if click_sfx != null:
			AudioManager.play_sfx(click_sfx)
		var line: String = mulle_lines.pick_random() if not mulle_lines.is_empty() else ""
		EventBus.prop_clicked.emit(prop_id, line)

func _play_bounce() -> void:
	if target_sprite == null:
		return
	var orig: Vector3 = target_sprite.scale
	var tween: Tween = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	target_sprite.scale = Vector3(orig.x * 1.15, orig.y * 0.88, orig.z)
	tween.tween_property(target_sprite, "scale", orig, 0.3)
