## EnemyData.gd — Autoload Singleton
## Data-driven enemy stats repository.
## Extends the original enemy type system with the new Tier 2 + Boss entries.
## No hardcoded stats inside enemy.gd — everything lives here.
##
## Enemy entries follow this schema:
##   "hp"          : float  — base max HP
##   "attack"      : float  — base attack power
##   "speed"       : float  — movement speed (0 = stationary)
##   "gold"        : int    — gold dropped on death
##   "exp"         : float  — EXP dropped on death
##   "attack_delay": float  — seconds between attacks
##   "attack_range": float  — melee or ranged radius
##   "is_boss"     : bool   — boss flag
##   "is_elite"    : bool   — elite flag
##   "tint"        : Color  — visual tint (for fallback sprites)
##   "scale_mult"  : float  — extra scale multiplier on top of registry scale
##   "phase_hp"    : float  — HP percentage to trigger phase 2 (boss only)
##   "ai_type"     : String — "melee","ranged","stationary","charge","float"
##   "death_vfx"   : String — VFX key for death effect (from VFXManager)
##
extends Node

var ENEMY_STATS: Dictionary = {
	# ======================================================
	# TIER 0 — Basic (Original System)
	# ======================================================
	"slime": {
		"hp": 80.0, "attack": 12.0, "speed": 50.0,
		"gold": 15, "exp": 15.0, "attack_delay": 1.5, "attack_range": 20.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.4, 0.8, 1.0), "scale_mult": 1.0,
		"ai_type": "leap", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"scout": {
		"hp": 150.0, "attack": 22.0, "speed": 90.0,
		"gold": 30, "exp": 35.0, "attack_delay": 2.0, "attack_range": 30.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.8, 0.3, 0.2), "scale_mult": 1.0,
		"ai_type": "charge", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"archer": {
		"hp": 110.0, "attack": 18.0, "speed": 75.0,
		"gold": 25, "exp": 30.0, "attack_delay": 2.2, "attack_range": 150.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.3, 0.7, 0.3), "scale_mult": 1.0,
		"ai_type": "ranged", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"skeleton": {
		"hp": 250.0, "attack": 28.0, "speed": 45.0,
		"gold": 40, "exp": 50.0, "attack_delay": 1.8, "attack_range": 25.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(1.0, 1.0, 1.0), "scale_mult": 1.0,
		"ai_type": "melee", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"imp": {
		"hp": 90.0, "attack": 20.0, "speed": 100.0,
		"gold": 30, "exp": 35.0, "attack_delay": 1.5, "attack_range": 130.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.5, 0.1, 0.6), "scale_mult": 1.0,
		"ai_type": "ranged", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},

	# ======================================================
	# TIER 1 — New from Asset Pack
	# ======================================================
	"zombie": {
		"hp": 180.0, "attack": 20.0, "speed": 35.0,
		"gold": 25, "exp": 35.0, "attack_delay": 2.5, "attack_range": 28.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.5, 0.7, 0.4), "scale_mult": 1.0,
		"ai_type": "melee", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},

	# ======================================================
	# TIER 2 — New from Asset Pack
	# ======================================================
	"goblin": {
		"hp": 120.0, "attack": 24.0, "speed": 110.0,
		"gold": 35, "exp": 45.0, "attack_delay": 1.2, "attack_range": 22.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.4, 0.8, 0.3), "scale_mult": 1.0,
		"ai_type": "charge", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"ogre": {
		"hp": 800.0, "attack": 55.0, "speed": 55.0,
		"gold": 120, "exp": 150.0, "attack_delay": 3.0, "attack_range": 40.0,
		"is_boss": false, "is_elite": true,
		"tint": Color(0.6, 0.5, 0.4), "scale_mult": 1.5,
		"ai_type": "melee", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"lich": {
		"hp": 600.0, "attack": 40.0, "speed": 55.0,
		"gold": 110, "exp": 130.0, "attack_delay": 3.5, "attack_range": 160.0,
		"is_boss": false, "is_elite": true,
		"tint": Color(0.4, 0.1, 0.6), "scale_mult": 1.2,
		"ai_type": "float", "death_vfx": "arcane_burst",
		"phase_hp": 0.0
	},

	# ======================================================
	# ELITE (Original)
	# ======================================================
	"orc": {
		"hp": 1200.0, "attack": 55.0, "speed": 70.0,
		"gold": 150, "exp": 180.0, "attack_delay": 2.5, "attack_range": 40.0,
		"is_boss": false, "is_elite": true,
		"tint": Color(0.3, 0.5, 0.3), "scale_mult": 1.0,
		"ai_type": "melee", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"queen": {
		"hp": 950.0, "attack": 40.0, "speed": 0.0,
		"gold": 130, "exp": 150.0, "attack_delay": 3.0, "attack_range": 80.0,
		"is_boss": false, "is_elite": true,
		"tint": Color(0.8, 0.1, 0.9), "scale_mult": 1.0,
		"ai_type": "stationary", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"necromancer": {
		"hp": 800.0, "attack": 35.0, "speed": 60.0,
		"gold": 120, "exp": 140.0, "attack_delay": 4.0, "attack_range": 160.0,
		"is_boss": false, "is_elite": true,
		"tint": Color(0.2, 0.1, 0.3), "scale_mult": 1.0,
		"ai_type": "ranged", "death_vfx": "dark_energy",
		"phase_hp": 0.0
	},

	# ======================================================
	# BOSSES — Original
	# ======================================================
	"boss_wolf": {
		"hp": 5000.0, "attack": 70.0, "speed": 120.0,
		"gold": 1000, "exp": 1200.0, "attack_delay": 2.0, "attack_range": 80.0,
		"is_boss": true, "is_elite": false,
		"tint": Color(0.6, 0.6, 0.8), "scale_mult": 1.0,
		"ai_type": "charge", "death_vfx": "boss_death",
		"phase_hp": 0.50
	},
	"wolf_minion": {
		"hp": 120.0, "attack": 15.0, "speed": 85.0,
		"gold": 20, "exp": 25.0, "attack_delay": 1.6, "attack_range": 25.0,
		"is_boss": false, "is_elite": false,
		"tint": Color(0.9, 0.9, 1.0), "scale_mult": 1.0,
		"ai_type": "melee", "death_vfx": "death_burst",
		"phase_hp": 0.0
	},
	"boss_ent": {
		"hp": 12000.0, "attack": 110.0, "speed": 0.0,
		"gold": 2500, "exp": 3000.0, "attack_delay": 3.5, "attack_range": 250.0,
		"is_boss": true, "is_elite": false,
		"tint": Color(0.4, 0.3, 0.2), "scale_mult": 1.0,
		"ai_type": "stationary", "death_vfx": "boss_death",
		"phase_hp": 0.50
	},
	"boss_malakor": {
		"hp": 30000.0, "attack": 180.0, "speed": 80.0,
		"gold": 10000, "exp": 12000.0, "attack_delay": 2.5, "attack_range": 100.0,
		"is_boss": true, "is_elite": false,
		"tint": Color(0.9, 0.1, 0.1), "scale_mult": 1.0,
		"ai_type": "melee", "death_vfx": "boss_death",
		"phase_hp": 0.40
	},

	# ======================================================
	# BOSSES — New from Asset Pack
	# ======================================================
	"dullahan": {
		"hp": 8000.0, "attack": 90.0, "speed": 95.0,
		"gold": 1500, "exp": 1800.0, "attack_delay": 2.2, "attack_range": 70.0,
		"is_boss": true, "is_elite": false,
		"tint": Color(0.3, 0.3, 0.5), "scale_mult": 1.0,
		"ai_type": "charge", "death_vfx": "boss_death",
		"phase_hp": 0.50
	},
	"slime_king": {
		"hp": 15000.0, "attack": 85.0, "speed": 60.0,
		"gold": 3000, "exp": 3500.0, "attack_delay": 3.0, "attack_range": 90.0,
		"is_boss": true, "is_elite": false,
		"tint": Color(0.5, 0.9, 0.5), "scale_mult": 1.0,
		"ai_type": "leap", "death_vfx": "boss_death",
		"phase_hp": 0.50
	},
}

# ============================================================
# PUBLIC API
# ============================================================

func get_stats(enemy_type: String) -> Dictionary:
	return ENEMY_STATS.get(enemy_type, {})

func get_stat(enemy_type: String, stat_key: String, default_val = 0):
	var stats = get_stats(enemy_type)
	return stats.get(stat_key, default_val)

func apply_difficulty(base_stats: Dictionary, difficulty: String) -> Dictionary:
	var result = base_stats.duplicate()
	if difficulty == "Hard":
		result["hp"] *= 2.5
		result["attack"] *= 1.8
		result["gold"] = int(result["gold"] * 2.5)
		result["exp"] *= 2.0
		result["attack_delay"] *= 0.6
	return result

func is_boss(enemy_type: String) -> bool:
	return get_stat(enemy_type, "is_boss", false)

func is_elite(enemy_type: String) -> bool:
	return get_stat(enemy_type, "is_elite", false)

func get_all_enemy_types() -> Array:
	return ENEMY_STATS.keys()
