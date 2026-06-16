extends Node2D

# Combat States
enum CombatState {
	PLAYER_TURN,
	ENEMY_TURN,
	PROCESSING,
	VICTORY,
	DEFEATED
}

var current_state: CombatState = CombatState.PROCESSING

# Stage configuration
var stage_index: int = 1
var current_wave: int = 0
var max_waves: int = 5
var elapsed_time: float = 0.0
var battle_ended: bool = false

# Player Stats (Eldrin)
var player_name: String = "Eldrin"
var player_hp: int = 0
var player_max_hp: int = 0
var player_mp: int = 0
var player_max_mp: int = 0
var player_attack: int = 0
var player_defense: int = 0

# Enemy Stats
var enemy_key: String = "slime"
var enemy_name: String = "Shadow Slime"
var enemy_hp: int = 0
var enemy_max_hp: int = 0
var enemy_attack: int = 0
var enemy_defense: int = 0
var enemy_level: int = 1

# Reward accumulation
var accumulated_gold: int = 0
var accumulated_exp: int = 0
var max_combo: int = 1
var total_damage_dealt: float = 0.0

# Skill Cooldowns (in turns)
var slash_cooldown_turns: int = 0
const SLASH_MAX_COOLDOWN: int = 3

# Node References
@onready var camera: Camera2D = $Camera2D
@onready var pause_menu: Panel = $GUI/PauseMenu

# Dynamic sprites and UI nodes
var player_sprite: Sprite2D = null
var enemy_sprite: Sprite2D = null

var hp_bar: ProgressBar = null
var mp_bar: ProgressBar = null
var enemy_hp_bar: ProgressBar = null
var enemy_lbl: Label = null
var log_lbl: RichTextLabel = null
var log_scroll: ScrollContainer = null

var btn_attack: Button = null
var btn_skill: Button = null
var btn_run: Button = null

# Sprite animation track variables
var player_anim_state: String = "idle"
var player_anim_time: float = 0.0
var enemy_anim_state: String = "idle"
var enemy_anim_time: float = 0.0

var custom_font: Font = null

func _ready() -> void:
	stage_index = GameManager.current_stage_index
	
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		custom_font = load("res://assets/fonts/m5x7.ttf")
		
	# 1. Setup Camera for full 1920x1080 viewport without sidescroll tracking
	if is_instance_valid(camera):
		camera.zoom = Vector2(1.0, 1.0)
		camera.global_position = Vector2(960, 540)
		
	# 2. Draw static battle background
	setup_battle_background()
	
	# 3. Clean up the old sidescrolling GUI elements
	if has_node("GUI/HUD"):
		get_node("GUI/HUD").hide()
	if has_node("GUI/WaveLabel"):
		get_node("GUI/WaveLabel").hide()
	if has_node("GUI/ComboLabel"):
		get_node("GUI/ComboLabel").hide()
		
	# 4. Programmatically build compact RPG-style Battle UI (Scaled up)
	setup_compact_battle_ui()
	
	# 5. Initialize Eldrin (Player)
	setup_player_combatant()
	
	# 6. Setup and Style PauseMenu (Scaled up)
	if is_instance_valid(pause_menu):
		pause_menu.custom_minimum_size = Vector2(480, 340)
		pause_menu.size = Vector2(480, 340)
		pause_menu.position = Vector2(960 - 240, 540 - 170)
		
		# Stylize pause buttons
		if has_node("GUI/PauseMenu/VBox/ResumeBtn"):
			var btn = get_node("GUI/PauseMenu/VBox/ResumeBtn")
			btn.pressed.connect(_on_resume_pressed)
			_style_btn(btn, Color("#252321"), Color("#edd1a1"), 28)
		if has_node("GUI/PauseMenu/VBox/QuitBtn"):
			var btn = get_node("GUI/PauseMenu/VBox/QuitBtn")
			btn.pressed.connect(_on_quit_pressed)
			_style_btn(btn, Color("#252321"), Color("#ff5555"), 28)
			
		# Stylize pause title
		for child in pause_menu.get_children():
			if child is VBoxContainer:
				child.add_theme_constant_override("separation", 20)
				for sub in child.get_children():
					if sub is Label:
						_style_label(sub, 42, Color("#edd1a1"))
	
	# 7. Start combat loop (Wave 1)
	start_next_wave()

