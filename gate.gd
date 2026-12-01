class_name Gate extends Node3D

enum GateTypes {
	INACTIVE,
	GOOD,
	BAD
}

@export_group("Configurables")
@export var gate_size : Vector2
@export var gate_type : GateTypes
@export var gate_value : int
@export var alpha_val : float

@export_group("References")
@export var mesh_instance : MeshInstance3D
@export var label3D : Label3D

var gate_color : Color

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if gate_type == GateTypes.GOOD:
		gate_color = Color.AQUA
	elif gate_type == GateTypes.BAD:
		gate_color = Color.RED
	elif gate_type == GateTypes.INACTIVE:
		mesh_instance.visible = false
		return
		
	label3D.text = label3D.text + str(gate_value)
	
	gate_color.a = alpha_val
	
	var plane_mesh := QuadMesh.new()
	plane_mesh.size = gate_size
	
	var plane_material := StandardMaterial3D.new()
	plane_material.albedo_color = gate_color
	plane_mesh.material = plane_material
	
	mesh_instance.mesh = plane_mesh
