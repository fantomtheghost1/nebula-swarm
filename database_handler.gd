extends Node

signal DatabaseReady

var database : GameData

func set_database(new_db : GameData):
	database = new_db
	DatabaseReady.emit()

func get_level_by_id(id : int):
	for level in database.levels:
		print(level.id)
		if level.id == id:
			return level
	return null