func _process(delta: float) -> void:
	if not battle_ended:
		elapsed_time += delta
		
	# Update sprite frame-animations
	update_player_animation(delta)
	update_enemy_animation(delta)

# ============================================================
# COMBATANT INITIALIZATION & ANIMATION
# ============================================================

func setup_player_combatant() -> void:
	# Spawns Eldrin's Sprite2D permanently on the LEFT side (standing on Ground Y: 650)
	player_sprite = Sprite2D.new()
	player_sprite.name = "PlayerSprite"
	player_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(player_sprite)
	player_sprite.global_position = Vector2(450, 560)
	
	var data = SpriteRegistry.HEROES.get("Eldrin", {})
	if not data.is_empty():
		player_sprite.texture = load(data["tex_path"])
		player_sprite.hframes = data["hframes"]
		player_sprite.vframes = data["vframes"]
		# Scaled up character visuals by 2.2x of registry base scale
		player_sprite.scale = Vector2(data["scale"][0] * 2.2, data["scale"][1] * 2.2)
	
	# Fetch Eldrin stats
	var stats = CharacterProgression.get_stats("Eldrin")
	player_max_hp = stats.get("hp_max", 500)
	player_hp = player_max_hp
	player_max_mp = stats.get("mana_max", 100)
	player_mp = player_max_mp
	player_attack = stats.get("attack", 45)
	player_defense = stats.get("defense", 20)
	
	update_ui_bars()
	play_player_anim("idle")

func setup_enemy_combatant(type_key: String) -> void:
	# Removes previous enemy if any
	if is_instance_valid(enemy_sprite):
		enemy_sprite.queue_free()
		
	enemy_sprite = Sprite2D.new()
	enemy_sprite.name = "EnemySprite"
	enemy_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(enemy_sprite)
	enemy_sprite.global_position = Vector2(1470, 560)
	# Face Left towards Eldrin
	enemy_sprite.flip_h = true
	
	enemy_key = type_key
	var e_data = SpriteRegistry.ENEMIES.get(enemy_key, {})
	if not e_data.is_empty():
		enemy_sprite.texture = load(e_data["tex_path"])
		enemy_sprite.hframes = e_data["hframes"]
		enemy_sprite.vframes = e_data["vframes"]
		# Scaled up enemy visuals by 2.2x of registry base scale
		enemy_sprite.scale = Vector2(e_data["scale"][0] * 2.2, e_data["scale"][1] * 2.2)
		
		# Apply EnemyData tint modulation if it exists
		var e_stats = EnemyData.get_stats(enemy_key)
		if not e_stats.is_empty() and e_stats.has("tint"):
			enemy_sprite.modulate = e_stats["tint"]
		else:
			enemy_sprite.modulate = Color.WHITE
		
	# Determine randomized level based on stage index
	if stage_index == 1:
		enemy_level = randi_range(1, 3)
	elif stage_index == 2:
		enemy_level = randi_range(4, 10)
	elif stage_index == 3:
		enemy_level = randi_range(11, 15)
		
	# Double level in Hard difficulty
	if GameManager.current_difficulty == "Hard":
		enemy_level *= 2
		
	# Scale stats based on enemy level
	var mult = 1.0 + (enemy_level * 0.20)
	var base_hp = 140
	var base_atk = 28
	var base_def = 10
	
	if type_key.contains("boss"):
		base_hp = 450
		base_atk = 65
		base_def = 20
		enemy_name = "BOSS: " + type_key.replace("boss_", "").capitalize()
	else:
		enemy_name = type_key.capitalize()
		
	enemy_max_hp = int(base_hp * mult)
	enemy_hp = enemy_max_hp
	enemy_attack = int(base_atk * mult)
	enemy_defense = int(base_def * mult)
	
	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_bar.value = enemy_hp
	enemy_lbl.text = "%s (Lv %d)" % [enemy_name, enemy_level]
	
	play_enemy_anim("idle")

