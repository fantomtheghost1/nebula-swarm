class_name Component
extends Node

var entity: Node:
	get:
		return get_parent()

func _ready() -> void:
	if entity:
		entity.set_meta(get_script().get_global_name(), self)
