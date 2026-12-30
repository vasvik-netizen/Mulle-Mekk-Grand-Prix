class_name DialogueMatcher
extends RefCounted

const COMBOS_PATH: String = "res://data/dialogue/mulle_combos.json"

static func pick_comment(mounted_part_ids: Array, default_feedback: String, custom_rules: Array = []) -> String:
	var rules: Array = custom_rules if not custom_rules.is_empty() else _load_rules()
	for rule in rules:
		if not (rule is Dictionary):
			continue
		var required: Array = rule.get("required_parts", [])
		if required.is_empty():
			continue
		var matched: bool = true
		for req_id in required:
			if not mounted_part_ids.has(req_id):
				matched = false
				break
		if matched:
			return String(rule.get("line", default_feedback))
	return default_feedback

static func _load_rules() -> Array:
	if not FileAccess.file_exists(COMBOS_PATH):
		return []
	var file := FileAccess.open(COMBOS_PATH, FileAccess.READ)
	if file == null:
		return []
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Array:
		return parsed
	return []
