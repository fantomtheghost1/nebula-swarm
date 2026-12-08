class_name CombatComponent extends Component

enum WeaponTypes { 
	KINETIC,
	LASER
}

enum WeaponSubtypes {
	GATLING,
	CANNON,
	AUTOCANNON,
	LANCE,
	BATTERY,
	SPINAL_LANCE
}

@export var damage : int
@export var penetration : int
@export var evasion : int
@export var fire_rate : float
@export var burst_amount : int
@export var min_cooldown : float
@export var max_cooldown : float
@export var charge_time : float
@export var weapon_type : WeaponTypes
@export var weapon_subtype : WeaponSubtypes
@export var cooldown_timer : Timer
@export var charge_timer : Timer

var target : Entity
var can_fire : bool = true

func _ready() -> void:
	super()
	
func set_target(new_target : Ship):
	target = new_target
	
func start_fire():
	if not target: return
	if not can_fire: return
	can_fire = false
	charge_timer.start(charge_time)
	
func fire():
	target.health_comp.take_damage(damage, penetration)
	cooldown_timer.start(randf_range(min_cooldown, max_cooldown))

func _on_charge_timer_timeout() -> void:
	fire()

func _on_cooldown_timer_timeout() -> void:
	can_fire = true
