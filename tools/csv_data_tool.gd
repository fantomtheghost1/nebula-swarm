@tool
extends Node

@export var game_data: GameData  # Create a GameData resource that holds the arrays

@export_tool_button("Export Abilities to CSV")
var export_abilities_btn: Callable = _export_abilities

@export_tool_button("Export Ships to CSV")
var export_ships_btn: Callable = _export_ships

@export_tool_button("Export Levels to CSV")
var export_levels_btn: Callable = _export_levels

@export_tool_button("Import Abilities from CSV")
var import_abilities_btn: Callable = _import_abilities

@export_tool_button("Import Ships from CSV")
var import_ships_btn: Callable = _import_ships

@export_tool_button("Import Levels from CSV")
var import_levels_btn: Callable = _import_levels

# -----------------------------------------------------------------------------
# Export
# -----------------------------------------------------------------------------

func _export_abilities() -> void:
	if not game_data:
		push_error("Assign a GameData resource first")
		return
	var path := "res://data/abilities.csv"
	_write_abilities_csv(path)
	print("Exported abilities → ", path)

func _export_ships() -> void:
	if not game_data:
		push_error("Assign a GameData resource first")
		return
	var path := "res://data/ships.csv"
	_write_ships_csv(path)
	print("Exported ships → ", path)

func _export_levels() -> void:
	if not game_data:
		push_error("Assign a GameData resource first")
		return
	var path := "res://data/levels.csv"
	_write_levels_csv(path)
	print("Exported levels → ", path)

# -----------------------------------------------------------------------------
# Import
# -----------------------------------------------------------------------------

func _import_abilities() -> void:
	if not game_data:
		push_error("Assign a GameData resource first")
		return
	var path := "res://data/abilities.csv"
	_read_abilities_csv(path)
	_mark_dirty()
	print("Imported abilities ← ", path)

func _import_ships() -> void:
	if not game_data:
		push_error("Assign a GameData resource first")
		return
	var path := "res://data/ships.csv"
	_read_ships_csv(path)
	_mark_dirty()
	print("Imported ships ← ", path)

func _import_levels() -> void:
	if not game_data:
		push_error("Assign a GameData resource first")
		return
	var path := "res://data/levels.csv"
	_read_levels_csv(path)
	_mark_dirty()
	print("Imported levels ← ", path)

func _mark_dirty() -> void:
	if game_data and game_data.resource_path:
		ResourceSaver.save(game_data)

# -----------------------------------------------------------------------------
# CSV Writers
# -----------------------------------------------------------------------------

