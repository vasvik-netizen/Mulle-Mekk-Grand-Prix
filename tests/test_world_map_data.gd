extends GutTest

func test_all_21_pois_have_activity_quest_loot_and_secret() -> void:
	var pois: Array[Dictionary] = WorldMapData.get_all_pois()
	assert_eq(pois.size(), 21, "Expanded world map must define all 21 POIs")
	for poi in pois:
		var pid: String = String(poi.get("id", ""))
		assert_false(String(poi.get("activity_type", "")).is_empty(), "%s missing activity_type" % pid)
		assert_false(String(poi.get("quest_id", "")).is_empty(), "%s missing quest_id" % pid)
		assert_false(String(poi.get("secret_id", "")).is_empty(), "%s missing secret_id" % pid)
		var loot: Array = poi.get("loot_parts", [])
		assert_gt(loot.size(), 0, "%s must reward at least one part" % pid)

func test_car_only_tunnel_and_mining_valley_require_headlights() -> void:
	var no_lights: Dictionary = WorldMapData.can_travel_to("mining_valley", "CAR", [])
	assert_false(bool(no_lights["allowed"]))
	assert_eq(String(no_lights["reason"]), "missing_equipment")

	var with_lights: Dictionary = WorldMapData.can_travel_to("mining_valley", "CAR", ["dark_tunnel"])
	assert_true(bool(with_lights["allowed"]))

	var boat_attempt: Dictionary = WorldMapData.can_travel_to("mining_valley", "BOAT", ["dark_tunnel"])
	assert_false(bool(boat_attempt["allowed"]))
	assert_eq(String(boat_attempt["reason"]), "wrong_vehicle")

func test_boat_only_vs_seaplane_zones() -> void:
	var boat_cove: Dictionary = WorldMapData.can_travel_to("smugglers_cove", "BOAT", [])
	assert_true(bool(boat_cove["allowed"]))

	var seaplane_cove: Dictionary = WorldMapData.can_travel_to("smugglers_cove", "PLANE", [], true)
	assert_false(bool(seaplane_cove["allowed"]), "Smugglers Cove must remain boat-only")

	var plane_lighthouse: Dictionary = WorldMapData.can_travel_to("lighthouse_island", "PLANE", ["fog"], false)
	assert_false(bool(plane_lighthouse["allowed"]), "Regular plane cannot land at Lighthouse Island")

	var seaplane_lighthouse: Dictionary = WorldMapData.can_travel_to("lighthouse_island", "PLANE", ["fog"], true)
	assert_true(bool(seaplane_lighthouse["allowed"]), "Seaplane with floats can land at Lighthouse Island")

func test_plane_only_highlands_and_snow_skis() -> void:
	var car_peak: Dictionary = WorldMapData.can_travel_to("eagle_peak_airstrip", "CAR", [])
	assert_false(bool(car_peak["allowed"]))

	var plane_no_skis: Dictionary = WorldMapData.can_travel_to("weather_station", "PLANE", [])
	assert_false(bool(plane_no_skis["allowed"]))
	assert_eq(String(plane_no_skis["reason"]), "missing_equipment")

	var plane_with_skis: Dictionary = WorldMapData.can_travel_to("weather_station", "PLANE", ["snow"])
	assert_true(bool(plane_with_skis["allowed"]))
