extends Node

var _active_minigame: Node = null

func change_scene(scene_path: String) -> Error:
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: Scene not found: %s" % scene_path)
		return ERR_FILE_NOT_FOUND
	close_minigame()
	return get_tree().change_scene_to_file(scene_path)

func open_minigame(scene_path: String, context: Dictionary = {}) -> Node:
	close_minigame()
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: Minigame scene not found: %s" % scene_path)
		return null
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		return null
	var instance: Node = packed.instantiate()
	instance.process_mode = Node.PROCESS_MODE_ALWAYS
	if instance.has_method("configure"):
		instance.call("configure", context)
	get_tree().root.add_child(instance)
	get_tree().paused = true
	_active_minigame = instance
	return instance

func close_minigame() -> void:
	if _active_minigame != null and is_instance_valid(_active_minigame):
		_active_minigame.queue_free()
	_active_minigame = null
	get_tree().paused = false
