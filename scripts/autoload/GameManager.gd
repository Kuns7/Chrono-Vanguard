extends Node

enum GameState { MAIN_MENU, STORY_INTRO, BASE_TOWN, PLAYING, RESULT, GAMEOVER }
var current_state: GameState = GameState.MAIN_MENU

var unlocked_stage_index: int = 1
var current_stage_index: int = 0
var current_difficulty: String = "Normal"

var active_party: Array = ["Eldrin"]
var unlocked_characters: Array = ["Eldrin"]
var total_kills: int = 0
var character_behaviors: Dictionary = {"Lyra": "Aggressive", "Caelen": "Aggressive", "Valerie": "Aggressive"}

var current_score_data: Dictionary = {}

# Signals
signal state_changed(new_state: GameState)
signal party_updated

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS # Ensure GameManager always runs
	load_game_data()

func change_state(new_state: GameState):
	current_state = new_state
	state_changed.emit(new_state)
	
	match current_state:
		GameState.MAIN_MENU:
			get_tree().change_scene_to_file("res://scenes/main_menu/main_menu.tscn")
			AudioManager.play_bgm("Title_Theme_Aethelgard.ogg")
		GameState.STORY_INTRO:
			get_tree().change_scene_to_file("res://scenes/stages/story_intro.tscn")
			AudioManager.play_bgm("The_Fracture_History.ogg")
		GameState.BASE_TOWN:
			get_tree().change_scene_to_file("res://scenes/stages/base_town.tscn")
			AudioManager.play_bgm("Green_Fields_Challenger.ogg")
		GameState.PLAYING:
			# Scene loaded by load_stage
			pass
		GameState.RESULT:
			# Handled by result screen scene load
			get_tree().change_scene_to_file("res://scenes/stages/result_screen.tscn")
			AudioManager.play_bgm("Stage_Clear_Jingle.ogg")
		GameState.GAMEOVER:
			get_tree().change_scene_to_file("res://scenes/stages/game_over_screen.tscn")
			AudioManager.play_bgm("Requiem_of_Time.ogg")

func load_stage(stage_index: int, difficulty: String):
	current_stage_index = stage_index
	current_difficulty = difficulty
	change_state(GameState.PLAYING)
	
	# Load the stage scene
	var stage_scene_path = "res://scenes/stages/stage_%d.tscn" % stage_index
	get_tree().change_scene_to_file(stage_scene_path)
	
	# Play BGM depending on stage
	if stage_index == 3:
		AudioManager.play_bgm("Wrath_of_The_Sovereign.ogg")
	else:
		AudioManager.play_bgm("Clash_of_Steel.ogg")

func complete_stage(score_data: Dictionary):
	current_score_data = score_data
	
	# Update progression only on victory
	var is_victory = score_data.get("victory", false)
	if is_victory and current_stage_index == unlocked_stage_index:
		unlocked_stage_index = clampi(unlocked_stage_index + 1, 1, 3)
	
	# Save game
	save_game_data()
	
	# Transition to Result Screen
	change_state(GameState.RESULT)

func fail_stage():
	change_state(GameState.GAMEOVER)

func add_kills(count: int):
	total_kills += count
	save_game_data()

func recruit_valerie_gold() -> bool:
	return false

# Save and Load game data
func save_game_data():
	var save_dict = {
		"player_level": CharacterProgression.level,
		"player_exp": CharacterProgression.exp,
		"player_skill_points": CharacterProgression.skill_points,
		"current_stage": unlocked_stage_index,
		"party_members_unlocked": unlocked_characters,
		"active_party": active_party,
		"gold_count": InventoryManager.gold,
		"total_kills": total_kills,
		"character_behaviors": character_behaviors,
		"materials": InventoryManager.materials,
		"equipment_levels": CharacterProgression.equipment_levels,
		"skill_upgrades": CharacterProgression.skill_upgrades,
		"stat_upgrades": CharacterProgression.stat_upgrades
	}
	
	var file = FileAccess.open_encrypted_with_pass("user://save_game.dat", FileAccess.WRITE, "ChronosSecretKey123")
	if file:
		var json_string = JSON.stringify(save_dict)
		file.store_string(json_string)
		file.close()
		print("Game saved successfully.")
	else:
		print("Failed to save game data.")