func _write_abilities_csv(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("Cannot write: " + path)
		return
	file.store_line("id,name,description,damage,cooldown,type,icon_path")
	for a in game_data.abilities:
		var type_str := _enum_to_string(Ability.AbilityTypes, a.type)
		var line := "%s,%s,\"%s\",%s,%s,%s,%s" % [
			a.id, a.name, a.description.replace("\"", "\"\""),
			a.damage, a.cooldown, type_str, a.icon_path
		]
		file.store_line(line)
	file.close()

func _write_ships_csv(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("Cannot write: " + path)
		return
	file.store_line("id,name,max_health,max_shield,damage,penetration,evasion,fire_rate,burst_amount,min_cooldown,max_cooldown,charge_time,speed,weapon_type,weapon_subtype,ability_ids,scene_path,icon_path")
	for s in game_data.ships:
		var wt := _enum_to_string(CombatComponent.WeaponTypes, s.weapon_type)
		var wst := _enum_to_string(CombatComponent.WeaponSubtypes, s.weapon_subtype)
		var ability_strs: PackedStringArray = []
		for id in s.ability_ids:
			ability_strs.append(str(id))
		var abilities := ";".join(ability_strs)
		var line := "%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,\"%s\",%s,%s" % [
			s.id, s.name, s.max_health, s.max_shield, s.damage,
			s.penetration, s.evasion, s.fire_rate, s.burst_amount,
			s.min_cooldown, s.max_cooldown, s.charge_time, s.speed,
			wt, wst, abilities, s.scene_path, s.icon_path
		]
		file.store_line(line)
	file.close()

func _write_levels_csv(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("Cannot write: " + path)
		return
	file.store_line("id,level_name,merchant_chance,image_path,scene_paths")
	for l in game_data.levels:
		var scene_paths: PackedStringArray = []
		for scene in l.level_outline:
			if scene:
				scene_paths.append(scene.resource_path)
		var image_path := l.image.resource_path if l.image else ""
		var line := "%s,%s,%s,%s,\"%s\"" % [
			l.id, l.level_name, l.merchant_chance, image_path,
			";".join(scene_paths)
		]
		file.store_line(line)
	file.close()

# -----------------------------------------------------------------------------
# CSV Readers
# -----------------------------------------------------------------------------

func _read_abilities_csv(path: String) -> void:
	var lines := _read_lines(path)
	if lines.size() < 2:
		return
	game_data.abilities.clear()
	for i in range(1, lines.size()):
		var p := _split_csv_line(lines[i])
		if p.size() < 7:
			continue
		var a := AbilityData.new()
		a.id = p[0]
		a.name = p[1]
		a.description = p[2]
		a.damage = float(p[3])
		a.cooldown = float(p[4])
		a.type = _string_to_enum(Ability.AbilityTypes, p[5])
		a.icon_path = p[6]
		game_data.abilities.append(a)

func _read_ships_csv(path: String) -> void:
	var lines := _read_lines(path)
	if lines.size() < 2:
		return
	game_data.ships.clear()
	for i in range(1, lines.size()):
		var p := _split_csv_line(lines[i])
		if p.size() < 18:
			continue
		var s := ShipData.new()
		s.id = int(p[0])
		s.name = p[1]
		s.max_health = int(p[2])
		s.max_shield = int(p[3])
		s.damage = int(p[4])
		s.penetration = int(p[5])
		s.evasion = int(p[6])
		s.fire_rate = float(p[7])
		s.burst_amount = int(p[8])
		s.min_cooldown = float(p[9])
		s.max_cooldown = float(p[10])
		s.charge_time = float(p[11])
		s.speed = float(p[12])
		s.weapon_type = _string_to_enum(CombatComponent.WeaponTypes, p[13])
		s.weapon_subtype = _string_to_enum(CombatComponent.WeaponSubtypes, p[14])
		var ids: PackedInt32Array = []
		for part in p[15].split(";"):
			if not part.is_empty():
				ids.append(int(part))
		s.ability_ids = ids
		s.scene_path = p[16]
		s.icon_path = p[17]
		game_data.ships.append(s)

func _read_levels_csv(path: String) -> void:
	var lines := _read_lines(path)
	if lines.size() < 2:
		return
	game_data.levels.clear()
	for i in range(1, lines.size()):
		var p := _split_csv_line(lines[i])
		if p.size() < 5:
			continue
		var l := LevelData.new()
		l.id = int(p[0])
		l.level_name = p[1]
		l.merchant_chance = float(p[2])
		if not p[3].is_empty():
			l.image = load(p[3])
		var scene_paths := p[4].split(";")
		for sp in scene_paths:
			if not sp.is_empty():
				var scene := load(sp)
				if scene:
					l.level_outline.append(scene)
		game_data.levels.append(l)

# -----------------------------------------------------------------------------
# Helpers
# -----------------------------------------------------------------------------

func _read_lines(path: String) -> PackedStringArray:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Cannot read: " + path)
		return PackedStringArray()
	var lines: PackedStringArray = []
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if not line.is_empty():
			lines.append(line)
	file.close()
	return lines

func _split_csv_line(line: String) -> PackedStringArray:
	var result: PackedStringArray = []
	var current := ""
	var in_quotes := false
	for i in line.length():
		var c := line[i]
		if c == '"':
			in_quotes = not in_quotes
		elif c == ',' and not in_quotes:
			result.append(current.strip_edges())
			current = ""
		else:
			current += c
	result.append(current.strip_edges())
	return result

func _enum_to_string(enum_dict: Dictionary, value: int) -> String:
	for key in enum_dict.keys():
		if enum_dict[key] == value:
			return str(key)
	return str(value)

func _string_to_enum(enum_dict: Dictionary, key: String) -> int:
	if enum_dict.has(key):
		return enum_dict[key]
	return 0
