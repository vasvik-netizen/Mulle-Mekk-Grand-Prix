extends GutTest

func test_combo_rule_matches_and_falls_back() -> void:
	var rules: Array = [
		{"id": "v8_barrow", "required_parts": ["car_engine_v8", "car_wheel_barrow"], "line": "Kraftverk på trillebårhjul!"}
	]
	var hit: String = DialogueMatcher.pick_comment(["car_engine_v8", "car_wheel_barrow"], "Standard", rules)
	assert_eq(hit, "Kraftverk på trillebårhjul!")

	var miss: String = DialogueMatcher.pick_comment(["car_engine_mower"], "Standard", rules)
	assert_eq(miss, "Standard")
