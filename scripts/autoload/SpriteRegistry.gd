## SpriteRegistry.gd — Autoload Singleton
## Central registry for all sprite sheet definitions.
## Initialized in _ready() to avoid parse-time Vector2/Color evaluation crashes.
##
extends Node

var HEROES: Dictionary = {}
var ENEMIES: Dictionary = {}
var VFX: Dictionary = {}
var BACKGROUNDS: Dictionary = {}
var SKILL_ICONS: Dictionary = {}

func _ready() -> void:
	_init_heroes()
	_init_enemies()
	_init_vfx()
	_init_backgrounds()
	_init_skill_icons()

# ============================================================
# HERO DEFINITIONS
# ============================================================
func _init_heroes() -> void:
	HEROES = {
		"Eldrin": {
			"tex_path": "res://assets/sprites/eldrin.png",
			"hframes": 14, "vframes": 6,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 8.0,
			"anims": {
				"idle":   {"row": 0, "frames": 6,  "loop": true},
				"walk":   {"row": 1, "frames": 8,  "loop": true},
				"run":    {"row": 1, "frames": 8,  "loop": true},
				"attack": {"row": 2, "frames": 14, "loop": false},
				"hurt":   {"row": 3, "frames": 3,  "loop": false},
				"death":  {"row": 4, "frames": 10, "loop": false},
				"cast":   {"row": 5, "frames": 6,  "loop": false},
			}
		},
		"Lyra": {
			"tex_path": "res://assets/sprites/lyra.png",
			"hframes": 14, "vframes": 6,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 8.0,
			"anims": {
				"idle":   {"row": 0, "frames": 6,  "loop": true},
				"walk":   {"row": 1, "frames": 8,  "loop": true},
				"run":    {"row": 1, "frames": 8,  "loop": true},
				"attack": {"row": 2, "frames": 14, "loop": false},
				"hurt":   {"row": 3, "frames": 3,  "loop": false},
				"death":  {"row": 4, "frames": 10, "loop": false},
				"cast":   {"row": 5, "frames": 6,  "loop": false},
			}
		},
		"Caelen": {
			"tex_path": "res://assets/sprites/caelen.png",
			"hframes": 14, "vframes": 6,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 9.0,
			"anims": {
				"idle":   {"row": 0, "frames": 6,  "loop": true},
				"walk":   {"row": 1, "frames": 8,  "loop": true},
				"run":    {"row": 1, "frames": 8,  "loop": true},
				"attack": {"row": 2, "frames": 14, "loop": false},
				"hurt":   {"row": 3, "frames": 3,  "loop": false},
				"death":  {"row": 4, "frames": 10, "loop": false},
				"cast":   {"row": 5, "frames": 6,  "loop": false},
			}
		},
		"Valerie": {
			"tex_path": "res://assets/sprites/valerie.png",
			"hframes": 14, "vframes": 6,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 8.0,
			"anims": {
				"idle":   {"row": 0, "frames": 6,  "loop": true},
				"walk":   {"row": 1, "frames": 8,  "loop": true},
				"run":    {"row": 1, "frames": 8,  "loop": true},
				"attack": {"row": 2, "frames": 14, "loop": false},
				"hurt":   {"row": 3, "frames": 3,  "loop": false},
				"death":  {"row": 4, "frames": 10, "loop": false},
				"cast":   {"row": 5, "frames": 6,  "loop": false},
			}
		},
	}

