class_name CombatComponent
extends Component

enum WeaponTypes { KINETIC, LASER }
enum WeaponSubtypes {
	GATLING, CANNON, AUTOCANNON, LANCE, BATTERY, SPINAL_LANCE
}

@export var damage: int
@export var penetration: int
@export var evasion: int
@export var fire_rate: float
@export var burst_amount: int
@export var min_cooldown: float
@export var max_cooldown: float
@export var charge_time: float
@export var weapon_type: WeaponTypes
@export var weapon_subtype: WeaponSubtypes
@export var cooldown_timer: Timer
@export var charge_timer: Timer

var target: Entity
var can_fire: bool = true
var team: int = 0
var combat_manager: CombatManager

func _ready() -> void:
	super()

func set_combat_manager(manager: CombatManager, team_id: int) -> void:
	combat_manager = manager
	team = team_id

func _process(delta: float) -> void:
	if not can_fire or not combat_manager:
		return
	
	# Autonomously find a target if we don't have one or it died
	if not is_instance_valid(target) or not _is_alive(target):
		target = combat_manager.find_nearest_enemy(get_parent(), team)
	
	if target and can_fire:
		start_fire()

func set_target(new_target: Entity) -> void:
	target = new_target

func start_fire() -> void:
	if not target or not can_fire:
		return
	can_fire = false
	charge_timer.start(charge_time)

func fire() -> void:
	if not is_instance_valid(target):
		can_fire = true
		return
	target.health_comp.take_damage(damage, penetration)
	cooldown_timer.start(randf_range(min_cooldown, max_cooldown))

func _on_charge_timer_timeout() -> void:
	fire()

func _on_cooldown_timer_timeout() -> void:
	can_fire = true

func _is_alive(entity: Node) -> bool:
	var health = entity.get_node_or_null("HealthComponent") as HealthComponent
	return health != null and health.curr_health > 0
