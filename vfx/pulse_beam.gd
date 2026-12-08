class_name LowPolyPulsingBeam
extends Node3D

@export var core_color: Color = Color(0.85, 0.98, 1.0, 1.0)
@export var sheath_color: Color = Color(0.15, 0.82, 1.0, 0.45)
@export var max_length: float = 20.0
@export var core_radius: float = 0.05
@export var sheath_radius: float = 0.14
@export var pulse_speed: float = 9.0
@export var pulse_depth: float = 0.35
@export var active: bool = true:
	set(value):
		active = value
		_apply_visibility()

var _raycast: RayCast3D
var _core_mesh: MeshInstance3D
var _sheath_mesh: MeshInstance3D
var _sheath_mat: StandardMaterial3D
var _phase: float = 0.0

func _ready() -> void:
	_raycast = RayCast3D.new()
	_raycast.enabled = true
	add_child(_raycast)

	_core_mesh = _create_prism(core_radius, core_color, false, 6)
	add_child(_core_mesh)

	_sheath_mat = StandardMaterial3D.new()
	_sheath_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_sheath_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_sheath_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	_sheath_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_sheath_mat.albedo_color = sheath_color

	_sheath_mesh = _create_prism_with_material(sheath_radius, _sheath_mat, 6)
	add_child(_sheath_mesh)

	_apply_visibility()

func _process(delta: float) -> void:
	if not active:
		return

	_phase += delta * pulse_speed
	var wave := sin(_phase)
	var pulse_scale := 1.0 + wave * pulse_depth

	var beam_length := _measure_length()
	var half_len := beam_length * 0.5

	# Core stays tight with a subtle energy throb
	var core_pulse := 1.0 + wave * (pulse_depth * 0.35)
	_core_mesh.scale = Vector3(core_pulse, beam_length, core_pulse)
	_core_mesh.position = Vector3(0.0, 0.0, -half_len)

	# Outer sheath expands and contracts while modulating translucency
	var sheath_radial := maxf(0.15, pulse_scale)
	_sheath_mesh.scale = Vector3(sheath_radial, beam_length, sheath_radial)
	_sheath_mesh.position = Vector3(0.0, 0.0, -half_len)

	var alpha_mod := clampf(sheath_color.a + wave * 0.15, 0.08, 0.85)
	_sheath_mat.albedo_color = Color(
		sheath_color.r,
		sheath_color.g,
		sheath_color.b,
		alpha_mod
	)

func _measure_length() -> float:
	_raycast.target_position = Vector3(0.0, 0.0, -max_length)
	_raycast.force_raycast_update()
	if _raycast.is_colliding():
		return global_position.distance_to(_raycast.get_collision_point())
	return max_length

func _create_prism(radius: float, color: Color, transparent: bool, sides: int) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	if transparent:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	return _create_prism_with_material(radius, mat, sides)

func _create_prism_with_material(radius: float, mat: StandardMaterial3D, sides: int) -> MeshInstance3D:
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = 1.0
	cyl.radial_segments = sides
	cyl.rings = 1
	cyl.material = mat

	var instance := MeshInstance3D.new()
	instance.mesh = cyl
	# Align cylinder Y height along the -Z forward vector
	instance.rotation_degrees.x = 90.0
	return instance

func _apply_visibility() -> void:
	if not is_inside_tree():
		return
	_core_mesh.visible = active
	_sheath_mesh.visible = active
