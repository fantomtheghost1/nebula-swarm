class_name LowPolyRailgunLance
extends Node3D

@export var core_color: Color = Color(1.0, 0.98, 0.72, 1.0)
@export var lance_color: Color = Color(1.0, 0.82, 0.08, 0.9)
@export var max_distance: float = 40.0
@export var min_visible_length: float = 2.0
@export var core_thickness: float = 0.025
@export var lance_thickness: float = 0.07
@export var shot_duration: float = 0.14
@export var auto_test_fire: bool = false

var _raycast: RayCast3D
var _core_mesh: MeshInstance3D
var _lance_mesh: MeshInstance3D
var _lance_mat: StandardMaterial3D
var _muzzle_flash: MeshInstance3D
var _muzzle_mat: StandardMaterial3D
var _timer: float = 0.0
var _test_cooldown: float = 0.0
var _active: bool = false

func _ready() -> void:
	_raycast = RayCast3D.new()
	_raycast.enabled = true
	_raycast.exclude_parent = true
	add_child(_raycast)

	# Razor-thin four-sided inner needle
	_core_mesh = _build_prism(core_thickness, core_thickness, 1.0, 4, _build_unshaded_mat(core_color, false))
	add_child(_core_mesh)

	# Outer yellow lance sheath
	_lance_mat = _build_unshaded_mat(lance_color, true)
	_lance_mesh = _build_prism(lance_thickness, lance_thickness * 0.45, 1.0, 6, _lance_mat)
	add_child(_lance_mesh)

	# Sharp low-poly star/octahedron burst at the barrel tip
	_muzzle_mat = _build_unshaded_mat(Color(1.0, 0.92, 0.35, 0.95), true)
	var flash_geo := SphereMesh.new()
	flash_geo.radius = lance_thickness * 2.4
	flash_geo.height = lance_thickness * 4.8
	flash_geo.radial_segments = 4
	flash_geo.rings = 2
	flash_geo.material = _muzzle_mat

	_muzzle_flash = MeshInstance3D.new()
	_muzzle_flash.mesh = flash_geo
	add_child(_muzzle_flash)

	_hide_shot()

func fire_shot() -> void:
	_raycast.target_position = Vector3(0.0, 0.0, -max_distance)
	_raycast.force_raycast_update()

	var length := max_distance
	if _raycast.is_colliding():
		var dist := global_position.distance_to(_raycast.get_collision_point())
		if dist > 0.1:
			length = dist

	length = maxf(length, min_visible_length)
	var half_len := length * 0.5

	_core_mesh.scale = Vector3(1.0, length, 1.0)
	_core_mesh.position = Vector3(0.0, 0.0, -half_len)

	_lance_mesh.scale = Vector3(1.0, length, 1.0)
	_lance_mesh.position = Vector3(0.0, 0.0, -half_len)

	_muzzle_flash.position = Vector3(0.0, 0.0, -0.05)
	_muzzle_flash.rotation_degrees = Vector3(0.0, 0.0, randf_range(0.0, 90.0))

	_timer = shot_duration
	_active = true
	_lance_mat.albedo_color = lance_color
	_muzzle_mat.albedo_color = Color(1.0, 0.92, 0.35, 0.95)
	_core_mesh.visible = true
	_lance_mesh.visible = true
	_muzzle_flash.visible = true

func _process(delta: float) -> void:
	if auto_test_fire:
		_test_cooldown -= delta
		if _test_cooldown <= 0.0:
			_test_cooldown = 0.65
			fire_shot()

	if not _active:
		return

	_timer -= delta
	var t := clampf(1.0 - (_timer / shot_duration), 0.0, 1.0)
	# Fast initial whip that snaps down quickly like a slug streak
	var snap := pow(1.0 - t, 2.5)

	var core_rad_scale := maxf(0.2, snap)
	_core_mesh.scale.x = core_rad_scale
	_core_mesh.scale.z = core_rad_scale

	# Outer yellow lance thins down rapidly into a fine line
	var lance_rad_scale := lerpf(1.25, 0.05, t)
	_lance_mesh.scale.x = lance_rad_scale
	_lance_mesh.scale.z = lance_rad_scale

	_lance_mat.albedo_color = Color(lance_color.r, lance_color.g, lance_color.b, lance_color.a * snap)

	# Muzzle flash pops right away and vanishes in the first half of the shot
	var flash_t := clampf(t * 2.2, 0.0, 1.0)
	var flash_scale := lerpf(1.4, 0.1, flash_t)
	_muzzle_flash.scale = Vector3(flash_scale, flash_scale, flash_scale * 1.6)
	_muzzle_mat.albedo_color = Color(1.0, 0.92, 0.35, 0.95 * (1.0 - flash_t))

	if _timer <= 0.0:
		_active = false
		_hide_shot()

func _build_unshaded_mat(col: Color, transparent: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	if transparent:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

func _build_prism(top_r: float, bottom_r: float, height: float, sides: int, mat: StandardMaterial3D) -> MeshInstance3D:
	var cyl := CylinderMesh.new()
	cyl.top_radius = top_r
	cyl.bottom_radius = bottom_r
	cyl.height = height
	cyl.radial_segments = sides
	cyl.rings = 1
	cyl.material = mat

	var inst := MeshInstance3D.new()
	inst.mesh = cyl
	inst.rotation_degrees.x = 90.0
	return inst

func _hide_shot() -> void:
	_core_mesh.visible = false
	_lance_mesh.visible = false
	_muzzle_flash.visible = false
