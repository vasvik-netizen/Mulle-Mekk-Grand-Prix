class_name MissionData
extends Resource

@export var id: String = ""
@export var title: String = ""
@export var giver_name: String = ""
@export_multiline var description: String = ""
@export var required_obstacle: String = ""
@export var reward_scrap: int = 50
@export var reward_parts: Array[String] = []
@export var reward_damaged_parts: Array[String] = []
@export var next_mission_id: String = ""