# ============================================================
# ENEMY DEFINITIONS
# ============================================================
func _init_enemies() -> void:
	ENEMIES = {
		# ---- Tier 0 (original, keep existing sprite paths) ----
		"slime": {
			"tex_path": "res://assets/sprites/slime.png",
			"hframes": 7, "vframes": 13,
			"scale": [3.0, 3.0],
			"offset": [0, 0],
			"fps": 6.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 7, "loop": true},
				"walk":   {"row": 3,  "frames": 7, "loop": true},
				"attack": {"row": 6,  "frames": 7, "loop": false},
				"hurt":   {"row": 9,  "frames": 7, "loop": false},
				"death":  {"row": 12, "frames": 7, "loop": false},
			}
		},
		"skeleton": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 7.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		"scout": {
			"tex_path": "res://assets/sprites/player.png",
			"hframes": 6, "vframes": 10,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 8.0,
			"anims": {
				"idle":   {"row": 0, "frames": 6, "loop": true},
				"walk":   {"row": 1, "frames": 6, "loop": true},
				"attack": {"row": 2, "frames": 6, "loop": false},
				"hurt":   {"row": 3, "frames": 3, "loop": false},
				"death":  {"row": 9, "frames": 6, "loop": false},
			}
		},
		"archer": {
			"tex_path": "res://assets/sprites/player.png",
			"hframes": 6, "vframes": 10,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 8.0,
			"anims": {
				"idle":   {"row": 0, "frames": 6, "loop": true},
				"walk":   {"row": 1, "frames": 6, "loop": true},
				"attack": {"row": 2, "frames": 6, "loop": false},
				"hurt":   {"row": 3, "frames": 3, "loop": false},
				"death":  {"row": 9, "frames": 6, "loop": false},
			}
		},
		"imp": {
			"tex_path": "res://assets/sprites/slime.png",
			"hframes": 7, "vframes": 13,
			"scale": [3.0, 3.0],
			"offset": [0, 0],
			"fps": 8.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 7, "loop": true},
				"walk":   {"row": 3,  "frames": 7, "loop": true},
				"attack": {"row": 6,  "frames": 7, "loop": false},
				"hurt":   {"row": 9,  "frames": 7, "loop": false},
				"death":  {"row": 12, "frames": 7, "loop": false},
			}
		},
		# ---- Tier 1 (new) ----
		"zombie": {
			"tex_path": "res://assets/sprites/skeleton_swordless.png",
			"hframes": 6, "vframes": 13,
			"scale": [3.0, 3.0],
			"offset": [0, -6],
			"fps": 5.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		# ---- Tier 2 (new) ----
		"goblin": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [2.5, 2.5],
			"offset": [0, -4],
			"fps": 10.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		"ogre": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [4.5, 4.5],
			"offset": [0, -12],
			"fps": 5.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		"lich": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [3.5, 3.5],
			"offset": [0, -8],
			"fps": 6.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		# ---- Elites (original) ----
		"orc": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [4.5, 4.5],
			"offset": [0, -9],
			"fps": 5.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		"queen": {
			"tex_path": "res://assets/sprites/slime.png",
			"hframes": 7, "vframes": 13,
			"scale": [4.8, 4.8],
			"offset": [0, 0],
			"fps": 4.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 7, "loop": true},
				"walk":   {"row": 3,  "frames": 7, "loop": true},
				"attack": {"row": 6,  "frames": 7, "loop": false},
				"hurt":   {"row": 9,  "frames": 7, "loop": false},
				"death":  {"row": 12, "frames": 7, "loop": false},
			}
		},
		"necromancer": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [3.5, 3.5],
			"offset": [0, -6],
			"fps": 6.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		# ---- Bosses (original) ----
		"boss_wolf": {
			"tex_path": "res://assets/sprites/wolf.png",
			"hframes": 7, "vframes": 13,
			"scale": [7.5, 7.5],
			"offset": [0, -6],
			"fps": 7.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 7, "loop": true},
				"walk":   {"row": 3,  "frames": 7, "loop": true},
				"attack": {"row": 6,  "frames": 7, "loop": false},
				"hurt":   {"row": 9,  "frames": 7, "loop": false},
				"death":  {"row": 12, "frames": 7, "loop": false},
			}
		},
		"wolf_minion": {
			"tex_path": "res://assets/sprites/wolf.png",
			"hframes": 7, "vframes": 13,
			"scale": [3.0, 3.0],
			"offset": [0, -2],
			"fps": 7.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 7, "loop": true},
				"walk":   {"row": 3,  "frames": 7, "loop": true},
				"attack": {"row": 6,  "frames": 7, "loop": false},
				"hurt":   {"row": 9,  "frames": 7, "loop": false},
				"death":  {"row": 12, "frames": 7, "loop": false},
			}
		},
		"boss_ent": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [6.0, 6.0],
			"offset": [0, -12],
			"fps": 4.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		"boss_malakor": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [6.6, 6.6],
			"offset": [0, -12],
			"fps": 6.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		# ---- New Bosses ----
		"dullahan": {
			"tex_path": "res://assets/sprites/skeleton.png",
			"hframes": 6, "vframes": 13,
			"scale": [7.0, 7.0],
			"offset": [0, -14],
			"fps": 6.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 6, "loop": true},
				"walk":   {"row": 3,  "frames": 6, "loop": true},
				"attack": {"row": 6,  "frames": 6, "loop": false},
				"hurt":   {"row": 9,  "frames": 6, "loop": false},
				"death":  {"row": 12, "frames": 6, "loop": false},
			}
		},
		"slime_king": {
			"tex_path": "res://assets/sprites/slime.png",
			"hframes": 7, "vframes": 13,
			"scale": [8.0, 8.0],
			"offset": [0, 0],
			"fps": 4.0,
			"anims": {
				"idle":   {"row": 0,  "frames": 7, "loop": true},
				"walk":   {"row": 3,  "frames": 7, "loop": true},
				"attack": {"row": 6,  "frames": 7, "loop": false},
				"hurt":   {"row": 9,  "frames": 7, "loop": false},
				"death":  {"row": 12, "frames": 7, "loop": false},
			}
		},
	}

