extends Node

@export var database : GameData

func _ready() -> void:
	DatabaseHandler.set_database(database)