func load_game_data():
	if not FileAccess.file_exists("user://save_game.dat"):
		print("No save game data found. Starting fresh.")
		return
		
	var file = FileAccess.open_encrypted_with_pass("user://save_game.dat", FileAccess.READ, "ChronosSecretKey123")
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_err = json.parse(json_string)
		if parse_err == OK:
			var data = json.get_data()
			if data is Dictionary:
				if data.has("player_level"): CharacterProgression.level = int(data["player_level"])
				if data.has("player_exp"): CharacterProgression.exp = float(data["player_exp"])
				if data.has("player_skill_points"): CharacterProgression.skill_points = int(data["player_skill_points"])
				if data.has("current_stage"): unlocked_stage_index = int(data["current_stage"])
				
				if data.has("party_members_unlocked"):
					unlocked_characters = Array(data["party_members_unlocked"])
				else:
					unlocked_characters = ["Eldrin"]
					
				if data.has("active_party"):
					active_party = Array(data["active_party"])
				else:
					active_party = ["Eldrin"]
					
				if data.has("gold_count"): InventoryManager.gold = int(data["gold_count"])
				if data.has("total_kills"): total_kills = int(data["total_kills"])
				if data.has("materials"): 
					for k in data["materials"].keys():
						InventoryManager.materials[k] = int(data["materials"][k])
				if data.has("equipment_levels"):
					for char_name in data["equipment_levels"].keys():
						if CharacterProgression.equipment_levels.has(char_name):
							for eq_type in data["equipment_levels"][char_name].keys():
								CharacterProgression.equipment_levels[char_name][eq_type] = int(data["equipment_levels"][char_name][eq_type])
				if data.has("skill_upgrades"):
					for skill_name in data["skill_upgrades"].keys():
						if CharacterProgression.skill_upgrades.has(skill_name):
							CharacterProgression.skill_upgrades[skill_name] = int(data["skill_upgrades"][skill_name])
				if data.has("stat_upgrades"):
					for k in data["stat_upgrades"].keys():
						if CharacterProgression.stat_upgrades.has(k):
							CharacterProgression.stat_upgrades[k] = int(data["stat_upgrades"][k])
				CharacterProgression._recalculate_level()
				if data.has("character_behaviors"):
					character_behaviors = Dictionary(data["character_behaviors"])
				print("Game loaded successfully.")
				party_updated.emit()
		else:
			print("Error parsing save game data JSON.")
	else:
		print("Failed to decrypt save game data.")

func reset_game_progress():
	# Delete save file on disk to guarantee a clean slate
	if FileAccess.file_exists("user://save_game.dat"):
		var err = DirAccess.remove_absolute("user://save_game.dat")
		if err == OK:
			print("Deleted save game file on disk successfully.")
		else:
			print("Failed to delete save game file: ", err)
			
	# Reset Character Progression
	CharacterProgression.level = 1
	CharacterProgression.exp = 50.0
	CharacterProgression.skill_points = 0
	CharacterProgression.stat_upgrades = {
		"hp": 0,
		"attack": 0,
		"defense": 0,
		"crit_rate": 0,
		"speed": 0,
		"mana": 0
	}
	CharacterProgression.equipment_levels = {
		"Eldrin": {"weapon": 0, "armor": 0, "accessory": 0},
		"Lyra": {"weapon": 0, "armor": 0, "accessory": 0},
		"Caelen": {"weapon": 0, "armor": 0, "accessory": 0},
		"Valerie": {"weapon": 0, "armor": 0, "accessory": 0}
	}
	CharacterProgression.skill_upgrades = {
		"vanguard_slash": 0,
		"iron_fortress": 0,
		"provoking_shout": 0,
		"blazing_charge": 0,
		"heavy_handed": 0,
		"judgement_of_chronos": 0,
		"aegis_renewal": 0
	}
	
	# Reset Inventory
	InventoryManager.gold = 1500
	InventoryManager.materials = {
		"rusty_iron": 5,
		"elven_wood": 0,
		"mithril": 0
	}
	InventoryManager.inventory_slots.clear()
	InventoryManager.inventory_slots.resize(40)
	InventoryManager.add_item({
		"id": "rusty_sword_01",
		"name": "Rusty Greatsword",
		"type": "weapon",
		"rarity": "common",
		"stat_boost": {"attack": 0}
	})
	InventoryManager.add_item({
		"id": "old_chainmail_01",
		"name": "Battered Chainmail",
		"type": "armor",
		"rarity": "common",
		"stat_boost": {"hp": 0}
	})
	
	# Reset GameManager State
	unlocked_stage_index = 1
	current_stage_index = 0
	current_difficulty = "Normal"
	active_party = ["Eldrin"]
	unlocked_characters = ["Eldrin"]
	total_kills = 0
	character_behaviors = {"Lyra": "Aggressive", "Caelen": "Aggressive", "Valerie": "Aggressive"}
	current_score_data = {}
	
	party_updated.emit()
	print("Game progress has been reset successfully.")


