class_name HealthComponent extends Component

signal destroyed

@export var max_health_bonus : int
@export var max_health : int
@export var max_shield_bonus : int
@export var max_shield : int

var curr_health : int
var curr_shield : int

func _ready() -> void:
	super()
	curr_health = max_health
	curr_shield = max_shield

func take_damage(damage, penetration):
	var pen_damage = damage * penetration
	curr_health -= pen_damage
	damage = damage - pen_damage
	
	if curr_shield - damage >= 0:
		curr_shield -= damage
		return
		
	var carryover = damage - curr_shield 
	curr_shield = 0
	curr_health -= carryover
	
	if curr_health <= 0:
		destroyed.emit()

func add_health(health):
	if (curr_health + health) <= max_health_bonus:
		max_health += health
	else:
		max_health = max_health_bonus
		
	curr_health = max_health
	
func add_shield(shield):
	if (curr_shield + shield) <= max_shield_bonus:
		max_shield += shield
	else:
		max_shield = max_shield_bonus
		
	curr_shield = max_shield
		
