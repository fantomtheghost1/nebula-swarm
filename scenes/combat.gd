class_name CombatManager
extends Node3D

signal scene_done
signal battle_ended(winner: int)

const MAX_SHIPS_PER_SIDE := 6

const TEAM_SPACING_DIFF := 50.0
const SHIP_SPACING := 10.0
const SHIP_X_OFFSET := 11.0
const SHIP_Y := 1

@export var player_spawn_root: Node3D
@export var enemy_spawn_root: Node3D

@export var ship_template: PackedScene
@export var player_ships: Array[ShipData]

var player_ship_instances: Array[Node] = []
var enemy_ship_instances: Array[Node] = []
var all_deployables: Array[Node] = []

func _ready() -> void:
	start_battle()

func start_battle():
	clear_battle()
	
	for i in range(min(player_ships.size(), MAX_SHIPS_PER_SIDE)):
		_spawn_ship(Entity.Faction.PLAYER, player_spawn_root, i)
	
	for i in range(min(2, MAX_SHIPS_PER_SIDE)):
		_spawn_ship(Entity.Faction.ENEMY, enemy_spawn_root, i)

func _spawn_ship(team: Entity.Faction, parent: Node3D, index: int) -> void:
	var ship: Node = ship_template.instantiate()
	parent.add_child(ship)
	
	var z := 0.0 if team == Entity.Faction.PLAYER else TEAM_SPACING_DIFF
	ship.position = Vector3((index * SHIP_SPACING - SHIP_X_OFFSET) + parent.position.x, SHIP_Y, z + parent.position.z)
	
	# Wire up combat component
	var combat: CombatComponent = ship.get_node_or_null("CombatComponent")
	if combat:
		combat.set_combat_manager(self, team)
	
	# Listen for death
	var health: HealthComponent = ship.get_node_or_null("HealthComponent")
	if health:
		health.destroyed.connect(_on_ship_destroyed.bind(ship, team))
	
	if team == 0:
		player_ship_instances.append(ship)
	else:
		enemy_ship_instances.append(ship)

func find_nearest_enemy(from: Node, from_team: int) -> Node:
	var enemies := enemy_ship_instances if from_team == 0 else player_ship_instances
	var nearest: Node = null
	var best_dist := INF
	
	for e in enemies:
		if not is_instance_valid(e):
			continue
		var health: HealthComponent = e.get_node_or_null("HealthComponent")
		if not health or health.curr_health <= 0:
			continue
		var dist: float = from.global_position.distance_squared_to(e.global_position)
		if dist < best_dist:
			best_dist = dist
			nearest = e
	return nearest

func spawn_deployable(scene: PackedScene, owner: Node, team: int, position: Vector3) -> Node:
	if not scene:
		return null
	var d: Node = scene.instantiate()
	add_child(d)
	d.global_position = position
	if d.has_method("initialize"):
		d.initialize(owner, team, self)
	all_deployables.append(d)
	return d

func _on_ship_destroyed(ship: Node, team: int) -> void:
	if team == 0:
		player_ship_instances.erase(ship)
	else:
		enemy_ship_instances.erase(ship)
		
	_check_victory()

func _check_victory() -> void:
	var player_alive := _any_alive(player_ship_instances)
	var enemy_alive := _any_alive(enemy_ship_instances)
	
	if not player_alive:
		_end_battle(1)
	elif not enemy_alive:
		_end_battle(0)

func _any_alive(ships: Array) -> bool:
	for s in ships:
		if is_instance_valid(s):
			var h: HealthComponent = s.get_node_or_null("HealthComponent")
			if h and h.curr_health > 0:
				return true
	return false

func _end_battle(winner: int) -> void:
	battle_ended.emit(winner)
	scene_done.emit()

func clear_battle() -> void:
	for s in player_ship_instances + enemy_ship_instances + all_deployables:
		if is_instance_valid(s):
			s.queue_free()
	player_ship_instances.clear()
	enemy_ship_instances.clear()
	all_deployables.clear()
