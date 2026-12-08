class_name CombatScene extends Node3D

@export var ship_pool : Array
@export var fleet_spawns = null
@export var final_boss = null
@export var ship_scene : PackedScene

func _ready():
	for ship in ship_pool:
		var new_ship : Ship = ship_scene.instantiate()
