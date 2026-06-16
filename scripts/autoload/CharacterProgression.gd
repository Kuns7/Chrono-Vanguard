extends Node

var level: int = 1
var exp: float = 50.0 # Spendable EXP currency
var skill_points: int = 0 # Deprecated, kept for compatibility

# Base stats for characters
var base_stats = {
	"Eldrin": {
		"hp": 300.0,
		"attack": 28.0,
		"defense": 8.0,
		"crit_rate": 0.05,
		"speed": 120.0,
		"mana": 100.0,
		"role": "Tank"
	},
	"Lyra": {
		"hp": 200.0,
		"attack": 15.0,
		"defense": 6.0,
		"crit_rate": 0.05,
		"speed": 130.0,
		"mana": 150.0,
		"role": "Healer"
	},
	"Caelen": {
		"hp": 160.0,
		"attack": 35.0,
		"defense": 4.0,
		"crit_rate": 0.15,
		"speed": 160.0,
		"mana": 80.0,
		"role": "DPS"
	},
	"Valerie": {
		"hp": 220.0,
		"attack": 20.0,
		"defense": 6.0,
		"crit_rate": 0.08,
		"speed": 140.0,
		"mana": 120.0,
		"role": "Support"
	}
}

# Incremental Stat Upgrades levels
var stat_upgrades = {
	"hp": 0,
	"attack": 0,
	"defense": 0,
	"crit_rate": 0,
	"speed": 0,
	"mana": 0
}

# Equipment upgrades
# +1 to +10, each level adds flat +5 Attack or +40 HP / +4 Defense (depending on type)
var equipment_levels = {
	"Eldrin": {"weapon": 0, "armor": 0, "accessory": 0},
	"Lyra": {"weapon": 0, "armor": 0, "accessory": 0},
	"Caelen": {"weapon": 0, "armor": 0, "accessory": 0},
	"Valerie": {"weapon": 0, "armor": 0, "accessory": 0}
}

# Skill Upgrades (Skill points allocated) - Deprecated but kept for compatibility
var skill_upgrades = {
	"vanguard_slash": 0,
	"iron_fortress": 0,
	"provoking_shout": 0,
	"blazing_charge": 0,
	"heavy_handed": 0,
	"judgement_of_chronos": 0,
	"aegis_renewal": 0
}

# Signals
signal level_up_triggered(new_level: int)
signal skill_learned(skill_name: String, new_level: int)

func get_exp_required(lvl: int) -> float:
	# Deprecated but kept for compatibility
	return 100.0 * pow(lvl, 1.5)

func add_exp(amount: float):
	exp += amount
	_recalculate_level()

func _recalculate_level():
	# Player Level is determined by total stat upgrades purchased
	var total_upgrades = stat_upgrades["hp"] + stat_upgrades["attack"] + stat_upgrades["defense"] + stat_upgrades["crit_rate"] + stat_upgrades["speed"] + stat_upgrades["mana"]
	level = 1 + int(total_upgrades / 5)

func level_up():
	# Deprecated but kept for compatibility
	level += 1
	skill_points += 1
	level_up_triggered.emit(level)

func get_stats(char_name: String) -> Dictionary:
	if not base_stats.has(char_name):
		return {}
	
	var base = base_stats[char_name]
	
	# Apply stat upgrades (mainly Eldrin since he is the player character in combat)
	var up_hp = stat_upgrades.get("hp", 0)
	var up_atk = stat_upgrades.get("attack", 0)
	var up_def = stat_upgrades.get("defense", 0)
	var up_crit = stat_upgrades.get("crit_rate", 0)
	var up_spd = stat_upgrades.get("speed", 0)
	var up_mana = stat_upgrades.get("mana", 0)
	
	# Stat scaling values per upgrade level
	var bonus_hp = up_hp * 15.0
	var bonus_atk = up_atk * 1.5
	var bonus_def = up_def * 1.0
	var bonus_crit = up_crit * 0.01
	var bonus_spd = up_spd * 2.0
	var bonus_mana = up_mana * 5.0
	
	# Calculate stat additions from equipment
	var weapon_lvl = equipment_levels[char_name]["weapon"]
	var armor_lvl = equipment_levels[char_name]["armor"]
	var acc_lvl = equipment_levels[char_name]["accessory"]
	
	var bonus_attack = weapon_lvl * 5.0
	var bonus_equip_hp = armor_lvl * 40.0
	var bonus_defense = armor_lvl * 4.0
	var bonus_equip_crit = acc_lvl * 0.02
	var cd_reduction = acc_lvl * 0.02 # 2% CDR per accessory level
	
	# Check if Valerie is in active party (she gives 20% CDR and movement speed)
	var speed_multiplier = 1.0
	if char_name != "Valerie" and GameManager.active_party.has("Valerie"):
		cd_reduction += 0.20
		speed_multiplier += 0.20
	
	return {
		"hp_max": int(base["hp"] + bonus_hp + bonus_equip_hp),
		"attack": int(base["attack"] + bonus_atk + bonus_attack),
		"defense": int(base["defense"] + bonus_def + bonus_defense),
		"crit_rate": base["crit_rate"] + bonus_crit + bonus_equip_crit,
		"speed": (base["speed"] + bonus_spd) * speed_multiplier,
		"mana_max": int(base["mana"] + bonus_mana),
		"cd_reduction": cd_reduction,
		"role": base["role"]
	}

func get_stat_upgrade_cost(stat_key: String) -> int:
	if not stat_upgrades.has(stat_key):
		return 9999
	var current_lvl = stat_upgrades[stat_key]
	var base_cost = 10
	match stat_key:
		"attack": base_cost = 15
		"crit_rate": base_cost = 20
		"speed": base_cost = 15
		"defense": base_cost = 12
		"mana": base_cost = 10
		"hp": base_cost = 10
	# Incremental pricing: cost increases by 15% per upgrade level
	return int(base_cost * pow(1.15, current_lvl))

func upgrade_stat(stat_key: String) -> bool:
	if not stat_upgrades.has(stat_key):
		return false
	var cost = get_stat_upgrade_cost(stat_key)
	if exp >= cost:
		exp -= cost
		stat_upgrades[stat_key] += 1
		_recalculate_level()
		GameManager.save_game_data()
		return true
	return false

func upgrade_skill(skill_name: String) -> bool:
	# Deprecated, keep for compatibility
	return false
