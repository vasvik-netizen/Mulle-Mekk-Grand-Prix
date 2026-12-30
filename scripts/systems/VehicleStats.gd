class_name VehicleStats
extends RefCounted

static func evaluate(snap_points: Array[SnapPoint], category: PartData.VehicleCategory, base_part: PartData = null) -> Dictionary:
	var stats: Dictionary = {
		"weight": 0.0,
		"power": 0.0,
		"grip": 0.0,
		"aerodynamics": 0.0,
		"buoyancy": 0.0,
		"lift": 0.0,
		"fuel_capacity": 0.0,
		"fuel_burn_rate": 0.0,
		"cooling": 0.0,
		"coziness": 0.0,
		"center_of_mass": Vector3.ZERO,
		"dashboard_actions": [],
		"solved_obstacles": [],
		"mounted_part_ids": [],
		"can_launch": false,
		"mulle_feedback": ""
	}

	var counts: Dictionary = {
		"wheel": 0, "engine": 0, "hull": 0, "sail": 0, "wing": 0, "prop": 0,
		"foundation": 0, "wall": 0, "roof": 0
	}
	var weighted_pos_sum: Vector3 = Vector3.ZERO

	if base_part != null:
		_accumulate_part(stats, base_part, counts)

	for sp in snap_points:
		if sp == null or sp.mounted_part == null:
			continue
		var p: PartData = sp.mounted_part
		weighted_pos_sum += sp.position * p.weight
		_accumulate_part(stats, p, counts)

	if float(stats["weight"]) > 0.0:
		stats["center_of_mass"] = weighted_pos_sum / float(stats["weight"])

	match category:
		PartData.VehicleCategory.CAR:
			_evaluate_car(stats, counts)
		PartData.VehicleCategory.BOAT:
			_evaluate_boat(stats, counts)
		PartData.VehicleCategory.PLANE:
			_evaluate_plane(stats, counts)
		PartData.VehicleCategory.HOUSE:
			_evaluate_house(stats, counts)

	return stats

static func _accumulate_part(stats: Dictionary, part: PartData, counts: Dictionary) -> void:
	stats["weight"] = float(stats["weight"]) + part.weight
	stats["power"] = float(stats["power"]) + part.power
	stats["grip"] = float(stats["grip"]) + part.grip
	stats["aerodynamics"] = float(stats["aerodynamics"]) + part.aerodynamics
	stats["buoyancy"] = float(stats["buoyancy"]) + part.buoyancy
	stats["lift"] = float(stats["lift"]) + part.lift
	stats["fuel_capacity"] = float(stats["fuel_capacity"]) + part.fuel_capacity
	stats["fuel_burn_rate"] = float(stats["fuel_burn_rate"]) + part.fuel_burn_rate
	stats["cooling"] = float(stats["cooling"]) + part.cooling
	stats["coziness"] = float(stats["coziness"]) + part.coziness

	var mounted_ids: Array = stats["mounted_part_ids"]
	if not part.id.is_empty():
		mounted_ids.append(part.id)

	var actions: Array = stats["dashboard_actions"]
	if not part.dashboard_action_id.is_empty() and not actions.has(part.dashboard_action_id):
		actions.append(part.dashboard_action_id)

	var solved: Array = stats["solved_obstacles"]
	for obs in part.solves_obstacles:
		if not obs.is_empty() and not solved.has(obs):
			solved.append(obs)

	match part.slot_type:
		PartData.SlotType.WHEEL:
			counts["wheel"] += 1
		PartData.SlotType.ENGINE:
			counts["engine"] += 1
		PartData.SlotType.HULL:
			counts["hull"] += 1
		PartData.SlotType.SAIL:
			counts["sail"] += 1
		PartData.SlotType.WING:
			counts["wing"] += 1
		PartData.SlotType.PROPELLER:
			counts["prop"] += 1
		PartData.SlotType.FOUNDATION:
			counts["foundation"] += 1
		PartData.SlotType.WALL:
			counts["wall"] += 1
		PartData.SlotType.ROOF:
			counts["roof"] += 1

static func _evaluate_car(stats: Dictionary, counts: Dictionary) -> void:
	if int(counts["wheel"]) < 2:
		stats["mulle_feedback"] = "Uten hjul blir det dårlig med rulling, du!"
	elif int(counts["engine"]) < 1:
		stats["mulle_feedback"] = "Vi må nok skru inn en motor før vi kjører på tur."
	elif float(stats["fuel_capacity"]) <= 0.0:
		stats["mulle_feedback"] = "Hvor skal drivstoffet være? Sleng på en tank!"
	else:
		stats["can_launch"] = true
		stats["mulle_feedback"] = "Grævla fin bil! Klar til å ta en prøvetur."

static func _evaluate_boat(stats: Dictionary, counts: Dictionary) -> void:
	if int(counts["hull"]) < 1 and float(stats["buoyancy"]) < 50.0:
		stats["mulle_feedback"] = "Vi trenger et skikkelig skrog så vi ikke går til bunns!"
	elif float(stats["buoyancy"]) < float(stats["weight"]):
		stats["mulle_feedback"] = "Denne båten er for tung for skroget — den kommer til å ta inn vann!"
	elif int(counts["engine"]) < 1 and int(counts["sail"]) < 1:
		stats["mulle_feedback"] = "Sett på en motor eller et seil, ellers må vi ro hele fjorden."
	else:
		stats["can_launch"] = true
		stats["mulle_feedback"] = "Stødig skute! Buffa har allerede funnet redningsvesten."

static func _evaluate_plane(stats: Dictionary, counts: Dictionary) -> void:
	if int(counts["wing"]) < 1:
		stats["mulle_feedback"] = "Et fly uten vinger blir bare en veldig rar bil, du!"
	elif int(counts["engine"]) < 1 or (int(counts["prop"]) < 1 and float(stats["power"]) < 80.0):
		stats["mulle_feedback"] = "Vi mangler motor og propell for å komme oss i lufta."
	elif float(stats["lift"]) < float(stats["weight"]) * 0.6:
		stats["mulle_feedback"] = "For tungt for disse vingene — lett vekta eller finn større vinger!"
	else:
		stats["can_launch"] = true
		stats["mulle_feedback"] = "Klart for avgang fra rullebanen! Hold på hatten!"

static func _evaluate_house(stats: Dictionary, counts: Dictionary) -> void:
	if int(counts["foundation"]) < 1:
		stats["mulle_feedback"] = "All god husbygging begynner med en solid grunnmur."
	elif int(counts["wall"]) < 1:
		stats["mulle_feedback"] = "Nå må vi reise veggene på tunet!"
	elif int(counts["roof"]) < 1:
		stats["mulle_feedback"] = "Få på et tak før første regnbyge kommer over fjorden."
	else:
		stats["can_launch"] = true
		stats["mulle_feedback"] = "For et flott hus! Nå kan vi fyre i peisen og vise frem pokalene."
