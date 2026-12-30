class_name CarController
extends CharacterBody3D

@export var visual_root: Node3D
@export var base_max_speed: float = 14.0
@export var base_turn_speed: float = 2.4

var stats: Dictionary = {
	"weight": 100.0,
	"power": 50.0,
	"grip": 50.0,
	"fuel_capacity": 100.0,
	"fuel_burn_rate": 1.2,
	"solved_obstacles": [],
	"dashboard_actions": []
}

var current_fuel: float = 100.0
var in_mud: bool = false
var _speed: float = 0.0
var _boost_timer: float = 0.0

func _ready() -> void:
	EventBus.dashboard_action_triggered.connect(_on_dashboard_action)

func apply_stats(new_stats: Dictionary) -> void:
	stats = new_stats.duplicate(true)
	current_fuel = maxf(10.0, float(stats.get("fuel_capacity", 100.0)))

func trigger_booster(duration: float = 2.0) -> void:
	_boost_timer = duration

func _on_dashboard_action(action_id: String) -> void:
	if action_id == "booster":
		trigger_booster(2.0)

func _physics_process(delta: float) -> void:
	var throttle: float = Input.get_axis("drive_backward", "drive_forward")
	var steer: float = Input.get_axis("steer_right", "steer_left")
	var cozy: bool = GameState.is_cozy_mode()

	var has_fuel: bool = cozy or current_fuel > 0.0
	if not has_fuel:
		throttle = 0.0

	var weight: float = maxf(20.0, float(stats.get("weight", 100.0)))
	var power: float = maxf(10.0, float(stats.get("power", 50.0)))
	var power_ratio: float = clampf(power / weight, 0.35, 2.5)

	var max_speed: float = base_max_speed * power_ratio
	if _boost_timer > 0.0:
		_boost_timer -= delta
		max_speed *= 1.65

	var solved: Array = stats.get("solved_obstacles", [])
	if in_mud and not solved.has("mud"):
		max_speed *= 0.32

	var target_speed: float = throttle * max_speed
	var accel: float = (8.0 if throttle != 0.0 else 5.0) * power_ratio
	_speed = move_toward(_speed, target_speed, accel * delta)

	if absf(_speed) > 0.2:
		var dir_sign: float = 1.0 if _speed >= 0.0 else -1.0
		rotation.y += steer * base_turn_speed * dir_sign * delta

	var forward: Vector3 = -transform.basis.z
	velocity.x = forward.x * _speed
	velocity.z = forward.z * _speed
	velocity.y = -9.8 if not is_on_floor() else 0.0
	move_and_slide()

	if not cozy and absf(throttle) > 0.05:
		var burn: float = maxf(0.5, float(stats.get("fuel_burn_rate", 1.2)))
		current_fuel = maxf(0.0, current_fuel - absf(throttle) * delta * burn)

	AudioManager.update_engine_pitch(absf(_speed) / maxf(1.0, max_speed), 0.3 if in_mud else 0.0)
	_update_visual_tilt(throttle, steer, delta)

func _update_visual_tilt(throttle: float, steer: float, delta: float) -> void:
	if visual_root == null:
		return
	var com: Vector3 = stats.get("center_of_mass", Vector3.ZERO)
	var pitch_bias: float = clampf(1.0 + absf(com.z) * 0.25, 0.8, 1.5)
	var target_pitch: float = throttle * 0.06 * pitch_bias
	var target_roll: float = steer * clampf(absf(_speed) / base_max_speed, 0.0, 1.0) * 0.09
	visual_root.rotation.x = lerpf(visual_root.rotation.x, target_pitch, delta * 8.0)
	visual_root.rotation.z = lerpf(visual_root.rotation.z, target_roll, delta * 8.0)
