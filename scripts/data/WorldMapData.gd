class_name WorldMapData
extends RefCounted

## Data-first POI and travel-barrier helper for kart_verdenskart_v3_utvidet.jpg.
## Loads all 21 POIs, activities, quests, loot and Fog-of-War zones from JSON.

const CATALOG_PATH: String = "res://data/world/poi_catalog.json"

static var _cache: Dictionary = {}

static func _load_catalog() -> Dictionary:
	if not _cache.is_empty():
		return _cache
	if not FileAccess.file_exists(CATALOG_PATH):
		push_error("WorldMapData: Missing POI catalog at %s" % CATALOG_PATH)
		return {}
	var file: FileAccess = FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_cache = parsed
	return _cache

static func clear_cache() -> void:
	_cache = {}

static func get_map_texture_path() -> String:
	var data: Dictionary = _load_catalog()
	return String(data.get("map_texture", "res://assets/art/ui/kart_verdenskart_v3_utvidet.jpg"))

static func get_fog_zones() -> Dictionary:
	var data: Dictionary = _load_catalog()
	var zones: Variant = data.get("fog_zones", {})
	return zones if zones is Dictionary else {}

static func get_all_pois() -> Array[Dictionary]:
	var data: Dictionary = _load_catalog()
	var result: Array[Dictionary] = []
	var raw_pois: Variant = data.get("pois", [])
	if raw_pois is Array:
		for item in raw_pois:
			if item is Dictionary:
				result.append(item)
	return result

static func get_poi(poi_id: String) -> Dictionary:
	for poi in get_all_pois():
		if String(poi.get("id", "")) == poi_id:
			return poi
	return {}

static func get_poi_map_pos(poi_id: String) -> Vector2:
	var poi: Dictionary = get_poi(poi_id)
	var coords: Variant = poi.get("map_pos", [0.5, 0.5])
	if coords is Array and coords.size() >= 2:
		return Vector2(float(coords[0]), float(coords[1]))
	return Vector2(0.5, 0.5)

static func get_pois_for_mode(vehicle_mode: String, has_floats: bool = false) -> Array[Dictionary]:
	var effective_mode: String = "SEAPLANE" if (vehicle_mode == "PLANE" and has_floats) else vehicle_mode
	var matched: Array[Dictionary] = []
	for poi in get_all_pois():
		var allowed: Array = poi.get("allowed_modes", [])
		if allowed.has(vehicle_mode) or allowed.has(effective_mode):
			matched.append(poi)
	return matched

static func can_travel_to(
	poi_id: String,
	vehicle_mode: String,
	solved_obstacles: Array,
	has_floats: bool = false
) -> Dictionary:
	var poi: Dictionary = get_poi(poi_id)
	if poi.is_empty():
		return {"allowed": false, "reason": "unknown_poi"}

	var effective_mode: String = "SEAPLANE" if (vehicle_mode == "PLANE" and has_floats) else vehicle_mode
	var allowed: Array = poi.get("allowed_modes", [])
	if not (allowed.has(vehicle_mode) or allowed.has(effective_mode)):
		return {
			"allowed": false,
			"reason": "wrong_vehicle",
			"required_modes": allowed
		}

	var missing_obstacles: Array[String] = []
	var req_list: Array = poi.get("required_obstacles", [])
	for req in req_list:
		var req_str: String = String(req)
		if not solved_obstacles.has(req_str):
			missing_obstacles.append(req_str)

	if not missing_obstacles.is_empty():
		return {
			"allowed": false,
			"reason": "missing_equipment",
			"missing_obstacles": missing_obstacles
		}

	return {"allowed": true, "reason": "ok", "poi": poi}

static func get_poi_progress(
	poi_id: String,
	completed_missions: Array,
	discovered_secrets: Array
) -> Dictionary:
	var poi: Dictionary = get_poi(poi_id)
	if poi.is_empty():
		return {"quest_done": false, "secret_found": false, "completed": false}
	var q_done: bool = completed_missions.has(String(poi.get("quest_id", "")))
	var s_found: bool = discovered_secrets.has(String(poi.get("secret_id", "")))
	return {
		"quest_done": q_done,
		"secret_found": s_found,
		"completed": q_done and s_found
	}
