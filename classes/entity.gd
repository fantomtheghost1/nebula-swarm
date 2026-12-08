class_name Entity extends Node

enum Faction {
	PLAYER,
	ENEMY
}

@export var object_name : String
@export var health_comp : HealthComponent
@export var combat_comp : CombatComponent
@export var entity_faction : Faction

var effects : Array

func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
