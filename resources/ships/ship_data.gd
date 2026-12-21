class_name ShipData
extends Resource

@export var id : int
@export var name : String
@export var max_health : int
@export var max_shield : int
@export var damage : int
@export var penetration : int
@export var evasion : int
@export var fire_rate : float
@export var burst_amount : int
@export var min_cooldown : float
@export var max_cooldown : float
@export var charge_time : float
@export var speed : float
@export var weapon_type : CombatComponent.WeaponTypes
@export var weapon_subtype : CombatComponent.WeaponSubtypes
@export var ability_ids: PackedInt32Array = []
@export var scene_path : String
@export var icon_path : String
