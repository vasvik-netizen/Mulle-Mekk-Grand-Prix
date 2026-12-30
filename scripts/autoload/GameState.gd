extends Node

var scrap_points: int = 0
var settings: Dictionary = {
	"free_mekk_mode": false,
	"cozy_mode": false,
	"master_volume": 0.85
}
var unlocked_parts: Array[String] = [
	"car_chassis_rusty",
	"car_wheel_barrow",
	"car_engine_mower",
	"car_body_yellow_hood",
	"car_fuel_jerrycan"
]
var damaged_parts: Array[String] = []
var active_builds: Dictionary = {
	"car": {"name": "Gule Lynet", "chassis_id": "car_chassis_rusty", "plate_text": "MULLE 1", "slots": {}},
	"boat": {"name": "Sjøhesten", "chassis_id": "boat_hull_rowboat", "plate_text": "FJORD 1", "slots": {}},
	"plane": {"name": "Vindpilen", "chassis_id": "plane_fuselage_wood", "plate_text": "SKY 1", "slots": {}},
	"house": {"name": "Mulles Gård", "slots": {}, "upgrades": []}
}
var saved_garage_blueprints: Array[Dictionary] = []
var active_missions: Array[String] = ["mission_first_drive"]
var completed_missions: Array[String] = []
var trophies: Array[String] = []
var master_blueprints: Dictionary = {
	"car_il_tempo": [],
	"boat_fjord_king": [],
	"plane_sky_baron": [],
	"house_dream_farm": []
}

func _ready() -> void:
	EventBus.minigame_finished.connect(_on_minigame_finished)

func is_free_mekk_mode() -> bool:
	return bool(settings.get("free_mekk_mode", false))

func is_cozy_mode() -> bool:
	return bool(settings.get("cozy_mode", false))

func unlock_part(part_id: String) -> void:
	if not part_id.is_empty() and not unlocked_parts.has(part_id):
		unlocked_parts.append(part_id)

func add_damaged_part(part_id: String) -> void:
	if not part_id.is_empty() and not damaged_parts.has(part_id) and not unlocked_parts.has(part_id):
		damaged_parts.append(part_id)

func repair_part(part_id: String) -> bool:
	if damaged_parts.has(part_id):
		damaged_parts.erase(part_id)
		unlock_part(part_id)
		return true
	return false

func to_save_dict() -> Dictionary:
	return {
		"scrap_points": scrap_points,
		"settings": settings.duplicate(true),
		"unlocked_parts": unlocked_parts.duplicate(),
		"damaged_parts": damaged_parts.duplicate(),
		"active_builds": active_builds.duplicate(true),
		"saved_garage_blueprints": saved_garage_blueprints.duplicate(true),
		"missions": {
			"active": active_missions.duplicate(),
			"completed": completed_missions.duplicate()
		},
		"trophies": trophies.duplicate(),
		"master_blueprints": master_blueprints.duplicate(true)
	}

func load_from_dict(data: Dictionary) -> void:
	if data.is_empty():
		return
	scrap_points = int(data.get("scrap_points", 0))
	if data.has("settings") and data["settings"] is Dictionary:
		settings.merge(data["settings"], true)
	unlocked_parts = _to_string_array(data.get("unlocked_parts", unlocked_parts))
	damaged_parts = _to_string_array(data.get("damaged_parts", []))
	if data.has("active_builds") and data["active_builds"] is Dictionary:
		active_builds = data["active_builds"].duplicate(true)
	if data.has("missions") and data["missions"] is Dictionary:
		active_missions = _to_string_array(data["missions"].get("active", []))
		completed_missions = _to_string_array(data["missions"].get("completed", []))
	trophies = _to_string_array(data.get("trophies", []))
	if data.has("master_blueprints") and data["master_blueprints"] is Dictionary:
		master_blueprints = data["master_blueprints"].duplicate(true)

func _on_minigame_finished(_minigame_id: String, won: bool, reward_payload: Dictionary) -> void:
	if not won:
		return
	if reward_payload.has("scrap_points"):
		scrap_points += int(reward_payload["scrap_points"])
	if reward_payload.has("repaired_part_id"):
		repair_part(String(reward_payload["repaired_part_id"]))
	if reward_payload.has("unlocked_part_id"):
		unlock_part(String(reward_payload["unlocked_part_id"]))

func _to_string_array(raw: Variant) -> Array[String]:
	var result: Array[String] = []
	if raw is Array:
		for item in raw:
			result.append(String(item))
	return result
