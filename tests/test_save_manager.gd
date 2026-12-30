extends GutTest

const TEST_SAVE: String = "user://test_save_slot_gut.json"

func after_each() -> void:
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))

func test_save_and_load_roundtrip() -> void:
	var payload: Dictionary = {
		"scrap_points": 250,
		"unlocked_parts": ["car_chassis_rusty", "car_engine_v8"],
		"settings": {"cozy_mode": true, "free_mekk_mode": false}
	}
	assert_true(SaveManager.save_game(payload, TEST_SAVE))
	var loaded: Dictionary = SaveManager.load_game(TEST_SAVE)
	assert_eq(int(loaded.get("schema_version", 0)), SaveManager.SCHEMA_VERSION)
	assert_eq(int(loaded.get("scrap_points", 0)), 250)
	assert_true(bool(loaded["settings"]["cozy_mode"]))

func test_blueprint_export_import_and_corrupt_string() -> void:
	var bp: Dictionary = {"name": "Gule Lynet", "plate_text": "MULLE 1", "slots": {"engine": "car_engine_v8"}}
	var code: String = SaveManager.export_blueprint_code(bp)
	var restored: Dictionary = SaveManager.import_blueprint_code(code)
	assert_eq(String(restored.get("name", "")), "Gule Lynet")
	assert_eq(SaveManager.import_blueprint_code("!!!NOT_VALID_BASE64!!!"), {})
	assert_eq(SaveManager.import_blueprint_code(""), {})
