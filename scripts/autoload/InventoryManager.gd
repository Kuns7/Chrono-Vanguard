extends Node

var gold: int = 1500 # Starting gold
var materials = {
	"rusty_iron": 5,
	"elven_wood": 0,
	"mithril": 0
}

# 8x5 grid inventory
var inventory_slots: Array = []

# Equipment structure
# Items can be weapon, armor, accessory.
# Rarity: common (#FFFFFF), rare (#00FF00), epic (#0000FF), legendary (#FFD700)

func _ready():
	inventory_slots.resize(40)
	# Add some starter items
	add_item({
		"id": "rusty_sword_01",
		"name": "Rusty Greatsword",
		"type": "weapon",
		"rarity": "common",
		"stat_boost": {"attack": 0}
	})
	add_item({
		"id": "old_chainmail_01",
		"name": "Battered Chainmail",
		"type": "armor",
		"rarity": "common",
		"stat_boost": {"hp": 0}
	})

func add_item(item: Dictionary) -> bool:
	for i in range(40):
		if inventory_slots[i] == null:
			inventory_slots[i] = item
			return true
	return false # Inventory full

func remove_item_at(index: int) -> Dictionary:
	if index >= 0 and index < 40:
		var item = inventory_slots[index]
		inventory_slots[index] = null
		return item if item else {}
	return {}

func get_item_at(index: int) -> Dictionary:
	if index >= 0 and index < 40:
		return inventory_slots[index] if inventory_slots[index] else {}
	return {}

func generate_random_loot(stage_index: int) -> Dictionary:
	var rarities = ["common", "rare", "epic", "legendary"]
	var rarity_weights = [0.70, 0.20, 0.08, 0.02]
	
	# Increase drop rate of legendary in hard mode
	if GameManager.current_difficulty == "Hard":
		rarity_weights = [0.55, 0.25, 0.15, 0.05] # legendary +15% drop rate relative to common or scaled
		
	var rng = randf()
	var selected_rarity = "common"
	var cumulative = 0.0
	for i in range(rarities.size()):
		cumulative += rarity_weights[i]
		if rng <= cumulative:
			selected_rarity = rarities[i]
			break
			
	var types = ["weapon", "armor", "accessory"]
	var selected_type = types.pick_random()
	
	var item_names = {
		"weapon": ["Iron Greatsword", "Ranger Longbow", "Cleric Mace", "Chrono Staff"],
		"armor": ["Steel Plate", "Forest Robes", "Holy Vestments", "Temporal Cloak"],
		"accessory": ["Ring of Haste", "Amulet of Might", "Temporal Watch", "Bonds of Fate Ring"]
	}
	
	var name = item_names[selected_type].pick_random()
	if selected_rarity != "common":
		name = selected_rarity.capitalize() + " " + name
		
	var item = {
		"id": str(Time.get_ticks_msec()) + "_" + str(randi() % 1000),
		"name": name,
		"type": selected_type,
		"rarity": selected_rarity,
		"stat_boost": {}
	}
	
	# Base stats
	var attack_boost = 0
	var hp_boost = 0
	var defense_boost = 0
	var crit_boost = 0.0
	
	if selected_type == "weapon":
		attack_boost = (stage_index * 8) + (rarities.find(selected_rarity) * 5)
		item["stat_boost"]["attack"] = attack_boost
	elif selected_type == "armor":
		hp_boost = (stage_index * 60) + (rarities.find(selected_rarity) * 40)
		defense_boost = (stage_index * 3) + (rarities.find(selected_rarity) * 2)
		item["stat_boost"]["hp"] = hp_boost
		item["stat_boost"]["defense"] = defense_boost
	elif selected_type == "accessory":
		crit_boost = 0.02 + (rarities.find(selected_rarity) * 0.02)
		item["stat_boost"]["crit_rate"] = crit_boost
		
	# Sub stats based on rarity
	var sub_stats = {}
	var rarity_idx = rarities.find(selected_rarity)
	if rarity_idx >= 1: # Rare
		sub_stats["crit_rate"] = 0.02
	if rarity_idx >= 2: # Epic
		sub_stats["speed"] = 10.0
		sub_stats["hp"] = 40
	if rarity_idx >= 3: # Legendary
		sub_stats["crit_rate"] = 0.05
		sub_stats["speed"] = 15.0
		sub_stats["hp"] = 100
		item["passive"] = "Vanguard's Resolve: Setiap kehilangan 10% HP, Defense meningkat sebesar 5%"
		
	item["sub_stats"] = sub_stats
	return item
