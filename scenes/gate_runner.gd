class_name GateRunner extends Node3D

signal scene_done

@export var gate_runner_time : float
@export var time_label : Label

var timer : SceneTreeTimer

func _ready() -> void:
	timer = get_tree().create_timer(gate_runner_time)
	timer.connect('timeout', _on_timeout)
	
func _process(_delta : float) -> void: 
	time_label.text = "Time Remaining: %s" % str(snapped(timer.time_left, 1))

func _on_timeout() -> void:
	scene_done.emit()