func update_player_animation(delta: float) -> void:
	var data = SpriteRegistry.HEROES.get("Eldrin", {})
	if data.is_empty() or not is_instance_valid(player_sprite):
		return
		
	var anim_data = data["anims"].get(player_anim_state, {"row": 0, "frames": 6, "loop": true})
	player_anim_time += delta
	var fps = data.get("fps", 8.0)
	var frame_idx = int(player_anim_time * fps)
	
	if frame_idx >= anim_data["frames"]:
		if anim_data["loop"]:
			frame_idx = frame_idx % anim_data["frames"]
		else:
			frame_idx = anim_data["frames"] - 1
			# Return to idle
			player_anim_state = "idle"
			player_anim_time = 0.0
			
	var row = anim_data["row"]
	player_sprite.frame = row * data["hframes"] + frame_idx

func update_enemy_animation(delta: float) -> void:
	var e_data = SpriteRegistry.ENEMIES.get(enemy_key, {})
	if e_data.is_empty() or not is_instance_valid(enemy_sprite):
		return
		
	var anims = e_data.get("anims", {})
	var anim_data = anims.get(enemy_anim_state, {"row": 0, "frames": 6, "loop": true})
	enemy_anim_time += delta
	var fps = e_data.get("fps", 6.0)
	var frame_idx = int(enemy_anim_time * fps)
	
	if frame_idx >= anim_data["frames"]:
		if anim_data["loop"]:
			frame_idx = frame_idx % anim_data["frames"]
		else:
			frame_idx = anim_data["frames"] - 1
			# Return to idle
			enemy_anim_state = "idle"
			enemy_anim_time = 0.0
			
	var row = anim_data["row"]
	enemy_sprite.frame = row * e_data["hframes"] + frame_idx

func play_player_anim(anim: String) -> void:
	player_anim_state = anim
	player_anim_time = 0.0

func play_enemy_anim(anim: String) -> void:
	enemy_anim_state = anim
	enemy_anim_time = 0.0

# ============================================================
# BATTLE MAIN STATE ENGINE
# ============================================================

func start_next_wave() -> void:
	current_wave += 1
	if current_wave > max_waves:
		end_battle_victory()
		return
		
	add_log_message("[color=#a7f070]=== WAVE %d / %d ===[/color]" % [current_wave, max_waves])
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	
	# Select enemy key
	var possible_enemies = ["slime"]
	if stage_index == 1:
		possible_enemies = ["slime", "zombie"] if current_wave < 5 else ["boss_wolf"]
	elif stage_index == 2:
		possible_enemies = ["skeleton", "zombie"] if current_wave < 5 else ["goblin"]
	else:
		possible_enemies = ["ogre", "necromancer"] if current_wave < 5 else ["boss_malakor"]
		
	var spawned_key = possible_enemies.pick_random()
	if current_wave == 5:
		# Final wave guarantees boss
		spawned_key = "boss_wolf" if stage_index == 1 else ("necromancer" if stage_index == 2 else "ogre")
		
	setup_enemy_combatant(spawned_key)
	
	start_player_turn()

func start_player_turn() -> void:
	current_state = CombatState.PLAYER_TURN
	
	# Decrement turn cooldowns
	if slash_cooldown_turns > 0:
		slash_cooldown_turns -= 1
		
	set_actions_disabled(false)
	update_action_buttons()

func execute_attack() -> void:
	if current_state != CombatState.PLAYER_TURN: return
	current_state = CombatState.PROCESSING
	set_actions_disabled(true)
	
	play_player_anim("attack")
	AudioManager.play_sfx("Sfx_Sword_Slash.wav")
	
	await get_tree().create_timer(0.6).timeout
	
	# Calculate hit & damage
	var damage = clampi(player_attack - enemy_defense, 12, 9999)
	enemy_hp = clampi(enemy_hp - damage, 0, enemy_max_hp)
	enemy_hp_bar.value = enemy_hp
	total_damage_dealt += damage
	
	play_enemy_anim("hurt")
	add_log_message("Eldrin strikes [color=#edd1a1]%s[/color] for [color=#ff5555]%d damage[/color]!" % [enemy_name, damage])
	
	# Check defeat
	if enemy_hp <= 0:
		handle_enemy_death()
	else:
		await get_tree().create_timer(0.8).timeout
		current_state = CombatState.ENEMY_TURN
		execute_enemy_turn()