# ============================================================
# VFX DEFINITIONS  (purely data — no object construction)
# ============================================================
func _init_vfx() -> void:
	VFX = {
		"slash":          {"type": "builtin", "radius": 30.0, "duration": 0.25, "r": 0.8, "g": 0.9, "b": 1.0, "a": 0.9},
		"heavy_slash":    {"type": "builtin", "radius": 45.0, "duration": 0.3,  "r": 1.0, "g": 0.85,"b": 0.2, "a": 0.9},
		"crit_hit":       {"type": "builtin", "radius": 20.0, "duration": 0.2,  "r": 1.0, "g": 0.4, "b": 0.1, "a": 1.0},
		"fireball":       {"type": "builtin", "radius": 25.0, "duration": 0.4,  "r": 1.0, "g": 0.5, "b": 0.1, "a": 0.9},
		"ice_spike":      {"type": "builtin", "radius": 20.0, "duration": 0.35, "r": 0.4, "g": 0.7, "b": 1.0, "a": 0.9},
		"lightning":      {"type": "builtin", "radius": 15.0, "duration": 0.2,  "r": 1.0, "g": 0.95,"b": 0.2, "a": 1.0},
		"arcane_burst":   {"type": "builtin", "radius": 35.0, "duration": 0.4,  "r": 0.8, "g": 0.3, "b": 1.0, "a": 0.9},
		"dark_energy":    {"type": "builtin", "radius": 30.0, "duration": 0.5,  "r": 0.3, "g": 0.0, "b": 0.5, "a": 0.8},
		"heal":           {"type": "builtin", "radius": 15.0, "duration": 0.3,  "r": 0.2, "g": 0.9, "b": 0.3, "a": 0.8},
		"holy_aura":      {"type": "builtin", "radius": 40.0, "duration": 0.6,  "r": 1.0, "g": 0.92,"b": 0.3, "a": 0.7},
		"shield_barrier": {"type": "builtin", "radius": 14.0, "duration": 0.3,  "r": 0.3, "g": 0.6, "b": 1.0, "a": 0.5},
		"poison_cloud":   {"type": "builtin", "radius": 20.0, "duration": 0.6,  "r": 0.2, "g": 0.8, "b": 0.1, "a": 0.6},
		"curse":          {"type": "builtin", "radius": 18.0, "duration": 0.5,  "r": 0.5, "g": 0.0, "b": 0.6, "a": 0.7},
		"death_burst":    {"type": "builtin", "radius": 25.0, "duration": 0.5,  "r": 0.6, "g": 0.6, "b": 0.6, "a": 0.8},
		"boss_death":     {"type": "builtin", "radius": 60.0, "duration": 1.0,  "r": 1.0, "g": 0.4, "b": 0.0, "a": 1.0},
	}

