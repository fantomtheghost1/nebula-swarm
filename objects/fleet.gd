class_name Fleet extends Node3D

enum Positions { LEFT, MIDDLE, RIGHT }

@export var y_offset: float
@export var track_handler: TrackHandler

var left_pos: Vector3
var right_pos: Vector3
var curr_pos := Positions.MIDDLE

var last_dir_x := 0.0   # track previous horizontal direction

func _ready() -> void:
	position = Vector3(0, y_offset, 0)
	
	var pos_offset := (track_handler.width / 2.0) / 2.0
	left_pos = Vector3(-pos_offset, y_offset, 0)
	right_pos = Vector3(pos_offset, y_offset, 0)

func _input(event: InputEvent) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var dir_x := 0.0
	
	if input_dir.x < 0:
		dir_x = -1.0
	elif input_dir.x > 0:
		dir_x = 1.0
	
	if dir_x == last_dir_x:
		return
	last_dir_x = dir_x
	
	if dir_x < 0:
		_move_left()
	elif dir_x > 0:
		_move_right()

func _move_left() -> void:
	if curr_pos == Positions.LEFT:
		return
	if curr_pos == Positions.RIGHT:
		position = Vector3(0, y_offset, 0)
		curr_pos = Positions.MIDDLE
	elif curr_pos == Positions.MIDDLE:
		position = left_pos
		curr_pos = Positions.LEFT

func _move_right() -> void:
	if curr_pos == Positions.RIGHT:
		return
	if curr_pos == Positions.LEFT:
		position = Vector3(0, y_offset, 0)
		curr_pos = Positions.MIDDLE
	elif curr_pos == Positions.MIDDLE:
		position = right_pos
		curr_pos = Positions.RIGHT
