class_name Ship extends Node3D

func _on_health_component_destroyed() -> void:
	queue_free()
