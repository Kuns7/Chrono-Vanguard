extends Node

# Signal definitions
signal combat_log_added(message: String)
signal player_hp_changed(current: int, max_val: int)
signal player_mp_changed(current: int, max_val: int)
signal enemy_hp_changed(current: int, max_val: int)
signal rewards_updated(gold: int, exp: int)

# Combat States
enum CombatState {
	PLAYER_TURN,
	ENEMY_TURN,
	PROCESSING,
	VICTORY,
	DEFEATED
}

var current_state: CombatState = CombatState.PROCESSING

# Combatants Stats
var player_hp: int = 0
var player_max_hp: int = 0
var player_mp: int = 0
var player_max_mp: int = 0
var player_attack: int = 0
var player_defense: int = 0

var enemy_name: String = "Shadow Slime"
var enemy_hp: int = 0
var enemy_max_hp: int = 0
var enemy_attack: int = 0
var enemy_defense: int = 0

# Reward accumulation
var accumulated_gold: int = 0
var accumulated_exp: int = 0

# Positions (Static layout offsets)
const PLAYER_X_POS: float = 300.0
const ENEMY_X_POS: float = 1620.0
const FIGHT_Y_POS: float = 540.0

func _ready() -> void:
	initialize_battle()

func initialize_battle() -> void:
	accumulated_gold = 0
	accumulated_exp = 0
	
	# Fetch Player stats from CharacterProgression autoload
	var stats = CharacterProgression.get_stats("Eldrin")
	player_max_hp = stats.get("hp_max", 500)
	player_hp = player_max_hp
	player_max_mp = stats.get("mana_max", 100)
	player_mp = player_max_mp
	player_attack = stats.get("attack", 45)
	player_defense = stats.get("defense", 20)
	
	player_hp_changed.emit(player_hp, player_max_hp)
	player_mp_changed.emit(player_mp, player_max_mp)
	
	spawn_next_enemy()
	combat_log_added.emit("Battle started! Eldrin stands ready.")
	
	# Start loop
	current_state = CombatState.PLAYER_TURN

func spawn_next_enemy() -> void:
	# Scales enemy stats based on Stage Index
	var stage = GameManager.current_stage_index
	enemy_name = EnemyData.get_boss_name(stage) if randf() < 0.2 else EnemyData.get_random_minion(stage)
	
	var multiplier = 1.0 + (stage * 0.5)
	enemy_max_hp = int(120 * multiplier)
	enemy_hp = enemy_max_hp
	enemy_attack = int(25 * multiplier)
	enemy_defense = int(10 * multiplier)
	
	enemy_hp_changed.emit(enemy_hp, enemy_max_hp)
	combat_log_added.emit("A wild %s appeared!" % enemy_name)

# --- Action Methods ---

func execute_player_attack() -> void:
	if current_state != CombatState.PLAYER_TURN:
		return
		
	current_state = CombatState.PROCESSING
	
	var damage = clampi(player_attack - enemy_defense, 5, 9999)
	enemy_hp = clampi(enemy_hp - damage, 0, enemy_max_hp)
	enemy_hp_changed.emit(enemy_hp, enemy_max_hp)
	combat_log_added.emit("Eldrin attacks %s for %d damage!" % [enemy_name, damage])
	
	# Check Enemy Defeated
	if enemy_hp <= 0:
		_on_enemy_defeated()
	else:
		await get_tree().create_timer(1.0).timeout
		current_state = CombatState.ENEMY_TURN
		execute_enemy_turn()

func execute_player_skill() -> void:
	if current_state != CombatState.PLAYER_TURN:
		return
	if player_mp < 20:
		combat_log_added.emit("Not enough MP!")
		return
		
	current_state = CombatState.PROCESSING
	player_mp -= 20
	player_mp_changed.emit(player_mp, player_max_mp)
	
	var damage = clampi(int(player_attack * 1.8) - enemy_defense, 10, 9999)
	enemy_hp = clampi(enemy_hp - damage, 0, enemy_max_hp)
	enemy_hp_changed.emit(enemy_hp, enemy_max_hp)
	combat_log_added.emit("Eldrin casts Vanguard Slash! Hits %s for %d damage!" % [enemy_name, damage])
	
	# Check Enemy Defeated
	if enemy_hp <= 0:
		_on_enemy_defeated()
	else:
		await get_tree().create_timer(1.0).timeout
		current_state = CombatState.ENEMY_TURN
		execute_enemy_turn()

func execute_enemy_turn() -> void:
	if current_state != CombatState.ENEMY_TURN:
		return
		
	var damage = clampi(enemy_attack - player_defense, 2, 9999)
	player_hp = clampi(player_hp - damage, 0, player_max_hp)
	player_hp_changed.emit(player_hp, player_max_hp)
	combat_log_added.emit("%s strikes Eldrin for %d damage!" % [enemy_name, damage])
	
	# Check Player Defeated
	if player_hp <= 0:
		_on_player_defeated()
	else:
		await get_tree().create_timer(1.0).timeout
		current_state = CombatState.PLAYER_TURN

func _on_enemy_defeated() -> void:
	# Accumulate rewards
	var gold_gain = randi_range(20, 50) * GameManager.current_stage_index
	var exp_gain = randi_range(30, 60) * GameManager.current_stage_index
	
	accumulated_gold += gold_gain
	accumulated_exp += exp_gain
	rewards_updated.emit(accumulated_gold, accumulated_exp)
	
	combat_log_added.emit("Defeated %s! Gained %d Gold, %d EXP." % [enemy_name, gold_gain, exp_gain])
	
	await get_tree().create_timer(1.5).timeout
	spawn_next_enemy()
	current_state = CombatState.PLAYER_TURN

func _on_player_defeated() -> void:
	current_state = CombatState.DEFEATED
	combat_log_added.emit("Eldrin has fallen!")
	
	# CRITICAL REQUIREMENT: Save accumulated EXP and Gold to player global inventory
	InventoryManager.gold += accumulated_gold
	CharacterProgression.add_exp(accumulated_exp)
	
	# Save the state changes to files
	GameManager.save_game_data()
	combat_log_added.emit("Retained all battle earnings: +%d Gold, +%d EXP!" % [accumulated_gold, accumulated_exp])
	
	# Transition out
	await get_tree().create_timer(2.0).timeout
	GameManager.fail_stage()
