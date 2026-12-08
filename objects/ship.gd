class_name Ship extends Entity

@export var ship_class : String

func _on_health_component_destroyed() -> void:
	queue_free()
