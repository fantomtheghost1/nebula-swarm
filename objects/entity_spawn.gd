class_name EntitySpawn 
extends Node

@export var entity_scene : PackedScene

func _ready() -> void:
	var new_entity : Entity = entity_scene.instantiate()
	new_entity.position = self.position
	add_child(new_entity)
