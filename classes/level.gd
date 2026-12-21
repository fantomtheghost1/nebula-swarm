class_name Level extends Node

@export var level_id : int
@export var fade_rect : ColorRect
@export var highest_score : float
@export var completed : bool
@export var transition_out_duration : float = 0.3
@export var transition_in_duration : float = 0.3
@export var atk_bonus_max : int = 50
@export var player_fleet_comp : Array[Resource]

var current_scene : Node3D
var atk_bonus : int
var level_data : LevelData

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	DatabaseHandler.connect("DatabaseReady", _on_database_ready)
	
func start_next_scene():
	if is_instance_valid(current_scene):
		print('current scene complete! removing...')
		level_data.level_outline.remove_at(0)
		current_scene.queue_free()
		
	if len(level_data.level_outline) == 0:
		print("Level complete!")
		return
		
	current_scene = level_data.level_outline[0].instantiate()
	add_child(current_scene)
	
	if is_instance_of(current_scene, GateRunner):
		current_scene.connect('gate_entered', _on_gate_entered)
	
	current_scene.connect('scene_done', _on_scene_complete)
	
	_play_transition_in()
	await get_tree().create_timer(transition_in_duration).timeout

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_scene_complete():
	_play_transition_out()
	await get_tree().create_timer(transition_out_duration).timeout
	start_next_scene()

func _play_transition_out() -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, transition_out_duration)
	
func _play_transition_in() -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "modulate:a", 0.0, transition_in_duration)

func _on_gate_entered(new_atk_bonus):
	
	if atk_bonus < 0:
		atk_bonus = 0
	elif atk_bonus < atk_bonus_max:
		atk_bonus += new_atk_bonus
	print("gate entered!")
	print("bonus: %d" % atk_bonus)

func _on_database_ready():
	if not DatabaseHandler.database:
		push_error("Database not found...")
		return
	level_data = DatabaseHandler.get_level_by_id(level_id)
	if level_data:
		start_next_scene()
	else:
		push_error("Level with ID %d not found!" % level_id)
		return
		
