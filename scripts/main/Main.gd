extends Node

const PAPER_TEXTURE_PATH: String = "res://assets/art/ui/paper_texture.png"
const INITIAL_SCENE_PATH: String = "res://scenes/hub/Workshop.tscn"

@onready var scene_container: Node = $SceneContainer
@onready var paper_overlay: ColorRect = $PaperOverlayLayer/PaperRect

func _ready() -> void:
	var saved: Dictionary = SaveManager.load_game()
	if not saved.is_empty():
		GameState.load_from_dict(saved)

	if paper_overlay != null and paper_overlay.material is ShaderMaterial and ResourceLoader.exists(PAPER_TEXTURE_PATH):
		var mat: ShaderMaterial = paper_overlay.material as ShaderMaterial
		mat.set_shader_parameter("paper_texture", load(PAPER_TEXTURE_PATH))

	SceneManager.register_container(scene_container)
	if ResourceLoader.exists(INITIAL_SCENE_PATH):
		SceneManager.change_scene(INITIAL_SCENE_PATH)