func execute_skill() -> void:
	if current_state != CombatState.PLAYER_TURN: return
	if player_mp < 20:
		add_log_message("[color=#ff5555]Not enough Mana![/color]")
		AudioManager.play_sfx("Sfx_UI_Hover.wav")
		return
	if slash_cooldown_turns > 0:
		add_log_message("[color=#ff9855]Skill is on cooldown![/color]")
		return
		
	current_state = CombatState.PROCESSING
	set_actions_disabled(true)
	
	player_mp -= 20
	update_ui_bars()
	
	# Activate cooldown
	slash_cooldown_turns = SLASH_MAX_COOLDOWN + 1 # +1 because it decrements on next turn trigger
	
	play_player_anim("cast")
	AudioManager.play_sfx("Sfx_Magic_Chime.wav")
	
	await get_tree().create_timer(0.6).timeout
	
	var damage = clampi(int(player_attack * 2.2) - enemy_defense, 25, 9999)
	enemy_hp = clampi(enemy_hp - damage, 0, enemy_max_hp)
	enemy_hp_bar.value = enemy_hp
	total_damage_dealt += damage
	
	play_enemy_anim("hurt")
	add_log_message("Eldrin unleashes [color=#a7f070]VANGUARD SLASH[/color]! Hits [color=#ff5555]%d critical damage[/color] on %s!" % [damage, enemy_name])
	
	if enemy_hp <= 0:
		handle_enemy_death()
	else:
		await get_tree().create_timer(0.8).timeout
		current_state = CombatState.ENEMY_TURN
		execute_enemy_turn()

func execute_enemy_turn() -> void:
	if current_state != CombatState.ENEMY_TURN: return
	
	play_enemy_anim("attack")
	# Simple projectile or claw strike SFX
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	
	await get_tree().create_timer(0.6).timeout
	
	var damage = clampi(enemy_attack - player_defense, 5, 9999)
	player_hp = clampi(player_hp - damage, 0, player_max_hp)
	update_ui_bars()
	
	play_player_anim("hurt")
	add_log_message("[color=#ff9855]%s[/color] hits Eldrin for [color=#ff5555]%d damage[/color]!" % [enemy_name, damage])
	
	await get_tree().create_timer(0.8).timeout
	
	if player_hp <= 0:
		_on_player_defeated()
	else:
		start_player_turn()

func handle_enemy_death() -> void:
	play_enemy_anim("death")
	AudioManager.play_sfx("Sfx_Level_Ascend.wav")
	
	# Musuh level 1 memberikan 10 EXP dan 5 Gold, berskala dengan level
	var gold_gain = 5 * enemy_level
	var exp_gain = 10 * enemy_level
	
	# Boss memberikan hadiah 5x lipat
	if enemy_key.contains("boss"):
		gold_gain *= 5
		exp_gain *= 5
		
	accumulated_gold += gold_gain
	accumulated_exp += exp_gain
	
	add_log_message("[color=#F0E68C]%s has been defeated! Gained +%d Gold, +%d EXP.[/color]" % [enemy_name, gold_gain, exp_gain])
	
	# Senjata random (drop rate kecil: 10% untuk musuh biasa, 30% untuk boss)
	var drop_chance = 0.30 if enemy_key.contains("boss") else 0.10
	if randf() < drop_chance:
		var loot = InventoryManager.generate_random_loot(stage_index)
		var added = InventoryManager.add_item(loot)
		if added:
			add_log_message("[color=#a7f070]Loot dropped: %s (%s)![/color]" % [loot["name"], loot["rarity"].capitalize()])
		else:
			add_log_message("[color=#ff5555]Loot dropped but Inventory was full![/color]")
	
	await get_tree().create_timer(1.2).timeout
	start_next_wave()

