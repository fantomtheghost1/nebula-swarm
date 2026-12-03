class_name Track extends Node3D

signal gate_entered(atk_bonus)

@export_group("References")
@export var gate_instance : PackedScene 
@export var track_mesh : MeshInstance3D

var width : float
var depth : float
var length : float
var move_direction : Vector3
var speed : float
var initialized : bool = false

# Called when the node enters the scene tree for the first time.
func initialize() -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, depth, length)
	track_mesh.mesh = mesh
	track_mesh.visible = false
	
	var gate_spawn_offset : float = (width / 2) / 2
	spawn_gate(gate_spawn_offset)
	spawn_gate(-gate_spawn_offset)
	
	initialized = true
	
func spawn_gate(x_pos : float):
	var gate_type := randi_range(0, len(Gate.GateTypes) - 1)
	var gate : Gate = gate_instance.instantiate()
	gate.gate_type = gate_type
	add_child(gate)
	gate.position = Vector3(x_pos, gate.gate_size.x / 2, 0)
	gate.connect('gate_entered', _on_gate_entered)

func _process(delta: float) -> void:
	if initialized:
		position = position - (move_direction * speed * delta)

func _on_gate_entered(atk_bonus : int):
	gate_entered.emit(atk_bonus)
