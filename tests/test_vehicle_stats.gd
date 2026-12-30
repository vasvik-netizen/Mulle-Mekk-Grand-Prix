extends GutTest

func _make_snap(slot_type: PartData.SlotType, part: PartData, pos: Vector3 = Vector3.ZERO) -> SnapPoint:
	var sp := SnapPoint.new()
	sp.accepted_slot = slot_type
	sp.position = pos
	sp.mounted_part = part
	return autofree(sp)

func _make_part(id: String, slot: PartData.SlotType, weight: float, power: float = 0.0, fuel: float = 0.0, buoyancy: float = 0.0, lift: float = 0.0, action: String = "", obs: Array[String] = []) -> PartData:
	var p := PartData.new()
	p.id = id
	p.slot_type = slot
	p.weight = weight
	p.power = power
	p.fuel_capacity = fuel
	p.buoyancy = buoyancy
	p.lift = lift
	p.dashboard_action_id = action
	p.solves_obstacles = obs
	return p

func test_car_missing_wheels_cannot_launch() -> void:
	var engine := _make_part("car_engine_mower", PartData.SlotType.ENGINE, 18.0, 45.0)
	var tank := _make_part("car_fuel_jerrycan", PartData.SlotType.FUEL, 10.0, 0.0, 60.0)
	var snaps: Array[SnapPoint] = [_make_snap(PartData.SlotType.ENGINE, engine), _make_snap(PartData.SlotType.FUEL, tank)]
	var stats: Dictionary = VehicleStats.evaluate(snaps, PartData.VehicleCategory.CAR)
	assert_false(stats["can_launch"])
	assert_string_contains(stats["mulle_feedback"], "hjul")

func test_car_complete_with_tractor_and_horn_launches_and_tracks_actions() -> void:
	var w1 := _make_part("car_wheel_tractor", PartData.SlotType.WHEEL, 24.0, 0.0, 0.0, 0.0, 0.0, "", ["mud"])
	var w2 := _make_part("car_wheel_tractor", PartData.SlotType.WHEEL, 24.0, 0.0, 0.0, 0.0, 0.0, "", ["mud"])
	var eng := _make_part("car_engine_v8", PartData.SlotType.ENGINE, 55.0, 145.0)
	var tank := _make_part("car_fuel_jerrycan", PartData.SlotType.FUEL, 10.0, 0.0, 65.0)
	var horn := _make_part("car_extra_horn", PartData.SlotType.EXTRA, 4.0, 0.0, 0.0, 0.0, 0.0, "horn", ["cows"])
	var snaps: Array[SnapPoint] = [
		_make_snap(PartData.SlotType.WHEEL, w1, Vector3(-1, 0, 1)),
		_make_snap(PartData.SlotType.WHEEL, w2, Vector3(1, 0, -1)),
		_make_snap(PartData.SlotType.ENGINE, eng),
		_make_snap(PartData.SlotType.FUEL, tank),
		_make_snap(PartData.SlotType.EXTRA, horn)
	]
	var stats: Dictionary = VehicleStats.evaluate(snaps, PartData.VehicleCategory.CAR)
	assert_true(stats["can_launch"])
	assert_true(stats["solved_obstacles"].has("mud"))
	assert_true(stats["solved_obstacles"].has("cows"))
	assert_true(stats["dashboard_actions"].has("horn"))
	assert_eq(stats["weight"], 117.0)

func test_boat_sinks_if_too_heavy() -> void:
	var hull := _make_part("boat_hull_bathtub", PartData.SlotType.HULL, 32.0, 0.0, 0.0, 50.0)
	var eng := _make_part("boat_engine_heavy", PartData.SlotType.ENGINE, 80.0, 90.0)
	var snaps: Array[SnapPoint] = [_make_snap(PartData.SlotType.HULL, hull), _make_snap(PartData.SlotType.ENGINE, eng)]
	var stats: Dictionary = VehicleStats.evaluate(snaps, PartData.VehicleCategory.BOAT)
	assert_false(stats["can_launch"])
	assert_string_contains(stats["mulle_feedback"], "tung")

func test_plane_requires_wings_and_sufficient_lift() -> void:
	var wing := _make_part("plane_wing_biplane", PartData.SlotType.WING, 22.0, 0.0, 0.0, 0.0, 125.0)
	var eng := _make_part("plane_engine_radial", PartData.SlotType.ENGINE, 42.0, 150.0)
	var prop := _make_part("plane_prop_wood", PartData.SlotType.PROPELLER, 7.0, 45.0, 0.0, 0.0, 10.0)
	var snaps: Array[SnapPoint] = [
		_make_snap(PartData.SlotType.WING, wing),
		_make_snap(PartData.SlotType.ENGINE, eng),
		_make_snap(PartData.SlotType.PROPELLER, prop)
	]
	var stats: Dictionary = VehicleStats.evaluate(snaps, PartData.VehicleCategory.PLANE)
	assert_true(stats["can_launch"])

func test_house_requires_foundation_wall_and_roof() -> void:
	var f := _make_part("house_foundation_stone", PartData.SlotType.FOUNDATION, 0.0)
	var w := _make_part("house_wall_red_timber", PartData.SlotType.WALL, 0.0)
	var r := _make_part("house_roof_tiles", PartData.SlotType.ROOF, 0.0)
	var snaps: Array[SnapPoint] = [
		_make_snap(PartData.SlotType.FOUNDATION, f),
		_make_snap(PartData.SlotType.WALL, w),
		_make_snap(PartData.SlotType.ROOF, r)
	]
	var stats: Dictionary = VehicleStats.evaluate(snaps, PartData.VehicleCategory.HOUSE)
	assert_true(stats["can_launch"])