func _on_player_defeated() -> void:
	current_state = CombatState.DEFEATED
	set_actions_disabled(true)
	play_player_anim("death")
	AudioManager.play_bgm("Requiem_of_Time.ogg")
	
	add_log_message("[color=#ff5555]Eldrin has fallen in battle![/color]")
	
	# CRITICAL REQUIREMENT: Retain rewards on death and save them programmatically
	InventoryManager.gold += accumulated_gold
	CharacterProgression.add_exp(accumulated_exp)
	GameManager.save_game_data()
	
	add_log_message("[color=#F0E68C]Earnings preserved: +%d Gold, +%d EXP saved to savefile.[/color]" % [accumulated_gold, accumulated_exp])
	
	var score_data = {
		"gold_earned": accumulated_gold,
		"exp_earned": accumulated_exp,
		"loot_dropped": "None",
		"victory": false
	}
	
	await get_tree().create_timer(3.0).timeout
	GameManager.complete_stage(score_data)

func execute_run() -> void:
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	add_log_message("Eldrin escapes back to town...")
	
	# Retain what was earned before fleeing
	InventoryManager.gold += accumulated_gold
	CharacterProgression.add_exp(accumulated_exp)
	GameManager.save_game_data()
	
	await get_tree().create_timer(1.0).timeout
	GameManager.change_state(GameManager.GameState.BASE_TOWN)

func end_battle_victory() -> void:
	battle_ended = true
	add_log_message("[color=#a7f070]VICTORY! Expedition Cleared![/color]")
	
	# Generate end-of-run item loot drop
	var loot = InventoryManager.generate_random_loot(stage_index)
	InventoryManager.add_item(loot)
	
	var score_data = {
		"gold_earned": accumulated_gold,
		"exp_earned": accumulated_exp,
		"loot_dropped": loot["name"],
		"victory": true
	}
	
	# Save accumulated gold & exp
	InventoryManager.gold += accumulated_gold
	CharacterProgression.add_exp(accumulated_exp)
	GameManager.save_game_data()
	
	await get_tree().create_timer(2.0).timeout
	GameManager.complete_stage(score_data)

# ============================================================
# COMPACT DYNAMIC UI GENERATION (BOTTOM PANEL - SCALED UP)
# ============================================================

