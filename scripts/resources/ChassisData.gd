class_name ChassisData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var category: PartData.VehicleCategory = PartData.VehicleCategory.CAR
@export var base_part: PartData
@export var snap_definitions: Array[Dictionary] = []
