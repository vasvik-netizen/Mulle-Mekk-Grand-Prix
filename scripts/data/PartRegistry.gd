class_name PartRegistry
extends RefCounted

## Static loader and cache for PartData and ChassisData resources.

const CATALOG_PATH: String = "res://data/parts/starter_parts_catalog.json"
const CHASSIS_DIR: String = "res://data/chassis"
const PART_DIRS: Dictionary = {
	PartData.VehicleCategory.CAR: "res://data/parts/car",
	PartData.VehicleCategory.BOAT: "res://data/parts/boat",
	PartData.VehicleCategory.PLANE: "res://data/parts/plane",
	PartData.VehicleCategory.HOUSE: "res://data/parts/house"
}

static var _parts_by_id: Dictionary = {}

static func clear_cache() -> void:
	_parts_by_id = {}

static func load_all_parts() -> Dictionary:
	if not _parts_by_id.is_empty():
		return _parts_by_id

	_load_from_catalog()
	for cat_key in PART_DIRS.keys():
		_scan_part_dir(String(PART_DIRS[cat_key]))

	return _parts_by_id

static func get_part(part_id: String) -> PartData:
	if part_id.is_empty():
		return null
	var all_parts: Dictionary = load_all_parts()
	var item: Variant = all_parts.get(part_id, null)
	return item as PartData if item is PartData else null

static func get_parts_by_category(category: PartData.VehicleCategory) -> Array[PartData]:
	var all_parts: Dictionary = load_all_parts()
	var result: Array[PartData] = []
	var ids: Array = all_parts.keys()
	ids.sort()
	for raw_id in ids:
		var part: PartData = all_parts[raw_id] as PartData
		if part != null and part.category == category:
			result.append(part)
	return result

static func get_unlocked_parts(category: PartData.VehicleCategory, free_mekk_mode: bool = false) -> Array[PartData]:
	var all_parts: Dictionary = load_all_parts()
	var result: Array[PartData] = []
	var unlocked: Array[String] = GameState.unlocked_parts
	var ids: Array = all_parts.keys()
	ids.sort()
	for raw_id in ids:
		var part_id: String = String(raw_id)
		if not unlocked.has(part_id):
			continue
		var part: PartData = all_parts[part_id] as PartData
		if part == null:
			continue
		if part.category == category:
			result.append(part)
		elif free_mekk_mode and category != PartData.VehicleCategory.HOUSE and part.category != PartData.VehicleCategory.HOUSE:
			result.append(part)
	return result

static func get_chassis(chassis_id: String) -> ChassisData:
	if chassis_id.is_empty():
		return null
	var path: String = "%s/%s.tres" % [CHASSIS_DIR, chassis_id]
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	return res as ChassisData if res is ChassisData else null

static func _load_from_catalog() -> void:
	if not FileAccess.file_exists(CATALOG_PATH):
		return
	var file: FileAccess = FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Array):
		return
	for entry in parsed:
		if not (entry is Dictionary):
			continue
		var part_id: String = String(entry.get("id", ""))
		var cat_name: String = String(entry.get("category", "")).to_lower()
		if part_id.is_empty() or cat_name.is_empty():
			continue
		var res_path: String = "res://data/parts/%s/%s.tres" % [cat_name, part_id]
		_register_part_resource(res_path)

static func _scan_part_dir(dir_path: String) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while not file_name.is_empty():
		if not dir.current_is_dir():
			var cleaned: String = file_name.trim_suffix(".remap")
			if cleaned.ends_with(".tres"):
				_register_part_resource("%s/%s" % [dir_path, cleaned])
		file_name = dir.get_next()
	dir.list_dir_end()

static func _register_part_resource(res_path: String) -> void:
	if not ResourceLoader.exists(res_path):
		return
	var res: Resource = load(res_path)
	if res is PartData:
		var part: PartData = res as PartData
		if not part.id.is_empty() and not _parts_by_id.has(part.id):
			_parts_by_id[part.id] = part