# ============================================================
# BACKGROUND DEFINITIONS
# ============================================================
func _init_backgrounds() -> void:
	BACKGROUNDS = {
		1: {"path": "res://assets/sprites/bg_stage_1.png", "name": "Forest"},
		2: {"path": "res://assets/sprites/bg_stage_2.png", "name": "Graveyard"},
		3: {"path": "res://assets/sprites/bg_stage_3.png", "name": "Dungeon"},
		4: {"path": "res://assets/sprites/bg_stage_3.png", "name": "Boss Arena"},
	}

# ============================================================
# SKILL ICON GRID (5 rows x 3 cols, 64x64 each)
# ============================================================
func _init_skill_icons() -> void:
	SKILL_ICONS = {
		"vanguard_slash":       {"col": 0, "row": 0},
		"iron_fortress":        {"col": 1, "row": 0},
		"fireball":             {"col": 2, "row": 0},
		"ice_spike":            {"col": 0, "row": 1},
		"lightning_bolt":       {"col": 1, "row": 1},
		"heal":                 {"col": 2, "row": 1},
		"holy_light":           {"col": 0, "row": 2},
		"blessing":             {"col": 1, "row": 2},
		"judgement_of_chronos": {"col": 2, "row": 2},
		"arrow_shot":           {"col": 0, "row": 3},
		"provoking_shout":      {"col": 1, "row": 3},
		"poison_arrow":         {"col": 2, "row": 3},
		"aegis_renewal":        {"col": 0, "row": 4},
		"blazing_charge":       {"col": 1, "row": 4},
		"raise_dead":           {"col": 2, "row": 4},
	}

# ============================================================
# PUBLIC API
# ============================================================

func get_hero_data(char_name: String) -> Dictionary:
	var data = HEROES.get(char_name, {})
	if data.is_empty():
		return {}
	var result = data.duplicate(true)
	if result.has("scale") and result["scale"] is Array:
		result["scale"] = Vector2(result["scale"][0], result["scale"][1])
	if result.has("offset") and result["offset"] is Array:
		result["offset"] = Vector2(result["offset"][0], result["offset"][1])
	return result

func get_enemy_data(enemy_type: String) -> Dictionary:
	var data = ENEMIES.get(enemy_type, {})
	if data.is_empty():
		return {}
	var result = data.duplicate(true)
	if result.has("scale") and result["scale"] is Array:
		result["scale"] = Vector2(result["scale"][0], result["scale"][1])
	if result.has("offset") and result["offset"] is Array:
		result["offset"] = Vector2(result["offset"][0], result["offset"][1])
	return result

func get_vfx_data(vfx_name: String) -> Dictionary:
	return VFX.get(vfx_name, {})

func get_background_data(stage_index: int) -> Dictionary:
	return BACKGROUNDS.get(stage_index, BACKGROUNDS.get(1, {}))

func get_skill_icon_data(skill_name: String) -> Dictionary:
	return SKILL_ICONS.get(skill_name, {})

func get_animation_row(entity_type: String, anim_state: String, is_hero: bool = false) -> int:
	var data = get_hero_data(entity_type) if is_hero else get_enemy_data(entity_type)
	if data.is_empty() or not data.has("anims"):
		return 0
	return data["anims"].get(anim_state, {"row": 0})["row"]

func get_animation_frame_count(entity_type: String, anim_state: String, is_hero: bool = false) -> int:
	var data = get_hero_data(entity_type) if is_hero else get_enemy_data(entity_type)
	if data.is_empty() or not data.has("anims"):
		return 1
	return data["anims"].get(anim_state, {"frames": 1})["frames"]
