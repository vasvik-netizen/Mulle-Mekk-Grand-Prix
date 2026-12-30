extends Node

const DEFAULT_SAVE_PATH: String = "user://save_slot_1.json"
const SCHEMA_VERSION: int = 1

func save_game(state_data: Dictionary, save_path: String = DEFAULT_SAVE_PATH) -> bool:
	var payload: Dictionary = state_data.duplicate(true)
	payload["schema_version"] = SCHEMA_VERSION

	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Could not open save file for writing: %s" % save_path)
		return false

	file.store_string(JSON.stringify(payload, "\t"))
	return true

func load_game(save_path: String = DEFAULT_SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(save_path):
		return {}

	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_error("SaveManager: Could not open save file for reading: %s" % save_path)
		return {}

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed
	return {}

func export_blueprint_code(blueprint: Dictionary) -> String:
	var raw_json: String = JSON.stringify(blueprint)
	return Marshalls.utf8_to_base64(raw_json)

func import_blueprint_code(code: String) -> Dictionary:
	var cleaned: String = code.strip_edges()
	if cleaned.is_empty():
		return {}
	var regex := RegEx.new()
	regex.compile("^[A-Za-z0-9+/=\r\n]+$")
	if regex.search(cleaned) == null or (cleaned.length() % 4) != 0:
		return {}
	var decoded: String = Marshalls.base64_to_utf8(cleaned)
	if decoded.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(decoded)
	if parsed is Dictionary:
		return parsed
	return {}
