class_name TrackHandler extends Node3D

@export_group("References")
@export var max_tracks: int
@export var track: PackedScene
@export var track_cull_offset : float

var tracks: Array[Track] = []
var spawn_pos: Vector3

func _ready() -> void:
	spawn_pos = position

func _process(delta: float) -> void:
	check_tracks()
	
	if tracks.size() >= max_tracks:
		return
	
	if tracks.is_empty():
		spawn_track()
		return
	
	var last : Track = tracks.back()
	var track_end_z := last.position.z - last.length
	if track_end_z <= spawn_pos.z:
		spawn_track()

func check_tracks() -> void:
	for i in range(tracks.size() - 1, -1, -1):
		var t : Track = tracks[i]
		if not is_instance_valid(t):
			tracks.remove_at(i)
			continue
			
		var track_end := t.position.z - t.length - track_cull_offset
		
		if track_end > position.z:
			t.queue_free()
			tracks.remove_at(i)

func spawn_track() -> void:
	if tracks.size() >= max_tracks:
		return
	
	var new_track : Track = track.instantiate()
	
	if not tracks.is_empty():
		var last : Track = tracks.back()
		new_track.position.z = last.position.z - last.length
	else:
		new_track.position = spawn_pos
	
	add_child(new_track)
	tracks.append(new_track)
