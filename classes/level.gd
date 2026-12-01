class_name Level extends Node

@export var level_name : String
@export var level_outline : Array[PackedScene]
@export var merchant_chance : float
@export var image : Image
@export var scoreboard : Scoreboard
@export var highest_score : float
@export var completed : bool

var current_scene : Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start_next_scene()
		
func start_next_scene():
	if is_instance_valid(current_scene):
		print('current scene complete! removing...')
		level_outline.remove_at(0)
		current_scene.queue_free()
		
	if len(level_outline) == 0:
		print("Level complete!")
		return
		
	current_scene = level_outline[0].instantiate()
	add_child(current_scene)
	current_scene.connect('scene_done', _on_scene_complete)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_scene_complete():
	start_next_scene()
