class_name GateRunner extends Node3D

signal scene_done
signal gate_entered(atk_bonus)

@export var track_handler : TrackHandler
@export var gate_runner_time : float
@export var time_label : Label

var timer : SceneTreeTimer

func _ready() -> void:
	timer = get_tree().create_timer(gate_runner_time)
	timer.connect('timeout', _on_timeout)
	track_handler.connect('gate_entered', _on_gate_entered)
	
func _process(_delta : float) -> void: 
	time_label.text = "Time Remaining: %s" % str(snapped(timer.time_left, 1))

func _on_timeout() -> void:
	scene_done.emit()

func _on_gate_entered(atk_bonus):
	gate_entered.emit(atk_bonus)
