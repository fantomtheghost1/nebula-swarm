class_name Track extends Node3D

@export_group("Configurables")
@export var width : float
@export var depth : float
@export var length : float
@export var move_direction : Vector3
@export var speed : float
@export var lifetime : float

@export_group("References")
@export var gate_instance : PackedScene 
@export var track_mesh : MeshInstance3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, depth, length)
	track_mesh.mesh = mesh
	
	var gate_spawn_offset : float = (width / 2) / 2
	spawn_gate(gate_spawn_offset)
	spawn_gate(-gate_spawn_offset)
	
func spawn_gate(x_pos : float):
	var gate_type := randi_range(0, len(Gate.GateTypes))
	var gate := gate_instance.instantiate()
	gate.gate_type = gate_type
	add_child(gate)
	gate.position = Vector3(x_pos, gate.gate_size.x / 2, 0)

func _process(delta: float) -> void:
	position = position - (move_direction * speed * delta)