func setup_compact_battle_ui() -> void:
	var canvas = $GUI
	
	# Create Main control wrapper
	var ctrl = Control.new()
	ctrl.name = "CompactBattleUI"
	ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ctrl)
	
	# Bottom Container (VBoxContainer / HBoxContainer Layout)
	# Enlarged height to 340 (positioned at Y: 740) to accommodate larger fonts and card buttons
	var bottom_panel = PanelContainer.new()
	bottom_panel.name = "BottomPanel"
	bottom_panel.custom_minimum_size = Vector2(1920, 340)
	bottom_panel.size = Vector2(1920, 340)
	bottom_panel.position = Vector2(0, 740)
	
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color("#141414")
	panel_sb.border_color = Color("#8c6a3c")
	panel_sb.set_border_width_all(4)
	panel_sb.corner_radius_top_left = 8
	panel_sb.corner_radius_top_right = 8
	bottom_panel.add_theme_stylebox_override("panel", panel_sb)
	ctrl.add_child(bottom_panel)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	bottom_panel.add_child(margin)
	
	var main_hbox = HBoxContainer.new()
	main_hbox.add_theme_constant_override("separation", 40)
	margin.add_child(main_hbox)
	
	# --- Left Side: Stats (HP/MP progressbars - SCALED) ---
	var stats_vbox = VBoxContainer.new()
	stats_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats_vbox.size_flags_stretch_ratio = 1.0
	stats_vbox.add_theme_constant_override("separation", 15)
	main_hbox.add_child(stats_vbox)
	
	var p_name = Label.new()
	p_name.text = "ELDRIN THE VANGUARD"
	_style_label(p_name, 28, Color("#a7f070")) # Large text
	stats_vbox.add_child(p_name)
	
	# HP Progress bar (Thicker, larger text)
	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(0, 36)
	hp_bar.show_percentage = true
	_style_bar(hp_bar, Color("#1e1e1e"), Color("#a7f070"))
	hp_bar.add_theme_font_size_override("font_size", 22)
	stats_vbox.add_child(hp_bar)
	
	# MP Progress bar (Thicker, larger text)
	mp_bar = ProgressBar.new()
	mp_bar.custom_minimum_size = Vector2(0, 36)
	mp_bar.show_percentage = true
	_style_bar(mp_bar, Color("#1e1e1e"), Color("#389cf2"))
	mp_bar.add_theme_font_size_override("font_size", 22)
	stats_vbox.add_child(mp_bar)
	
	# --- Middle Side: Actions (HBox of larger square card buttons with 64px scaled icons) ---
	var actions_hbox = HBoxContainer.new()
	actions_hbox.custom_minimum_size = Vector2(490, 0)
	actions_hbox.add_theme_constant_override("separation", 15)
	actions_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_hbox.add_child(actions_hbox)
	
	btn_attack = Button.new()
	_style_action_card(btn_attack, "res://assets/icons/icon_atk.png", "\n\n\nATTACK")
	btn_attack.pressed.connect(execute_attack)
	actions_hbox.add_child(btn_attack)
	
	btn_skill = Button.new()
	_style_action_card(btn_skill, "res://assets/icons/skill_slash.png", "\n\n\nSLASH")
	btn_skill.pressed.connect(execute_skill)
	actions_hbox.add_child(btn_skill)
	
	btn_run = Button.new()
	_style_action_card(btn_run, "res://assets/icons/icon_spd.png", "\n\n\nFLEE")
	btn_run.pressed.connect(execute_run)
	actions_hbox.add_child(btn_run)
	
	# --- Right Side: Combat Log (Larger font/box) ---
	log_scroll = ScrollContainer.new()
	log_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_scroll.size_flags_stretch_ratio = 1.3
	main_hbox.add_child(log_scroll)
	
	var log_panel = PanelContainer.new()
	var log_sb = StyleBoxFlat.new()
	log_sb.bg_color = Color("#0c0c0c")
	log_sb.border_color = Color("#2a2825")
	log_sb.set_border_width_all(1)
	log_panel.add_theme_stylebox_override("panel", log_sb)
	log_scroll.add_child(log_panel)
	
	log_lbl = RichTextLabel.new()
	log_lbl.bbcode_enabled = true
	log_lbl.custom_minimum_size = Vector2(480, 260)
	log_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if custom_font:
		log_lbl.add_theme_font_override("normal_font", custom_font)
	log_lbl.add_theme_font_size_override("normal_font_size", 22) # Larger text size
	log_lbl.scroll_active = true
	log_panel.add_child(log_lbl)
	
	# --- Enemy Status (Floats above enemy side - Enlarged) ---
	var enemy_panel = PanelContainer.new()
	enemy_panel.custom_minimum_size = Vector2(400, 110)
	# Positioned floating above enemy sprite Y-level
	enemy_panel.global_position = Vector2(1270, 340)
	var ep_sb = StyleBoxFlat.new()
	ep_sb.bg_color = Color("#1e1e1e")
	ep_sb.border_color = Color("#8c6a3c")
	ep_sb.set_border_width_all(3)
	ep_sb.corner_radius_top_left = 6
	ep_sb.corner_radius_top_right = 6
	ep_sb.corner_radius_bottom_left = 6
	ep_sb.corner_radius_bottom_right = 6
	enemy_panel.add_theme_stylebox_override("panel", ep_sb)
	ctrl.add_child(enemy_panel)
	
	var ep_margin = MarginContainer.new()
	ep_margin.add_theme_constant_override("margin_left", 15)
	ep_margin.add_theme_constant_override("margin_right", 15)
	ep_margin.add_theme_constant_override("margin_top", 10)
	ep_margin.add_theme_constant_override("margin_bottom", 10)
	enemy_panel.add_child(ep_margin)
	
	var ep_vbox = VBoxContainer.new()
	ep_vbox.add_theme_constant_override("separation", 10)
	ep_margin.add_child(ep_vbox)
	
	enemy_lbl = Label.new()
	_style_label(enemy_lbl, 28, Color("#ffffff"))
	ep_vbox.add_child(enemy_lbl)
	
	enemy_hp_bar = ProgressBar.new()
	enemy_hp_bar.custom_minimum_size = Vector2(0, 24)
	enemy_hp_bar.show_percentage = false
	_style_bar(enemy_hp_bar, Color("#0c0c0c"), Color("#ff5555"))
	ep_vbox.add_child(enemy_hp_bar)

