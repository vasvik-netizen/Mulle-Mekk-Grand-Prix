extends GutTest

func test_snap_point_accepts_matching_slot_and_rejects_mismatch() -> void:
	var sp: SnapPoint = autofree(SnapPoint.new())
	sp.accepted_slot = PartData.SlotType.WHEEL

	var wheel := PartData.new()
	wheel.slot_type = PartData.SlotType.WHEEL

	var engine := PartData.new()
	engine.slot_type = PartData.SlotType.ENGINE

	assert_true(sp.can_accept(wheel, false))
	assert_false(sp.can_accept(engine, false))
	assert_true(sp.can_accept(engine, true), "Free Mekk mode should accept any slot type")

func test_snap_point_detach_clears_slot() -> void:
	var sp: SnapPoint = autofree(SnapPoint.new())
	sp.accepted_slot = PartData.SlotType.ENGINE
	var engine := PartData.new()
	engine.id = "car_engine_mower"
	engine.slot_type = PartData.SlotType.ENGINE

	sp.attach_part(engine)
	assert_false(sp.can_accept(engine, true), "Occupied slot must reject new parts")
	var removed: PartData = sp.detach_part()
	assert_eq(removed.id, "car_engine_mower")
	assert_true(sp.can_accept(engine, false))
