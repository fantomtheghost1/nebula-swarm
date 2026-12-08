class_name LowPolyBlueShield
extends Node3D

@export var shield_color: Color = Color(0.2, 0.72, 1.0, 0.16)
@export var rim_color: Color = Color(0.55, 0.88, 1.0, 0.34)
@export var hit_color: Color = Color(0.75, 0.95, 1.0, 0.65)
@export var radius: float = 2.4
@export var radial_segments: int = 12
@export var rings: int = 8
@export var pulse_speed: float = 2.2
@export var pulse_amount: float = 0.04
@export var hit_flash_duration: float = 0.25
@export var shield_active: bool = true:
	set(value):
		shield_active = value
		_update_visibility()

var _shell_mesh: MeshInstance3D
var _shell_mat: StandardMaterial3D
var _phase: float = 0.0
var _hit_timer: float = 0.0

func _ready() -> void:
	_shell_mat = StandardMaterial3D.new()
	_shell_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shell_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shell_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	_shell_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_shell_mat.rim_enabled = true
	_shell_mat.rim = 0.65
	_shell_mat.rim_tint = 0.5
	_shell_mat.albedo_color = shield_color

	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = maxi(6, radial_segments)
	sphere.rings = maxi(4, rings)
	sphere.material = _shell_mat

	_shell_mesh = MeshInstance3D.new()
	_shell_mesh.mesh = sphere
	add_child(_shell_mesh)

	_update_visibility()

func trigger_hit(_hit_world_position: Vector3 = Vector3.ZERO) -> void:
	if not shield_active:
		return
	_hit_timer = maxf(0.05, hit_flash_duration)

func _process(delta: float) -> void:
	if not shield_active:
		return

	_phase += delta * pulse_speed
	var wave := sin(_phase)
	var breathing_scale := 1.0 + wave * pulse_amount

	if _hit_timer > 0.0:
		_hit_timer = maxf(0.0, _hit_timer - delta)
		var flash_ratio := _hit_timer / maxf(0.05, hit_flash_duration)
		var surge := 1.0 + flash_ratio * 0.05
		_shell_mesh.scale = Vector3.ONE * (breathing_scale * surge)

		var base_col := shield_color.lerp(rim_color, 0.35)
		_shell_mat.albedo_color = base_col.lerp(hit_color, flash_ratio)
	else:
		_shell_mesh.scale = Vector3.ONE * breathing_scale
		var alpha_shift := wave * 0.03
		var current_alpha := clampf(shield_color.a + alpha_shift, 0.04, 0.45)
		_shell_mat.albedo_color = Color(
			shield_color.r,
			shield_color.g,
			shield_color.b,
			current_alpha
		)

func _update_visibility() -> void:
	if not is_inside_tree():
		return
	_shell_mesh.visible = shield_active
	if not shield_active:
		_hit_timer = 0.0
