class_name Gate extends Node3D

signal gate_entered(atk_bonus)

enum GateTypes {
	GOOD,
	BAD
}

@export_group("Configurables")
@export var gate_size : Vector2
@export var gate_type : GateTypes
@export var alpha_val : float
@export var text_offset : float
@export var emission_energy_mult : float
@export var emission_intensity : float

@export_group("References")
@export var mesh_instance : MeshInstance3D
@export var collision_shape : CollisionShape3D
@export var label3D : Label3D

var gate_color : Color
var bonus : int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if gate_type == GateTypes.GOOD:
		gate_color = Color.AQUA
		bonus = 5
		label3D.text = "ATK +%d" % bonus
	elif gate_type == GateTypes.BAD:
		gate_color = Color.RED
		bonus = -5
		label3D.text = "ATK %d" % bonus
	
	label3D.position = Vector3(0, gate_size.y + text_offset, 0)
	
	gate_color.a = alpha_val
	
	var plane_mesh := QuadMesh.new()
	plane_mesh.size = gate_size
	
	var plane_material := StandardMaterial3D.new()
	plane_material.transparency = BaseMaterial3D.Transparency.TRANSPARENCY_ALPHA
	plane_material.albedo_color = gate_color

	plane_material.emission_enabled = true
	plane_material.emission_energy_multiplier = emission_energy_mult
	plane_mesh.material = plane_material
	
	mesh_instance.mesh = plane_mesh
	
	var shape := BoxShape3D.new()
	shape.size = Vector3(gate_size.x, gate_size.y, 0.1)
	collision_shape.shape = shape

func _on_area_3d_area_entered(area: Area3D) -> void:
	gate_entered.emit(bonus)
