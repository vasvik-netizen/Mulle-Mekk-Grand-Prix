class_name PartData
extends Resource

enum VehicleCategory { CAR, BOAT, PLANE, HOUSE }
enum SlotType {
	CHASSIS, WHEEL, ENGINE, BODY, FUEL, STEERING,
	HULL, SAIL, RUDDER, WING, TAIL, PROPELLER,
	FOUNDATION, WALL, ROOF, CHIMNEY, GARDEN, EXTRA
}
enum FuelType { NONE, PETROL, ELECTRIC, STEAM, WIND }

@export_group("Identity")
@export var id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var category: VehicleCategory = VehicleCategory.CAR
@export var slot_type: SlotType = SlotType.EXTRA
@export var texture: Texture2D
@export var icon_texture: Texture2D
@export var paintable: bool = false
@export var requires_repair: bool = false
@export var blueprint_key_part: bool = false

@export_group("Physics & Performance")
@export var weight: float = 10.0
@export var power: float = 0.0
@export var grip: float = 0.0
@export var aerodynamics: float = 0.0
@export var buoyancy: float = 0.0
@export var lift: float = 0.0
@export var fuel_type: FuelType = FuelType.NONE
@export var fuel_capacity: float = 0.0
@export var fuel_burn_rate: float = 0.0
@export var cooling: float = 0.0
@export var coziness: float = 0.0

@export_group("Interaction & Charm")
@export var dashboard_action_id: String = ""
@export var solves_obstacles: Array[String] = []
@export var engine_loop_sfx: AudioStream
@export var attach_sfx: AudioStream
@export_multiline var mulle_comment: String = "Se der ja, den satt som støpt!"
