extends Node

signal part_attached(slot_id: String, part: Resource)
signal part_removed(slot_id: String, part: Resource)
signal vehicle_stats_updated(stats: Dictionary)
signal dashboard_action_triggered(action_id: String)
signal obstacle_encountered(obstacle_id: String, world_position: Vector3)
signal minigame_finished(minigame_id: String, won: bool, reward_payload: Dictionary)
signal prop_clicked(prop_id: String, comment: String)
signal mission_updated(mission_id: String, status: String)
signal weather_changed(weather_state: Dictionary)
signal photo_captured(photo_path: String)