# ============================================================
# UTILITY HELPER STYLINGS
# ============================================================

func add_log_message(msg: String) -> void:
	if is_instance_valid(log_lbl):
		log_lbl.append_text(msg + "\n")
		# Auto scroll to bottom
		await get_tree().create_timer(0.05).timeout
		log_scroll.scroll_vertical = 99999

func set_actions_disabled(val: bool) -> void:
	if val:
		if is_instance_valid(btn_attack): btn_attack.disabled = true
		if is_instance_valid(btn_skill): btn_skill.disabled = true
		if is_instance_valid(btn_run): btn_run.disabled = true
	else:
		update_action_buttons()

func update_action_buttons() -> void:
	var is_player_turn = (current_state == CombatState.PLAYER_TURN)
	
	if is_instance_valid(btn_attack):
		btn_attack.disabled = not is_player_turn
		
	if is_instance_valid(btn_skill):
		var can_use_skill = is_player_turn and (player_mp >= 20) and (slash_cooldown_turns == 0)
		btn_skill.disabled = not can_use_skill
		if slash_cooldown_turns > 0:
			btn_skill.text = "\n\n\nCD: %d T" % slash_cooldown_turns
		else:
			btn_skill.text = "\n\n\nSLASH"
			
	if is_instance_valid(btn_run):
		btn_run.disabled = not is_player_turn

func update_ui_bars() -> void:
	if is_instance_valid(hp_bar):
		hp_bar.max_value = player_max_hp
		hp_bar.value = player_hp
	if is_instance_valid(mp_bar):
		mp_bar.max_value = player_max_mp
		mp_bar.value = player_mp

func _style_label(lbl: Label, size: int, color: Color) -> void:
	if custom_font:
		lbl.add_theme_font_override("font", custom_font)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)

func _style_bar(bar: ProgressBar, bg: Color, fg: Color) -> void:
	var sb_bg = StyleBoxFlat.new()
	sb_bg.bg_color = bg
	sb_bg.corner_radius_top_left = 3
	sb_bg.corner_radius_top_right = 3
	sb_bg.corner_radius_bottom_left = 3
	sb_bg.corner_radius_bottom_right = 3
	
	var sb_fg = StyleBoxFlat.new()
	sb_fg.bg_color = fg
	sb_fg.corner_radius_top_left = 3
	sb_fg.corner_radius_top_right = 3
	sb_fg.corner_radius_bottom_left = 3
	sb_fg.corner_radius_bottom_right = 3
	
	bar.add_theme_stylebox_override("background", sb_bg)
	bar.add_theme_stylebox_override("fill", sb_fg)

func _style_btn(btn: Button, bg: Color, border: Color, font_size: int = 22) -> void:
	if custom_font:
		btn.add_theme_font_override("font", custom_font)
	btn.add_theme_font_size_override("font_size", font_size)
	
	var norm = StyleBoxFlat.new()
	norm.bg_color = bg
	norm.border_color = border
	norm.set_border_width_all(2)
	norm.corner_radius_top_left = 4
	norm.corner_radius_top_right = 4
	norm.corner_radius_bottom_left = 4
	norm.corner_radius_bottom_right = 4
	
	var hov = StyleBoxFlat.new()
	hov.bg_color = bg.lightened(0.1)
	hov.border_color = border.lightened(0.2)
	hov.set_border_width_all(2)
	hov.corner_radius_top_left = 4
	hov.corner_radius_top_right = 4
	hov.corner_radius_bottom_left = 4
	hov.corner_radius_bottom_right = 4
	
	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", norm)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	btn.add_theme_color_override("font_color", Color("#edd1a1"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#edd1a1"))
	btn.add_theme_color_override("font_disabled_color", Color("#555555"))

