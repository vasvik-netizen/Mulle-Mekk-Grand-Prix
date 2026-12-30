extends GutTest

var _original_state: Dictionary = {}

func before_each() -> void:
	_original_state = GameState.to_save_dict()
	PartRegistry.clear_cache()

func after_each() -> void:
	GameState.load_from_dict(_original_state)
	PartRegistry.clear_cache()

func test_all_40_parts_load_with_textures() -> void:
	var all_parts: Dictionary = PartRegistry.load_all_parts()
	assert_gte(all_parts.size(), 40, "Expected at least 40 PartData resources")
	for raw_id in all_parts.keys():
		var part: PartData = all_parts[raw_id] as PartData
		assert_not_null(part, "Entry %s must be a PartData" % String(raw_id))
		assert_false(part.id.is_empty(), "Part id must not be empty")
		assert_false(part.display_name.is_empty(), "Part %s display_name must not be empty" % part.id)
		assert_not_null(part.texture, "Part %s texture must load cleanly" % part.id)

func test_car_chassis_rusty_loads_with_six_snaps() -> void:
	var chassis: ChassisData = PartRegistry.get_chassis("car_chassis_rusty")
	assert_not_null(chassis, "car_chassis_rusty ChassisData must exist")
	assert_not_null(chassis.base_part, "base_part must be wired")
	assert_eq(chassis.category, PartData.VehicleCategory.CAR)
	assert_eq(chassis.snap_definitions.size(), 6)

func test_unlocked_parts_respects_free_mekk_mode() -> void:
	GameState.unlocked_parts = ["car_wheel_barrow", "boat_engine_outboard", "house_roof_tiles"]
	var normal_car: Array[PartData] = PartRegistry.get_unlocked_parts(PartData.VehicleCategory.CAR, false)
	assert_eq(normal_car.size(), 1)
	assert_eq(normal_car[0].id, "car_wheel_barrow")

	var free_car: Array[PartData] = PartRegistry.get_unlocked_parts(PartData.VehicleCategory.CAR, true)
	assert_eq(free_car.size(), 2, "Free Mekk should include boat/plane parts but not house parts")

func test_gamestate_roundtrip_preserves_blueprints_and_slot_colors() -> void:
	var build: Dictionary = {
		"name": "Fjordracer",
		"chassis_id": "car_chassis_rusty",
		"plate_text": "TEST 9",
		"slots": {"body": "car_body_yellow_hood"},
		"slot_colors": {"body": "b83b2a", "chassis": "2e6b8a"}
	}
	GameState.set_active_build("car", build)
	GameState.save_garage_blueprint(build)

	var snapshot: Dictionary = GameState.to_save_dict()
	GameState.saved_garage_blueprints = []
	GameState.set_active_build("car", {"name": "Empty", "slots": {}})

	GameState.load_from_dict(snapshot)
	var restored_car: Dictionary = GameState.get_active_build("car")
	assert_eq(String(restored_car["slot_colors"].get("body", "")), "b83b2a")
	assert_eq(String(restored_car["slot_colors"].get("chassis", "")), "2e6b8a")
	assert_eq(GameState.saved_garage_blueprints.size(), 1)
	assert_eq(String(GameState.saved_garage_blueprints[0].get("name", "")), "Fjordracer")
