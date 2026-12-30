extends GutTest

const TEST_SAVE: String = "user://test_vehicle_builder_gut.json"

var _original_state: Dictionary = {}

func before_each() -> void:
	_original_state = GameState.to_save_dict()
	PartRegistry.clear_cache()

func after_each() -> void:
	GameState.load_from_dict(_original_state)
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))

func _make_builder() -> VehicleBuilder:
	var builder := VehicleBuilder.new()
	builder.auto_save = false
	builder.chassis_data = PartRegistry.get_chassis("car_chassis_rusty")
	add_child_autofree(builder)
	return builder

func test_builder_spawns_six_snap_points_from_chassis() -> void:
	var builder: VehicleBuilder = _make_builder()
	var snaps: Array[SnapPoint] = builder.get_snap_points()
	assert_eq(snaps.size(), 6)
	var expected_ids: Array[String] = ["wheel_rear", "wheel_front", "engine", "body", "fuel", "extra"]
	for sid in expected_ids:
		assert_not_null(builder.get_snap_point(sid), "Missing snap slot: %s" % sid)

func test_assembling_valid_car_updates_stats_and_can_launch() -> void:
	var builder: VehicleBuilder = _make_builder()
	watch_signals(EventBus)

	builder.get_snap_point("wheel_rear").attach_part(PartRegistry.get_part("car_wheel_barrow"))
	builder.get_snap_point("wheel_front").attach_part(PartRegistry.get_part("car_wheel_barrow"))
	builder.get_snap_point("engine").attach_part(PartRegistry.get_part("car_engine_mower"))
	builder.get_snap_point("fuel").attach_part(PartRegistry.get_part("car_fuel_jerrycan"))

	var stats: Dictionary = builder.get_current_stats()
	assert_true(bool(stats.get("can_launch", false)))
	assert_signal_emitted(EventBus, "vehicle_stats_updated")

func test_paint_plate_and_build_persist_across_save_load_roundtrip() -> void:
	var builder: VehicleBuilder = _make_builder()
	builder.get_snap_point("wheel_rear").attach_part(PartRegistry.get_part("car_wheel_barrow"))
	builder.get_snap_point("wheel_front").attach_part(PartRegistry.get_part("car_wheel_barrow"))
	builder.get_snap_point("engine").attach_part(PartRegistry.get_part("car_engine_mower"))
	builder.get_snap_point("fuel").attach_part(PartRegistry.get_part("car_fuel_jerrycan"))
	builder.get_snap_point("body").attach_part(PartRegistry.get_part("car_body_yellow_hood"))

	var red := Color("#b83b2a")
	var blue := Color("#2e6b8a")
	assert_true(builder.apply_paint_to_slot("body", red, false))
	assert_true(builder.apply_paint_to_slot("chassis", blue, false))
	builder.set_plate_text("BYGDA 7")
	builder.set_build_name("Bygderød Racer")

	var exported: Dictionary = builder.export_build_dict()
	GameState.set_active_build("car", exported)
	GameState.save_garage_blueprint(exported)
	assert_true(SaveManager.save_game(GameState.to_save_dict(), TEST_SAVE))

	GameState.saved_garage_blueprints = []
	GameState.set_active_build("car", {"name": "Empty", "slots": {}, "slot_colors": {}})

	var loaded: Dictionary = SaveManager.load_game(TEST_SAVE)
	GameState.load_from_dict(loaded)

	var fresh_builder: VehicleBuilder = _make_builder()
	fresh_builder.restore_from_build(GameState.get_active_build("car"))

	assert_eq(fresh_builder.get_plate_text(), "BYGDA 7")
	assert_eq(fresh_builder.get_build_name(), "Bygderød Racer")
	assert_eq(fresh_builder.get_snap_point("body").mounted_part.id, "car_body_yellow_hood")
	assert_eq(fresh_builder.get_snap_point("wheel_rear").mounted_part.id, "car_wheel_barrow")
	assert_eq(fresh_builder.get_snap_point("wheel_front").mounted_part.id, "car_wheel_barrow")
	assert_eq(fresh_builder.get_snap_point("engine").mounted_part.id, "car_engine_mower")
	assert_eq(fresh_builder.get_snap_point("fuel").mounted_part.id, "car_fuel_jerrycan")
	assert_eq(fresh_builder.get_snap_point("body").paint_color.to_html(false), red.to_html(false))
	assert_eq(fresh_builder.get_chassis_color().to_html(false), blue.to_html(false))
	assert_eq(GameState.saved_garage_blueprints.size(), 1)
	assert_eq(String(GameState.saved_garage_blueprints[0].get("name", "")), "Bygderød Racer")

func test_blueprint_code_roundtrip_into_builder() -> void:
	var builder: VehicleBuilder = _make_builder()
	builder.get_snap_point("body").attach_part(PartRegistry.get_part("car_body_yellow_hood"))
	builder.get_snap_point("engine").attach_part(PartRegistry.get_part("car_engine_mower"))
	builder.apply_paint_to_slot("body", Color("#e0a92b"), false)
	builder.set_plate_text("KODE 42")

	var code: String = SaveManager.export_blueprint_code(builder.export_build_dict())
	var restored_dict: Dictionary = SaveManager.import_blueprint_code(code)
	assert_false(restored_dict.is_empty())

	var fresh_builder: VehicleBuilder = _make_builder()
	fresh_builder.restore_from_build(restored_dict)
	assert_eq(fresh_builder.get_plate_text(), "KODE 42")
	assert_eq(fresh_builder.get_snap_point("body").mounted_part.id, "car_body_yellow_hood")
	assert_eq(fresh_builder.get_snap_point("engine").mounted_part.id, "car_engine_mower")
	assert_eq(fresh_builder.get_snap_point("body").paint_color.to_html(false), Color("#e0a92b").to_html(false))