func _style_action_card(btn: Button, icon_path: String, text: String) -> void:
	if custom_font:
		btn.add_theme_font_override("font", custom_font)
	btn.add_theme_font_size_override("font_size", 20) # Enlarged font size
	
	btn.text = text
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	btn.custom_minimum_size = Vector2(150, 150) # Enlarged card bounds to 150x150
	
	# Scale up the icon size on the button card
	btn.add_theme_constant_override("icon_max_width", 64)
	
	if ResourceLoader.exists(icon_path):
		btn.icon = load(icon_path)
		
	var norm = StyleBoxFlat.new()
	norm.bg_color = Color("#252321")
	norm.border_color = Color("#edd1a1")
	norm.set_border_width_all(3) # Thicker borders
	norm.corner_radius_top_left = 6
	norm.corner_radius_top_right = 6
	norm.corner_radius_bottom_left = 6
	norm.corner_radius_bottom_right = 6
	
	var hov = StyleBoxFlat.new()
	hov.bg_color = Color("#2e2a27")
	hov.border_color = Color("#ffffff")
	hov.set_border_width_all(3)
	hov.corner_radius_top_left = 6
	hov.corner_radius_top_right = 6
	hov.corner_radius_bottom_left = 6
	hov.corner_radius_bottom_right = 6
	
	var dis = StyleBoxFlat.new()
	dis.bg_color = Color("#141414")
	dis.border_color = Color("#4a453e")
	dis.set_border_width_all(3)
	dis.corner_radius_top_left = 6
	dis.corner_radius_top_right = 6
	dis.corner_radius_bottom_left = 6
	dis.corner_radius_bottom_right = 6
	
	btn.add_theme_stylebox_override("normal", norm)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", norm)
	btn.add_theme_stylebox_override("disabled", dis)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	btn.add_theme_color_override("font_color", Color("#edd1a1"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_disabled_color", Color("#555555"))

func setup_battle_background() -> void:
	# Clean up any old backgrounds
	var bg = get_node_or_null("BG")
	if bg: bg.queue_free()
	for child in get_children():
		if child.name.begins_with("Sidescroller"):
			child.queue_free()
			
	# Custom styled 1920x1080 static background matching the active stage
	var sky_color = Color("#0a0a0f")
	var ground_color = Color("#11100f")
	var line_color = Color("#3f552f")
	
	if stage_index == 2:
		sky_color = Color("#050807")
		ground_color = Color("#0b0e0c")
		line_color = Color("#253f1f")
	elif stage_index == 3:
		sky_color = Color("#0f0605")
		ground_color = Color("#150c0b")
		line_color = Color("#55201a")
		
	# Sky (Y: 0 to 650)
	var sky = ColorRect.new()
	sky.name = "SidescrollerSky"
	sky.color = sky_color
	sky.size = Vector2(1920, 650)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky)
	
	# Ground (Y: 650 to 1080)
	var ground = ColorRect.new()
	ground.name = "SidescrollerGround"
	ground.color = ground_color
	ground.position = Vector2(0, 650)
	ground.size = Vector2(1920, 430)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	
	# Separation floor grass line
	var grass = ColorRect.new()
	grass.name = "SidescrollerGrass"
	grass.color = line_color
	grass.position = Vector2(0, 646)
	grass.size = Vector2(1920, 4)
	grass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grass)
	
	# Celestial moon/sun
	var moon = Polygon2D.new()
	moon.name = "Moon"
	moon.color = Color("#e8ffd5") if stage_index != 3 else Color("#ff7a3a")
	var points = PackedVector2Array()
	var r = 40.0
	for i in range(24):
		var angle = i * PI / 12.0
		points.append(Vector2(1450 + r * cos(angle), 180 + r * sin(angle)))
	moon.polygon = points
	add_child(moon)

# Pause handling (keep support for base system)
func toggle_pause() -> void:
	var paused = get_tree().paused
	get_tree().paused = not paused
	if get_tree().paused:
		pause_menu.show()
		# Bring PauseMenu to the front of all GUI nodes so it receives input and isn't blocked
		pause_menu.get_parent().move_child(pause_menu, pause_menu.get_parent().get_child_count() - 1)
	else:
		pause_menu.hide()

func _on_resume_pressed() -> void:
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	toggle_pause()

func _on_quit_pressed() -> void:
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	get_tree().paused = false
	GameManager.change_state(GameManager.GameState.BASE_TOWN)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		toggle_pause()
		get_viewport().set_input_as_handled()
