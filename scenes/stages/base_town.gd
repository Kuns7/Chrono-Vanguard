extends Control

# Tab nodes
@onready var tab_container = $TabContainer

# Tab Map
@onready var stage_1_btn = $TabContainer/Map/VBox/StageButtons/Stage1Button
@onready var stage_2_btn = $TabContainer/Map/VBox/StageButtons/Stage2Button
@onready var stage_3_btn = $TabContainer/Map/VBox/StageButtons/Stage3Button
@onready var diff_toggle = $TabContainer/Map/VBox/DiffContainer/DiffToggle
@onready var enter_stage_btn = $TabContainer/Map/VBox/EnterStageButton
@onready var stage_info_label = $TabContainer/Map/VBox/StageInfoLabel

# Tab Heroes
@onready var hero_list = $TabContainer/Heroes/HBox/LeftPanel/HeroList
@onready var hero_stats_label = $TabContainer/Heroes/HBox/RightPanel/StatsLabel
@onready var skill_points_label = $TabContainer/Heroes/HBox/RightPanel/SkillPointsLabel
@onready var skill_tree_list = $TabContainer/Heroes/HBox/RightPanel/ScrollContainer/SkillTreeList

# Tab Inventory
@onready var gold_label = $TabContainer/Inventory/TopPanel/GoldLabel
@onready var materials_label = $TabContainer/Inventory/TopPanel/MaterialsLabel
@onready var grid_container = $TabContainer/Inventory/GridContainer
@onready var item_info_label = $TabContainer/Inventory/InfoPanel/ItemInfoLabel
@onready var equip_hero_btn = $TabContainer/Inventory/InfoPanel/EquipHeroButton

# Tab Blacksmith
@onready var bs_hero_list = $TabContainer/Blacksmith/VBox/HBox/HeroList
@onready var bs_equip_type = $TabContainer/Blacksmith/VBox/HBox/EquipType
@onready var bs_upgrade_info = $TabContainer/Blacksmith/VBox/UpgradeInfo
@onready var bs_upgrade_btn = $TabContainer/Blacksmith/VBox/UpgradeButton

# Tab Tavern
@onready var tavern_status = $TabContainer/Tavern/VBox/StatusLabel
@onready var recruit_lyra_info = $TabContainer/Tavern/VBox/Recruits/LyraInfo
@onready var recruit_caelen_info = $TabContainer/Tavern/VBox/Recruits/CaelenInfo
@onready var recruit_valerie_btn = $TabContainer/Tavern/VBox/Recruits/ValerieButton
@onready var behavior_lyra_opt = $TabContainer/Tavern/VBox/Behaviors/LyraOpt
@onready var behavior_caelen_opt = $TabContainer/Tavern/VBox/Behaviors/CaelenOpt
@onready var behavior_valerie_opt = $TabContainer/Tavern/VBox/Behaviors/ValerieOpt

# State variables
var selected_stage: int = 1
var selected_hero: String = "Eldrin"
var selected_item_idx: int = -1
var selected_bs_hero: String = "Eldrin"
var selected_bs_type: String = "weapon"

var selected_tavern_hero: String = "Lyra"
var selected_tavern_tab: String = "crew"
var selected_skill_key: String = "vanguard_slash"

var custom_font: Font = null

func _ready():
	# Play Base Town Theme
	AudioManager.play_bgm("Green_Fields_Challenger.ogg")
	
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		custom_font = load("res://assets/fonts/m5x7.ttf")
		
	# Create and apply a global theme to root control for automatic font scaling
	var global_theme = Theme.new()
	if custom_font:
		global_theme.default_font = custom_font
		global_theme.set_font("font", "Label", custom_font)
		global_theme.set_font("font", "Button", custom_font)
		global_theme.set_font("font", "OptionButton", custom_font)
	global_theme.set_font_size("font_size", "Label", 28)
	global_theme.set_font_size("font_size", "Button", 26)
	global_theme.set_font_size("font_size", "OptionButton", 24)
	self.theme = global_theme
		
	# Hide legacy static UI layouts to prevent collision with our dynamic custom controls
	$TabContainer/Map/VBox.hide()
	$TabContainer/Heroes/HBox.hide()
	$TabContainer/Inventory/TopPanel.hide()
	$TabContainer/Inventory/GridContainer.hide()
	$TabContainer/Inventory/InfoPanel.hide()
	$TabContainer/Blacksmith/VBox.hide()
	$TabContainer/Tavern/VBox.hide()
	
	# Style TabContainer using custom flat styles
	var tc_panel = _create_style_flat(Color("#141414"), Color("#8c6a3c"), 3, 6)
	$TabContainer.add_theme_stylebox_override("panel", tc_panel)
	
	var tab_sel = _create_style_flat(Color("#252321"), Color("#edd1a1"), 2, 4)
	var tab_unsel = _create_style_flat(Color("#1e1e1e"), Color("#2a2825"), 2, 4)
	
	# Give generous padding so the 96px icons fit beautifully
	tab_sel.content_margin_left = 40
	tab_sel.content_margin_right = 40
	tab_sel.content_margin_top = 12
	tab_sel.content_margin_bottom = 12
	
	tab_unsel.content_margin_left = 40
	tab_unsel.content_margin_right = 40
	tab_unsel.content_margin_top = 12
	tab_unsel.content_margin_bottom = 12
	
	$TabContainer.add_theme_stylebox_override("tab_selected", tab_sel)
	$TabContainer.add_theme_stylebox_override("tab_unselected", tab_unsel)
	$TabContainer.add_theme_stylebox_override("tab_hovered", tab_sel)
	
	if custom_font:
		$TabContainer.add_theme_font_override("font", custom_font)
	$TabContainer.add_theme_font_size_override("font_size", 24)
	$TabContainer.add_theme_color_override("font_selected_color", Color("#ffffff"))
	$TabContainer.add_theme_color_override("font_unselected_color", Color("#edd1a1"))
	$TabContainer.add_theme_color_override("font_hovered_color", Color("#ffffff"))
	$TabContainer.add_theme_constant_override("icon_max_width", 96)
	
	# Set Tab Icons only and clear texts for Map, Heroes/Skill, Inventory, Blacksmith, Tavern
	var icons = {
		0: "res://assets/icons/icon_spd.png",
		1: "res://assets/icons/icon_atk.png",
		2: "res://assets/icons/icon_gold.png",
		3: "res://assets/icons/icon_def.png",
		4: "res://assets/icons/skill_shout.png"
	}
	for i in range(5):
		$TabContainer.set_tab_title(i, "")
		if ResourceLoader.exists(icons[i]):
			$TabContainer.set_tab_icon(i, load(icons[i]))
			
	# Hide Tavern tab (Recruitment and crew management) since we only have Eldrin
	tab_container.set_tab_hidden(4, true)
	
	# Initialize tabs
	update_map_tab()
	update_heroes_tab()
	update_inventory_tab()
	update_blacksmith_tab()
	update_tavern_tab()
	
	# Tab index change sound
	tab_container.tab_changed.connect(func(_idx): 
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		update_inventory_tab() # Refresh items/gold in case changed
		update_heroes_tab()
		update_blacksmith_tab()
		update_tavern_tab()
	)

# ----------------- MAP SELECT TAB -----------------
func select_stage(idx: int):
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	selected_stage = idx
	update_map_tab()

func _on_diff_toggle():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	if GameManager.current_difficulty == "Normal":
		GameManager.current_difficulty = "Hard"
	else:
		GameManager.current_difficulty = "Normal"
	GameManager.save_game_data()
	update_map_tab()

func _on_enter_stage_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	GameManager.load_stage(selected_stage, GameManager.current_difficulty)

func update_map_tab():
	# Hide legacy static UI layouts
	var static_vbox = $TabContainer/Map/VBox
	if static_vbox:
		static_vbox.hide()
		
	# Clean up ALL dynamically created children of Map control immediately
	for child in $TabContainer/Map.get_children():
		if child.name != "VBox":
			$TabContainer/Map.remove_child(child)
			child.queue_free()
			
	# Base background: solid dark charcoal #141414
	var bg_rect = ColorRect.new()
	bg_rect.name = "MapBG"
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$TabContainer/Map.add_child(bg_rect)

	# Main MarginContainer for padding (shrunk to fit larger text)
	var margin_container = MarginContainer.new()
	margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin_container.add_theme_constant_override("margin_left", 15)
	margin_container.add_theme_constant_override("margin_right", 15)
	margin_container.add_theme_constant_override("margin_top", 10)
	margin_container.add_theme_constant_override("margin_bottom", 10)
	$TabContainer/Map.add_child(margin_container)
	
	# Main VBoxContainer
	var main_vbox = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 10)
	main_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin_container.add_child(main_vbox)
	
	# Title Row (HBox)
	var title_hbox = HBoxContainer.new()
	title_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(title_hbox)
	
	# Spacer Left
	var spacer_left = Control.new()
	spacer_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_hbox.add_child(spacer_left)
	
	# Title Label
	var title_lbl = Label.new()
	title_lbl.text = "SELECT EXPEDITION STAGE"
	_style_control(title_lbl, 32, Color("#ffffff"))
	title_hbox.add_child(title_lbl)
	
	# Spacer Right
	var spacer_right = Control.new()
	spacer_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_hbox.add_child(spacer_right)
	
	# Return to Main Menu Button
	var menu_btn = Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(120, 36)
	_style_button(menu_btn, Color("#252321"), Color("#8c6a3c"), 16)
	menu_btn.pressed.connect(func():
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		GameManager.change_state(GameManager.GameState.MAIN_MENU)
	)
	title_hbox.add_child(menu_btn)
	
	# Exit Button
	var exit_btn = Button.new()
	exit_btn.text = "EXIT"
	exit_btn.custom_minimum_size = Vector2(80, 36)
	_style_button(exit_btn, Color("#5a1818"), Color("#ff5555"), 16)
	exit_btn.pressed.connect(func():
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		get_tree().quit()
	)
	title_hbox.add_child(exit_btn)
	
	# Unified Panels StyleBox (Dark charcoal with copper border)
	var panel_style = _create_style_flat(Color("#1e1e1e"), Color("#8c6a3c"), 2, 6)
	
	# --- SINGLE UNIFIED PANEL CONTAINER ---
	var unified_panel = PanelContainer.new()
	unified_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unified_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	unified_panel.add_theme_stylebox_override("panel", panel_style)
	main_vbox.add_child(unified_panel)
	
	var inner_margin = MarginContainer.new()
	inner_margin.add_theme_constant_override("margin_left", 20)
	inner_margin.add_theme_constant_override("margin_right", 20)
	inner_margin.add_theme_constant_override("margin_top", 20)
	inner_margin.add_theme_constant_override("margin_bottom", 20)
	unified_panel.add_child(inner_margin)
	
	var inner_vbox = VBoxContainer.new()
	inner_vbox.add_theme_constant_override("separation", 20)
	inner_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner_margin.add_child(inner_vbox)
	
	# --- TOP SECTION: STAGE SELECT BUTTONS ---
	var top_hbox = HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 20)
	inner_vbox.add_child(top_hbox)
	
	var max_stage = GameManager.unlocked_stage_index
	var stages = [
		{"idx": 1, "name": "Grassland"},
		{"idx": 2, "name": "Dark Forest"},
		{"idx": 3, "name": "Obsidian Dungeon"}
	]
	
	for stg in stages:
		var is_selected = selected_stage == stg["idx"]
		var is_unlocked = max_stage >= stg["idx"]
		
		var btn = Button.new()
		# Display details: number, name, and level range directly
		btn.text = "Stage %d: %s\n(Enemy Lv. %d-%d)" % [stg["idx"], stg["name"], (stg["idx"] - 1) * 5 + 1, stg["idx"] * 5]
		btn.custom_minimum_size = Vector2(260, 80)
		btn.disabled = not is_unlocked
		
		var btn_bg = Color("#252321") if is_selected else Color("#141414")
		var btn_border = Color("#a7f070") if is_selected else (Color("#8c6a3c") if is_unlocked else Color("#543d2b"))
		_style_button(btn, btn_bg, btn_border, 18)
		if btn.disabled:
			btn.add_theme_color_override("font_color", Color("#887060"))
		elif is_selected:
			btn.add_theme_color_override("font_color", Color("#a7f070"))
			
		btn.pressed.connect(func(): select_stage(stg["idx"]))
		top_hbox.add_child(btn)
		
	# Difficulty Toggle
	var diff_btn = Button.new()
	diff_btn.text = "Difficulty:\n" + GameManager.current_difficulty
	diff_btn.custom_minimum_size = Vector2(180, 80)
	var diff_border = Color("#a7f070") if GameManager.current_difficulty == "Hard" else Color("#edd1a1")
	_style_button(diff_btn, Color("#141414"), diff_border, 18)
	diff_btn.add_theme_color_override("font_color", diff_border)
	diff_btn.pressed.connect(_on_diff_toggle)
	top_hbox.add_child(diff_btn)
	
	# --- MIDDLE SECTION: SEPARATOR ---
	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 3)
	sep.color = Color("#8c6a3c")
	inner_vbox.add_child(sep)
	
	# --- BOTTOM SECTION: DETAILS & REWARDS (HBox) ---
	var bottom_hbox = HBoxContainer.new()
	bottom_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_theme_constant_override("separation", 40)
	inner_vbox.add_child(bottom_hbox)
	
	# 1. Details VBox (Left Side, 1.2 ratio)
	var details_vbox = VBoxContainer.new()
	details_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_vbox.size_flags_stretch_ratio = 1.2
	details_vbox.add_theme_constant_override("separation", 15)
	details_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(details_vbox)
	
	var stage_title_text = ""
	var stage_theme_text = ""
	match selected_stage:
		1:
			stage_title_text = "STAGE 1: GRASSLAND"
			stage_theme_text = "Theme: High Green Plains | Expected Enemy Level: 1-5"
		2:
			stage_title_text = "STAGE 2: DARK FOREST"
			stage_theme_text = "Theme: Dark Forest | Expected Enemy Level: 6-10"
		3:
			stage_title_text = "STAGE 3: OBSIDIAN DUNGEON"
			stage_theme_text = "Theme: Obsidian Dungeon | Expected Enemy Level: 11-15"
			
	var stg_name_lbl = Label.new()
	stg_name_lbl.text = stage_title_text
	stg_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(stg_name_lbl, 26, Color("#a7f070"))
	details_vbox.add_child(stg_name_lbl)
	
	var stg_theme_lbl = Label.new()
	stg_theme_lbl.text = stage_theme_text
	stg_theme_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(stg_theme_lbl, 18, Color("#887060"))
	details_vbox.add_child(stg_theme_lbl)
	
	var threats_title = Label.new()
	threats_title.text = "Detected Threats (Scaled Sprites):"
	threats_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(threats_title, 20, Color("#edd1a1"))
	details_vbox.add_child(threats_title)
	
	var center_container = CenterContainer.new()
	center_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details_vbox.add_child(center_container)
	
	var threat_hbox = HBoxContainer.new()
	threat_hbox.add_theme_constant_override("separation", 30)
	center_container.add_child(threat_hbox)
	
	match selected_stage:
		1:
			create_scaled_miniature(threat_hbox, "res://assets/sprites/slime.png", 0, 7, 13)
			create_scaled_miniature(threat_hbox, "res://assets/sprites/player.png", 0, 14, 6, Color(0.8, 0.3, 0.2))
		2:
			create_scaled_miniature(threat_hbox, "res://assets/sprites/player.png", 0, 14, 6, Color(0.3, 0.7, 0.3))
			create_scaled_miniature(threat_hbox, "res://assets/sprites/skeleton.png", 0, 6, 13, Color(0.4, 0.3, 0.2))
		3:
			create_scaled_miniature(threat_hbox, "res://assets/sprites/skeleton.png", 0, 6, 13)
			create_scaled_miniature(threat_hbox, "res://assets/sprites/skeleton.png", 0, 6, 13, Color(0.9, 0.1, 0.1))

	# 2. Rewards VBox (Right Side, 1.0 ratio)
	var rewards_vbox = VBoxContainer.new()
	rewards_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rewards_vbox.size_flags_stretch_ratio = 1.0
	rewards_vbox.add_theme_constant_override("separation", 15)
	rewards_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_hbox.add_child(rewards_vbox)
	
	var rewards_title = Label.new()
	rewards_title.text = "Completion Rewards:"
	_style_control(rewards_title, 22, Color("#edd1a1"))
	rewards_vbox.add_child(rewards_title)
	
	var reward_gold = 0
	var reward_mat = ""
	var reward_mat_icon = ""
	match selected_stage:
		1:
			reward_gold = 500
			reward_mat = "5 Rusty Iron Ingot"
			reward_mat_icon = "atk"
		2:
			reward_gold = 1500
			reward_mat = "8 Elven Wood"
			reward_mat_icon = "spd"
		3:
			reward_gold = 5000
			reward_mat = "1 Mithril Ore"
			reward_mat_icon = "def"
			
	# Gold Reward Row
	var gold_hbox = HBoxContainer.new()
	gold_hbox.add_theme_constant_override("separation", 10)
	rewards_vbox.add_child(gold_hbox)
	
	var gold_icon = TextureRect.new()
	gold_icon.custom_minimum_size = Vector2(24, 24)
	gold_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gold_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gold_icon.texture = load("res://assets/icons/icon_gold.png")
	gold_hbox.add_child(gold_icon)
	
	var gold_val = Label.new()
	gold_val.text = "%d G" % reward_gold
	_style_control(gold_val, 20, Color("#F0E68C"))
	gold_hbox.add_child(gold_val)
	
	# Material Reward Row
	var mat_hbox = HBoxContainer.new()
	mat_hbox.add_theme_constant_override("separation", 10)
	rewards_vbox.add_child(mat_hbox)
	
	var mat_icon = TextureRect.new()
	mat_icon.custom_minimum_size = Vector2(24, 24)
	mat_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mat_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mat_icon.texture = load("res://assets/icons/icon_%s.png" % reward_mat_icon)
	mat_hbox.add_child(mat_icon)
	
	var mat_val = Label.new()
	mat_val.text = reward_mat
	_style_control(mat_val, 20, Color("#edd1a1"))
	mat_hbox.add_child(mat_val)
	
	# Spacer to push Enter button to bottom
	var r_spacer = Control.new()
	r_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rewards_vbox.add_child(r_spacer)
	
	# Large Enter Expedition Button
	var enter_btn = Button.new()
	enter_btn.text = "ENTER EXPEDITION"
	enter_btn.custom_minimum_size = Vector2(0, 64)
	_style_button(enter_btn, Color("#d4a359"), Color("#edd1a1"), 22)
	enter_btn.add_theme_color_override("font_color", Color("#141414"))
	enter_btn.pressed.connect(_on_enter_stage_pressed)
	rewards_vbox.add_child(enter_btn)

# ----------------- HERO SELECT TAB -----------------
func _on_hero_selected(index: int):
	# Kept for compatibility with original signals if any
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	selected_hero = hero_list.get_item_text(index)
	update_heroes_tab()

func _on_hero_selected_custom(name: String):
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	selected_hero = name
	update_heroes_tab()

func update_heroes_tab():
	# Hide legacy static UI layouts
	var static_hbox = $TabContainer/Heroes/HBox
	if static_hbox:
		static_hbox.hide()
		
	# Clean up dynamically created nodes immediately
	var custom_ui = $TabContainer/Heroes.get_node_or_null("CustomHeroesUI")
	if custom_ui:
		$TabContainer/Heroes.remove_child(custom_ui)
		custom_ui.queue_free()
		
	var old_bg = $TabContainer/Heroes.get_node_or_null("HeroesBG")
	if old_bg:
		$TabContainer/Heroes.remove_child(old_bg)
		old_bg.queue_free()
		
	# Base background: solid charcoal #141414
	var bg_rect = ColorRect.new()
	bg_rect.name = "HeroesBG"
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$TabContainer/Heroes.add_child(bg_rect)
	
	# Main Custom Container (HBox Splitter - shrunk margin offsets)
	custom_ui = HBoxContainer.new()
	custom_ui.name = "CustomHeroesUI"
	custom_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	custom_ui.offset_left = 10
	custom_ui.offset_right = -10
	custom_ui.offset_top = 8
	custom_ui.offset_bottom = -8
	custom_ui.add_theme_constant_override("separation", 12)
	$TabContainer/Heroes.add_child(custom_ui)
	
	var panel_style = _create_style_flat(Color("#1e1e1e"), Color("#8c6a3c"), 2, 6)
	
	# --- COLUMN 1: LEFT SIDE (Stats & Upgrades Grid, 60% width) ---
	var left_vbox = VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.size_flags_stretch_ratio = 1.7
	left_vbox.add_theme_constant_override("separation", 10)
	custom_ui.add_child(left_vbox)
	
	# 1. Stats Panel
	var stats = CharacterProgression.get_stats(selected_hero)
	if stats.is_empty(): return
	
	var stats_panel = PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", panel_style)
	left_vbox.add_child(stats_panel)
	
	var stats_margin = MarginContainer.new()
	stats_margin.add_theme_constant_override("margin_left", 10)
	stats_margin.add_theme_constant_override("margin_right", 10)
	stats_margin.add_theme_constant_override("margin_top", 6)
	stats_margin.add_theme_constant_override("margin_bottom", 6)
	stats_panel.add_child(stats_margin)
	
	var stats_vbox = VBoxContainer.new()
	stats_vbox.add_theme_constant_override("separation", 8)
	stats_margin.add_child(stats_vbox)
	
	var name_lbl = Label.new()
	name_lbl.text = "%s THE %s (Lv %d)" % [selected_hero.to_upper(), stats["role"].to_upper(), CharacterProgression.level]
	_style_control(name_lbl, 22, Color("#a7f070"))
	stats_vbox.add_child(name_lbl)
	
	var stats_grid = GridContainer.new()
	stats_grid.columns = 3
	stats_grid.add_theme_constant_override("h_separation", 25)
	stats_grid.add_theme_constant_override("v_separation", 6)
	stats_vbox.add_child(stats_grid)
	
	var stats_data = [
		{"icon": "hp", "val": "HP: %d" % stats["hp_max"]},
		{"icon": "atk", "val": "ATK: %d" % stats["attack"]},
		{"icon": "def", "val": "DEF: %d" % stats["defense"]},
		{"icon": "spd", "val": "Speed: %d px/s" % int(stats["speed"])},
		{"icon": "atk", "val": "Crit: %d%%" % int(stats["crit_rate"] * 100)},
		{"icon": "spd", "val": "CDR: %d%%" % int(stats["cd_reduction"] * 100)}
	]
	
	for sd in stats_data:
		var stat_hbox = HBoxContainer.new()
		stat_hbox.add_theme_constant_override("separation", 6)
		stats_grid.add_child(stat_hbox)
		
		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(16, 16)
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var icon_path = "res://assets/icons/icon_%s.png" % sd["icon"]
		if ResourceLoader.exists(icon_path):
			icon_rect.texture = load(icon_path)
		stat_hbox.add_child(icon_rect)
		
		var val_lbl = Label.new()
		val_lbl.text = sd["val"]
		_style_control(val_lbl, 16, Color("#edd1a1"))
		stat_hbox.add_child(val_lbl)
		
	# 2. Upgrades Grid Panel
	var upgrade_panel = PanelContainer.new()
	upgrade_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	upgrade_panel.add_theme_stylebox_override("panel", panel_style)
	left_vbox.add_child(upgrade_panel)
	
	var upgrade_margin = MarginContainer.new()
	upgrade_margin.add_theme_constant_override("margin_left", 10)
	upgrade_margin.add_theme_constant_override("margin_right", 10)
	upgrade_margin.add_theme_constant_override("margin_top", 8)
	upgrade_margin.add_theme_constant_override("margin_bottom", 8)
	upgrade_panel.add_child(upgrade_margin)
	
	var upgrade_vbox = VBoxContainer.new()
	upgrade_vbox.add_theme_constant_override("separation", 10)
	upgrade_margin.add_child(upgrade_vbox)
	
	var upgrade_title_hbox = HBoxContainer.new()
	upgrade_vbox.add_child(upgrade_title_hbox)
	
	var upgrade_title = Label.new()
	upgrade_title.text = "STAT UPGRADE BOARD"
	_style_control(upgrade_title, 20, Color("#edd1a1"))
	upgrade_title_hbox.add_child(upgrade_title)
	
	var upgrade_spacer = Control.new()
	upgrade_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upgrade_title_hbox.add_child(upgrade_spacer)
	
	var exp_pts = Label.new()
	exp_pts.text = "Available EXP: %d EXP" % int(CharacterProgression.exp)
	_style_control(exp_pts, 18, Color("#a7f070"))
	upgrade_title_hbox.add_child(exp_pts)
	
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	upgrade_vbox.add_child(scroll)
	
	var grid = GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(grid)
	
	var upgrades_data = [
		{"key": "hp", "name": "Health Point", "desc": "Increases Eldrin's base Max HP. Useful for surviving hits from high level enemies.", "bonus_desc": "+15 HP per level", "icon": "hp"},
		{"key": "attack", "name": "Attack Power", "desc": "Increases Eldrin's base Attack. Highly recommended for defeating enemies faster.", "bonus_desc": "+1.5 ATK per level", "icon": "atk"},
		{"key": "defense", "name": "Defense Guard", "desc": "Increases Eldrin's base Defense. Crucial for reducing incoming damage.", "bonus_desc": "+1.0 DEF per level", "icon": "def"},
		{"key": "crit_rate", "name": "Critical Rate", "desc": "Increases Eldrin's Critical Strike Chance. Boosts critical damage consistency.", "bonus_desc": "+1% Crit per level", "icon": "buff"},
		{"key": "speed", "name": "Agility Speed", "desc": "Increases Eldrin's movement speed, which allows taking turns quicker.", "bonus_desc": "+2.0 Speed per level", "icon": "spd"},
		{"key": "mana", "name": "Mana Pool", "desc": "Increases Eldrin's base Max Mana. Allows using skills more frequently.", "bonus_desc": "+5.0 Mana per level", "icon": "shout"}
	]
	
	# Verify that selected_skill_key is valid
	var found = false
	for u in upgrades_data:
		if u["key"] == selected_skill_key:
			found = true
			break
	if not found:
		selected_skill_key = "attack"
		
	# Populate Upgrades Grid
	for u in upgrades_data:
		var lvl = CharacterProgression.stat_upgrades.get(u["key"], 0)
		var cost = CharacterProgression.get_stat_upgrade_cost(u["key"])
		var is_selected = selected_skill_key == u["key"]
		
		# Stat Upgrade Button Card
		var btn = Button.new()
		btn.name = u["key"]
		btn.custom_minimum_size = Vector2(260, 160)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.text = "%s\n(Lvl %d)\nCost: %d EXP" % [u["name"], lvl, cost]
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.expand_icon = true
		
		var icon_name = "icon_" + u["icon"] if ResourceLoader.exists("res://assets/icons/icon_" + u["icon"] + ".png") else "skill_" + u["icon"]
		var stat_icon_path = "res://assets/icons/%s.png" % icon_name
		if ResourceLoader.exists(stat_icon_path):
			btn.icon = load(stat_icon_path)
			
		var btn_bg = Color("#252321") if is_selected else Color("#141414")
		var btn_border = Color("#a7f070") if is_selected else Color("#2a2825")
		_style_button(btn, btn_bg, btn_border, 14)
		if is_selected:
			btn.add_theme_color_override("font_color", Color("#a7f070"))
		else:
			btn.add_theme_color_override("font_color", Color("#edd1a1"))
			
		btn.pressed.connect(func():
			AudioManager.play_sfx("Sfx_UI_Click.wav")
			selected_skill_key = u["key"]
			update_heroes_tab()
		)
		grid.add_child(btn)
		
	# --- COLUMN 2: RIGHT SIDE (Detail Panel, 40% width) ---
	var right_panel = PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 1.0
	right_panel.add_theme_stylebox_override("panel", panel_style)
	right_panel.custom_minimum_size = Vector2(280, 0)
	custom_ui.add_child(right_panel)
	
	var detail_margin = MarginContainer.new()
	detail_margin.add_theme_constant_override("margin_left", 20)
	detail_margin.add_theme_constant_override("margin_right", 20)
	detail_margin.add_theme_constant_override("margin_top", 20)
	detail_margin.add_theme_constant_override("margin_bottom", 20)
	right_panel.add_child(detail_margin)
	
	var detail_vbox = VBoxContainer.new()
	detail_vbox.add_theme_constant_override("separation", 20)
	detail_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_margin.add_child(detail_vbox)
	
	# Get selected stat data
	var active_up = {}
	for u in upgrades_data:
		if u["key"] == selected_skill_key:
			active_up = u
			break
			
	var act_lvl = CharacterProgression.stat_upgrades.get(active_up["key"], 0)
	var cost = CharacterProgression.get_stat_upgrade_cost(active_up["key"])
	
	# Detail Title
	var detail_title = Label.new()
	detail_title.text = "UPGRADE DETAIL"
	detail_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(detail_title, 18, Color("#8c6a3c"))
	detail_vbox.add_child(detail_title)
	
	# Large Icon
	var icon_center = CenterContainer.new()
	detail_vbox.add_child(icon_center)
	
	var large_icon = TextureRect.new()
	large_icon.custom_minimum_size = Vector2(160, 160)
	large_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	large_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var icon_name = "icon_" + active_up["icon"] if ResourceLoader.exists("res://assets/icons/icon_" + active_up["icon"] + ".png") else "skill_" + active_up["icon"]
	var stat_icon_path = "res://assets/icons/%s.png" % icon_name
	if ResourceLoader.exists(stat_icon_path):
		large_icon.texture = load(stat_icon_path)
	icon_center.add_child(large_icon)
	
	# Name & Level
	var detail_name = Label.new()
	detail_name.text = active_up["name"].to_upper()
	detail_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(detail_name, 22, Color("#a7f070"))
	detail_vbox.add_child(detail_name)
	
	var detail_level = Label.new()
	detail_level.text = "Current Level: %d" % act_lvl
	detail_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(detail_level, 16, Color("#ffffff"))
	detail_vbox.add_child(detail_level)
	
	# Separator line
	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color("#2a2825")
	detail_vbox.add_child(sep)
	
	# Description
	var detail_desc = Label.new()
	detail_desc.text = active_up["desc"] + "\n\nEffect: " + active_up["bonus_desc"]
	detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_control(detail_desc, 16, Color("#edd1a1"))
	detail_vbox.add_child(detail_desc)
	
	# Spacer to push button to the bottom
	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_vbox.add_child(spacer)
	
	# Upgrade Button
	var upgrade_btn = Button.new()
	upgrade_btn.custom_minimum_size = Vector2(0, 44)
	
	# Check upgrade conditions
	var can_upgrade = CharacterProgression.exp >= cost
	upgrade_btn.text = "UPGRADE (%d EXP)" % cost
		
	_style_button(upgrade_btn, Color("#a7f070") if can_upgrade else Color("#141414"), Color("#edd1a1") if can_upgrade else Color("#2a2825"), 18)
	if can_upgrade:
		upgrade_btn.add_theme_color_override("font_color", Color("#141414"))
		upgrade_btn.add_theme_color_override("font_hover_color", Color("#000000"))
	else:
		upgrade_btn.add_theme_color_override("font_color", Color("#887060"))
		upgrade_btn.disabled = true
		upgrade_btn.modulate = Color(0.5, 0.5, 0.5)
		
	upgrade_btn.pressed.connect(func():
		AudioManager.play_sfx("Sfx_Magic_Chime.wav")
		if CharacterProgression.upgrade_stat(active_up["key"]):
			update_heroes_tab()
	)
	detail_vbox.add_child(upgrade_btn)

func update_skill_tree_ui():
	pass

# ----------------- INVENTORY TAB -----------------
func select_item(idx: int):
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	selected_item_idx = idx
	update_inventory_tab()

func _on_equip_pressed():
	if selected_item_idx == -1: return
	var item = InventoryManager.get_item_at(selected_item_idx)
	if item.is_empty(): return
	
	AudioManager.play_sfx("Sfx_Chest_Open.wav")
	var sell_value = 100
	match item["rarity"]:
		"rare": sell_value = 250
		"epic": sell_value = 600
		"legendary": sell_value = 2000
		
	InventoryManager.gold += sell_value
	var _removed = InventoryManager.remove_item_at(selected_item_idx)
	selected_item_idx = -1
	update_inventory_tab()

func update_item_info():
	# Legacy hook compatibility
	pass

func update_inventory_tab():
	# Hide legacy static UI
	var static_top = $TabContainer/Inventory/TopPanel
	if static_top: static_top.hide()
	var static_grid = $TabContainer/Inventory/GridContainer
	if static_grid: static_grid.hide()
	var static_info = $TabContainer/Inventory/InfoPanel
	if static_info: static_info.hide()
	
	# Clean up dynamically created nodes immediately
	var custom_ui = $TabContainer/Inventory.get_node_or_null("CustomInventoryUI")
	if custom_ui:
		$TabContainer/Inventory.remove_child(custom_ui)
		custom_ui.queue_free()
		
	var old_bg = $TabContainer/Inventory.get_node_or_null("InventoryBG")
	if old_bg:
		$TabContainer/Inventory.remove_child(old_bg)
		old_bg.queue_free()
		
	# Base background: solid charcoal #141414
	var bg_rect = ColorRect.new()
	bg_rect.name = "InventoryBG"
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$TabContainer/Inventory.add_child(bg_rect)
	
	# Main Custom Container (shrunk margin offsets)
	custom_ui = VBoxContainer.new()
	custom_ui.name = "CustomInventoryUI"
	custom_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	custom_ui.offset_left = 10
	custom_ui.offset_right = -10
	custom_ui.offset_top = 8
	custom_ui.offset_bottom = -8
	custom_ui.add_theme_constant_override("separation", 10)
	$TabContainer/Inventory.add_child(custom_ui)
	
	var panel_style = _create_style_flat(Color("#1e1e1e"), Color("#8c6a3c"), 2, 6)
	var slot_empty_style = _create_style_flat(Color("#141414"), Color("#2a2825"), 1, 4)
	
	# 1. Top Panel: Resources Bar
	var top_hbox = HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 40)
	custom_ui.add_child(top_hbox)
	
	# Gold display
	var gold_hbox = HBoxContainer.new()
	gold_hbox.add_theme_constant_override("separation", 6)
	top_hbox.add_child(gold_hbox)
	
	var gold_icon = TextureRect.new()
	gold_icon.custom_minimum_size = Vector2(20, 20)
	gold_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gold_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	gold_icon.texture = load("res://assets/icons/icon_gold.png")
	gold_hbox.add_child(gold_icon)
	
	var gold_val = Label.new()
	gold_val.text = "%d G" % InventoryManager.gold
	_style_control(gold_val, 20, Color("#F0E68C"))
	gold_hbox.add_child(gold_val)
	
	# Materials display
	var mats = [
		{"icon": "atk", "val": "Iron: %d" % InventoryManager.materials["rusty_iron"]},
		{"icon": "spd", "val": "Wood: %d" % InventoryManager.materials["elven_wood"]},
		{"icon": "def", "val": "Mithril: %d" % InventoryManager.materials["mithril"]}
	]
	
	for m in mats:
		var mat_hbox = HBoxContainer.new()
		mat_hbox.add_theme_constant_override("separation", 6)
		top_hbox.add_child(mat_hbox)
		
		var mat_icon = TextureRect.new()
		mat_icon.custom_minimum_size = Vector2(20, 20)
		mat_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mat_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mat_icon.texture = load("res://assets/icons/icon_%s.png" % m["icon"])
		mat_hbox.add_child(mat_icon)
		
		var mat_lbl = Label.new()
		mat_lbl.text = m["val"]
		_style_control(mat_lbl, 18, Color("#edd1a1"))
		mat_hbox.add_child(mat_lbl)
		
	# 2. Middle: Inventory Slots Grid (Centered, 8x5 grid = 40 slots)
	var center = CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_ui.add_child(center)
	
	var grid_panel = PanelContainer.new()
	# Upgraded grid panel dimensions to fit the 160x110 size slots comfortably for 1080p
	grid_panel.custom_minimum_size = Vector2(1480, 680)
	grid_panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(grid_panel)
	
	var grid_margin = MarginContainer.new()
	grid_margin.add_theme_constant_override("margin_left", 20)
	grid_margin.add_theme_constant_override("margin_right", 20)
	grid_margin.add_theme_constant_override("margin_top", 20)
	grid_margin.add_theme_constant_override("margin_bottom", 20)
	grid_panel.add_child(grid_margin)
	
	var slots_grid = GridContainer.new()
	slots_grid.columns = 8
	# Generous and neat spacing between grid slots
	slots_grid.add_theme_constant_override("h_separation", 20)
	slots_grid.add_theme_constant_override("v_separation", 20)
	grid_margin.add_child(slots_grid)
	
	for i in range(40):
		# Enlarged slot min size to 160x110 for maximum box grid occupancy in 1080p
		var slot = PanelContainer.new()
		slot.custom_minimum_size = Vector2(160, 110)
		
		var item = InventoryManager.get_item_at(i)
		
		if not item.is_empty():
			# Determine border color based on rarity
			var border_color = Color("#8c6a3c") # Default copper/bronze
			match item["rarity"]:
				"rare": border_color = Color("#98FB98") # Green
				"epic": border_color = Color("#389cf2") # Blue
				"legendary": border_color = Color("#F0E68C") # Gold
				
			var slot_filled_style = _create_style_flat(
				Color("#252321") if selected_item_idx == i else Color("#1e1e1e"),
				border_color,
				2 if selected_item_idx == i else 1,
				4
			)
			slot.add_theme_stylebox_override("panel", slot_filled_style)
			
			var btn = Button.new()
			btn.flat = true
			btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			slot.add_child(btn)
			
			# VBox Container stacks elements vertically in the enlarged slot
			var cell_vbox = VBoxContainer.new()
			cell_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
			cell_vbox.add_theme_constant_override("separation", 6)
			cell_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			btn.add_child(cell_vbox)
			
			# Scaled up item type icon
			var item_icon = TextureRect.new()
			item_icon.custom_minimum_size = Vector2(48, 48)
			item_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			item_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			
			var type_icon = "atk"
			if item["type"] == "armor": type_icon = "def"
			elif item["type"] == "accessory": type_icon = "hp"
			item_icon.texture = load("res://assets/icons/icon_%s.png" % type_icon)
			cell_vbox.add_child(item_icon)
			
			var name_lbl = Label.new()
			name_lbl.text = item["name"] # supports longer name in wider slot
			name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_style_control(name_lbl, 16, border_color)
			cell_vbox.add_child(name_lbl)
			
			btn.pressed.connect(func(): select_item(i))
		else:
			slot.add_theme_stylebox_override("panel", slot_empty_style)
			
		slots_grid.add_child(slot)
		
	# 3. Bottom: Permanent horizontal details panel
	var details_panel = PanelContainer.new()
	details_panel.custom_minimum_size = Vector2(0, 140)
	details_panel.add_theme_stylebox_override("panel", panel_style)
	custom_ui.add_child(details_panel)
	
	var details_margin = MarginContainer.new()
	details_margin.add_theme_constant_override("margin_left", 15)
	details_margin.add_theme_constant_override("margin_right", 15)
	details_margin.add_theme_constant_override("margin_top", 10)
	details_margin.add_theme_constant_override("margin_bottom", 10)
	details_panel.add_child(details_margin)
	
	var details_hbox = HBoxContainer.new()
	details_hbox.add_theme_constant_override("separation", 20)
	details_margin.add_child(details_hbox)
	
	var desc_lbl = Label.new()
	desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	# Load item text
	if selected_item_idx == -1:
		desc_lbl.text = "Select an item to view stats."
		_style_control(desc_lbl, 22, Color("#887060"))
	else:
		var item = InventoryManager.get_item_at(selected_item_idx)
		if item.is_empty():
			desc_lbl.text = "Select an item to view stats."
			_style_control(desc_lbl, 22, Color("#887060"))
		else:
			var rarity_color = Color("#edd1a1")
			match item["rarity"]:
				"rare": rarity_color = Color("#98FB98")
				"epic": rarity_color = Color("#389cf2")
				"legendary": rarity_color = Color("#F0E68C")
				
			var stats_text = "%s (%s)\nType: %s | " % [item["name"], item["rarity"].capitalize(), item["type"].capitalize()]
			for stat in item["stat_boost"].keys():
				stats_text += "+%s: %s | " % [stat.capitalize(), str(item["stat_boost"][stat])]
			if item.has("passive"):
				stats_text += "\nPerk: " + item["passive"]
				
			desc_lbl.text = stats_text
			_style_control(desc_lbl, 20, rarity_color)
			
	details_hbox.add_child(desc_lbl)
	
	# Sell button
	var sell_btn = Button.new()
	sell_btn.text = "SELL ITEM"
	sell_btn.custom_minimum_size = Vector2(200, 56)
	sell_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_button(sell_btn, Color("#d4a359"), Color("#edd1a1"), 18)
	sell_btn.add_theme_color_override("font_color", Color("#141414"))
	sell_btn.disabled = selected_item_idx == -1
	
	if sell_btn.disabled:
		sell_btn.modulate = Color(0.5, 0.5, 0.5)
		
	sell_btn.pressed.connect(_on_equip_pressed)
	details_hbox.add_child(sell_btn)

# ----------------- BLACKSMITH TAB -----------------
func _on_bs_hero_selected(index: int):
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	selected_bs_hero = bs_hero_list.get_item_text(index) if bs_hero_list is ItemList else GameManager.unlocked_characters[index]
	update_blacksmith_tab()

func _on_bs_type_selected(index: int):
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	if index == 0: selected_bs_type = "weapon"
	elif index == 1: selected_bs_type = "armor"
	elif index == 2: selected_bs_type = "accessory"
	update_blacksmith_tab()

func _on_bs_upgrade_pressed():
	var current_lvl = CharacterProgression.equipment_levels[selected_bs_hero][selected_bs_type]
	var gold_cost = (current_lvl + 1) * 200
	var mat_name = "rusty_iron"
	if selected_stage == 2: mat_name = "elven_wood"
	elif selected_stage == 3: mat_name = "mithril"
	var mat_cost = current_lvl + 2
	
	# Deduct
	InventoryManager.gold -= gold_cost
	InventoryManager.materials[mat_name] -= mat_cost
	
	# Apply
	CharacterProgression.equipment_levels[selected_bs_hero][selected_bs_type] += 1
	AudioManager.play_sfx("Sfx_Chest_Open.wav") # Hammer sound
	
	update_blacksmith_tab()
	GameManager.save_game_data()

func update_blacksmith_tab():
	# Hide legacy static UI layouts
	var static_vbox = $TabContainer/Blacksmith/VBox
	if static_vbox:
		static_vbox.hide()
		
	# Clean up dynamically created nodes immediately
	var custom_ui = $TabContainer/Blacksmith.get_node_or_null("CustomBlacksmithUI")
	if custom_ui:
		$TabContainer/Blacksmith.remove_child(custom_ui)
		custom_ui.queue_free()
		
	var old_bg = $TabContainer/Blacksmith.get_node_or_null("BlacksmithBG")
	if old_bg:
		$TabContainer/Blacksmith.remove_child(old_bg)
		old_bg.queue_free()
		
	# Base background: solid charcoal #141414
	var bg_rect = ColorRect.new()
	bg_rect.name = "BlacksmithBG"
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$TabContainer/Blacksmith.add_child(bg_rect)
	
	# Main Custom Container
	custom_ui = VBoxContainer.new()
	custom_ui.name = "CustomBlacksmithUI"
	custom_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	custom_ui.offset_left = 20
	custom_ui.offset_right = -20
	custom_ui.offset_top = 15
	custom_ui.offset_bottom = -15
	custom_ui.add_theme_constant_override("separation", 15)
	$TabContainer/Blacksmith.add_child(custom_ui)
	
	var panel_style = _create_style_flat(Color("#1e1e1e"), Color("#8c6a3c"), 2, 6)
	
	# 1. Top Panel: Selectors
	var top_panel = PanelContainer.new()
	top_panel.add_theme_stylebox_override("panel", panel_style)
	custom_ui.add_child(top_panel)
	
	var top_margin = MarginContainer.new()
	top_margin.add_theme_constant_override("margin_left", 15)
	top_margin.add_theme_constant_override("margin_right", 15)
	top_margin.add_theme_constant_override("margin_top", 10)
	top_margin.add_theme_constant_override("margin_bottom", 10)
	top_panel.add_child(top_margin)
	
	var top_hbox = HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_theme_constant_override("separation", 30)
	top_margin.add_child(top_hbox)
	
	# Select Hero Dropdown
	var hero_hbox = HBoxContainer.new()
	hero_hbox.add_theme_constant_override("separation", 8)
	top_hbox.add_child(hero_hbox)
	
	var hero_lbl = Label.new()
	hero_lbl.text = "Hero:"
	_style_control(hero_lbl, 18, Color("#edd1a1"))
	hero_hbox.add_child(hero_lbl)
	
	var hero_opt = OptionButton.new()
	hero_opt.custom_minimum_size = Vector2(160, 32)
	_style_option_button(hero_opt, 16)
	for member in GameManager.unlocked_characters:
		hero_opt.add_item(member)
	var hero_idx = GameManager.unlocked_characters.find(selected_bs_hero)
	if hero_idx != -1: hero_opt.select(hero_idx)
	hero_opt.item_selected.connect(_on_bs_hero_selected)
	hero_hbox.add_child(hero_opt)
	
	# Select Equip Type Dropdown
	var type_hbox = HBoxContainer.new()
	type_hbox.add_theme_constant_override("separation", 8)
	top_hbox.add_child(type_hbox)
	
	var type_lbl = Label.new()
	type_lbl.text = "Equipment:"
	_style_control(type_lbl, 18, Color("#edd1a1"))
	type_hbox.add_child(type_lbl)
	
	var type_opt = OptionButton.new()
	type_opt.custom_minimum_size = Vector2(160, 32)
	_style_option_button(type_opt, 16)
	type_opt.add_item("Weapon")
	type_opt.add_item("Armor")
	type_opt.add_item("Accessory")
	var t_idx = 0
	if selected_bs_type == "armor": t_idx = 1
	elif selected_bs_type == "accessory": t_idx = 2
	type_opt.select(t_idx)
	type_opt.item_selected.connect(_on_bs_type_selected)
	type_hbox.add_child(type_opt)
	
	# 2. Middle: HBox with Workflow
	var work_hbox = HBoxContainer.new()
	work_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	work_hbox.add_theme_constant_override("separation", 20)
	custom_ui.add_child(work_hbox)
	
	var current_lvl = CharacterProgression.equipment_levels[selected_bs_hero][selected_bs_type]
	
	# --- LEFT: SLOT EQUIPMENT (Guide slot) ---
	var left_box = PanelContainer.new()
	left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_box.size_flags_stretch_ratio = 1.0
	left_box.add_theme_stylebox_override("panel", panel_style)
	work_hbox.add_child(left_box)
	
	var left_center = CenterContainer.new()
	left_box.add_child(left_center)
	
	var equip_icon = TextureRect.new()
	equip_icon.custom_minimum_size = Vector2(192, 192)
	equip_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	equip_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var equip_type_icon = "atk"
	if selected_bs_type == "armor": equip_type_icon = "def"
	elif selected_bs_type == "accessory": equip_type_icon = "hp"
	equip_icon.texture = load("res://assets/icons/icon_%s.png" % equip_type_icon)
	left_center.add_child(equip_icon)
	
	# --- MIDDLE: STAT CHANGES ---
	var mid_box = PanelContainer.new()
	mid_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_box.size_flags_stretch_ratio = 1.2
	mid_box.add_theme_stylebox_override("panel", panel_style)
	work_hbox.add_child(mid_box)
	
	var mid_margin = MarginContainer.new()
	mid_margin.add_theme_constant_override("margin_left", 15)
	mid_margin.add_theme_constant_override("margin_right", 15)
	mid_margin.add_theme_constant_override("margin_top", 15)
	mid_margin.add_theme_constant_override("margin_bottom", 15)
	mid_box.add_child(mid_margin)
	
	var mid_vbox = VBoxContainer.new()
	mid_vbox.add_theme_constant_override("separation", 20)
	mid_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_margin.add_child(mid_vbox)
	
	var stat_title = Label.new()
	stat_title.text = "STAT PREVIEW"
	_style_control(stat_title, 24, Color("#edd1a1"))
	mid_vbox.add_child(stat_title)
	
	var level_lbl = Label.new()
	level_lbl.text = "Level: +%d ➔ +%d" % [current_lvl, current_lvl + 1]
	_style_control(level_lbl, 26, Color("#a7f070"))
	mid_vbox.add_child(level_lbl)
	
	# Show changes description
	var stat_name = "Attack"
	var base_val = 0
	if selected_bs_type == "armor":
		stat_name = "Defense"
		base_val = current_lvl * 3
	elif selected_bs_type == "accessory":
		stat_name = "Max HP"
		base_val = current_lvl * 15
	else:
		base_val = current_lvl * 5
		
	var boost_lbl = Label.new()
	if current_lvl >= 10:
		level_lbl.text = "Level: +10 (MAX)"
		boost_lbl.text = "Equipment Maxed out!"
		_style_control(boost_lbl, 22, Color("#887060"))
	else:
		var next_val = base_val + (3 if selected_bs_type == "armor" else (15 if selected_bs_type == "accessory" else 5))
		boost_lbl.text = "%s: %d ➔ %d" % [stat_name, base_val, next_val]
		_style_control(boost_lbl, 22, Color("#a7f070"))
	mid_vbox.add_child(boost_lbl)
	
	# --- RIGHT: UPGRADE COST ---
	var right_box = PanelContainer.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_box.size_flags_stretch_ratio = 1.3
	right_box.add_theme_stylebox_override("panel", panel_style)
	work_hbox.add_child(right_box)
	
	var right_margin = MarginContainer.new()
	right_margin.add_theme_constant_override("margin_left", 15)
	right_margin.add_theme_constant_override("margin_right", 15)
	right_margin.add_theme_constant_override("margin_top", 15)
	right_margin.add_theme_constant_override("margin_bottom", 15)
	right_box.add_child(right_margin)
	
	var right_vbox = VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 20)
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	right_margin.add_child(right_vbox)
	
	var cost_title = Label.new()
	cost_title.text = "UPGRADE COST"
	_style_control(cost_title, 24, Color("#edd1a1"))
	right_vbox.add_child(cost_title)
	
	var upgrade_btn = Button.new()
	upgrade_btn.text = "UPGRADE EQUIPMENT"
	upgrade_btn.custom_minimum_size = Vector2(280, 56)
	_style_button(upgrade_btn, Color("#d4a359"), Color("#edd1a1"), 20)
	upgrade_btn.add_theme_color_override("font_color", Color("#141414"))
	
	if current_lvl >= 10:
		var max_lbl = Label.new()
		max_lbl.text = "MAX LEVEL REACHED"
		_style_control(max_lbl, 18, Color("#887060"))
		right_vbox.add_child(max_lbl)
		upgrade_btn.disabled = true
	else:
		var gold_cost = (current_lvl + 1) * 200
		var mat_name = "rusty_iron"
		var mat_label = "Iron"
		var mat_icon_name = "atk"
		if selected_stage == 2:
			mat_name = "elven_wood"
			mat_label = "Wood"
			mat_icon_name = "spd"
		elif selected_stage == 3:
			mat_name = "mithril"
			mat_label = "Mithril"
			mat_icon_name = "def"
			
		var mat_cost = current_lvl + 2
		var has_gold = InventoryManager.gold >= gold_cost
		var has_mat = InventoryManager.materials[mat_name] >= mat_cost
		
		# Gold Cost Row
		var gold_hbox = HBoxContainer.new()
		gold_hbox.add_theme_constant_override("separation", 8)
		right_vbox.add_child(gold_hbox)
		
		var cost_gold_icon = TextureRect.new()
		cost_gold_icon.custom_minimum_size = Vector2(24, 24)
		cost_gold_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cost_gold_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cost_gold_icon.texture = load("res://assets/icons/icon_gold.png")
		gold_hbox.add_child(cost_gold_icon)
		
		var gold_lbl = Label.new()
		gold_lbl.text = "Gold: %d / %d" % [InventoryManager.gold, gold_cost]
		_style_control(gold_lbl, 20, Color("#a7f070") if has_gold else Color("#ff5555"))
		gold_hbox.add_child(gold_lbl)
		
		# Material Cost Row
		var mat_hbox = HBoxContainer.new()
		mat_hbox.add_theme_constant_override("separation", 8)
		right_vbox.add_child(mat_hbox)
		
		var cost_mat_icon = TextureRect.new()
		cost_mat_icon.custom_minimum_size = Vector2(24, 24)
		cost_mat_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cost_mat_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		cost_mat_icon.texture = load("res://assets/icons/icon_%s.png" % mat_icon_name)
		mat_hbox.add_child(cost_mat_icon)
		
		var mat_lbl = Label.new()
		mat_lbl.text = "%s: %d / %d" % [mat_label, InventoryManager.materials[mat_name], mat_cost]
		_style_control(mat_lbl, 20, Color("#a7f070") if has_mat else Color("#ff5555"))
		mat_hbox.add_child(mat_lbl)
		
		upgrade_btn.disabled = not (has_gold and has_mat)
		
	if upgrade_btn.disabled:
		upgrade_btn.modulate = Color(0.5, 0.5, 0.5)
		
	upgrade_btn.pressed.connect(_on_bs_upgrade_pressed)
	
	# Add spacing and place the big tebal button at the bottom of custom_ui
	var b_spacer = Control.new()
	b_spacer.custom_minimum_size = Vector2(0, 5)
	custom_ui.add_child(b_spacer)
	
	var btn_center = CenterContainer.new()
	custom_ui.add_child(btn_center)
	btn_center.add_child(upgrade_btn)

# ----------------- TAVERN RECRUITMENT TAB -----------------
func _on_recruit_valerie_pressed():
	if GameManager.recruit_valerie_gold():
		AudioManager.play_sfx("Sfx_Cheer_Tavern.wav")
		update_tavern_tab()

func set_option_priority(opt: OptionButton, name: String):
	opt.clear()
	opt.add_item("Aggressive")
	opt.add_item("Defensive")
	opt.add_item("Support-Only")
	
	var priority = "Aggressive"
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.character_name == name:
			priority = member.behavior_priority
			break
			
	var idx = 0
	if priority == "Defensive": idx = 1
	elif priority == "Support-Only": idx = 2
	opt.select(idx)

func set_behavior(name: String, opt_id: int):
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	var priority = "Aggressive"
	if opt_id == 1: priority = "Defensive"
	elif opt_id == 2: priority = "Support-Only"
	
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.character_name == name:
			member.behavior_priority = priority
			break
	print("Set behavior priority of ", name, " to ", priority)

func update_tavern_tab():
	# Hide legacy static UI layouts
	var static_vbox = $TabContainer/Tavern/VBox
	if static_vbox:
		static_vbox.hide()
		
	# Clean up dynamically created nodes immediately
	var custom_ui = $TabContainer/Tavern.get_node_or_null("CustomTavernUI")
	if custom_ui:
		$TabContainer/Tavern.remove_child(custom_ui)
		custom_ui.queue_free()
		
	var old_bg = $TabContainer/Tavern.get_node_or_null("TavernBG")
	if old_bg:
		$TabContainer/Tavern.remove_child(old_bg)
		old_bg.queue_free()
		
	# Base background: solid charcoal #141414
	var bg_rect = ColorRect.new()
	bg_rect.name = "TavernBG"
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$TabContainer/Tavern.add_child(bg_rect)
	
	# Main Custom Container
	custom_ui = VBoxContainer.new()
	custom_ui.name = "CustomTavernUI"
	custom_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	custom_ui.offset_left = 20
	custom_ui.offset_right = -20
	custom_ui.offset_top = 15
	custom_ui.offset_bottom = -15
	custom_ui.add_theme_constant_override("separation", 15)
	$TabContainer/Tavern.add_child(custom_ui)
	
	var panel_style = _create_style_flat(Color("#1e1e1e"), Color("#8c6a3c"), 2, 6)
	
	# 1. Header Row (Reputasi Tavern & Musuh Dikalahkan)
	var header_panel = PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", panel_style)
	custom_ui.add_child(header_panel)
	
	var header_margin = MarginContainer.new()
	header_margin.add_theme_constant_override("margin_left", 15)
	header_margin.add_theme_constant_override("margin_right", 15)
	header_margin.add_theme_constant_override("margin_top", 8)
	header_margin.add_theme_constant_override("margin_bottom", 8)
	header_panel.add_child(header_margin)
	
	var header_hbox = HBoxContainer.new()
	header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hbox.add_theme_constant_override("separation", 50)
	header_margin.add_child(header_hbox)
	
	var rep = get_tavern_reputation()
	var rep_lbl = Label.new()
	rep_lbl.text = "Tavern Reputation: LV. %d" % rep["level"]
	_style_control(rep_lbl, 18, Color("#F0E68C"))
	header_hbox.add_child(rep_lbl)
	
	var kills_lbl = Label.new()
	kills_lbl.text = "Total Enemies Defeated: %d" % GameManager.total_kills
	_style_control(kills_lbl, 18, Color("#a7f070"))
	header_hbox.add_child(kills_lbl)
	
	# 2. Main Content Split Screen (Left 1/3 Portrait, Right 2/3 info panel)
	var content_hbox = HBoxContainer.new()
	content_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_hbox.add_theme_constant_override("separation", 20)
	custom_ui.add_child(content_hbox)
	
	# --- LEFT COLUMN (Portrait, 1/3) ---
	var left_box = PanelContainer.new()
	left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_box.size_flags_stretch_ratio = 1.0
	left_box.add_theme_stylebox_override("panel", panel_style)
	content_hbox.add_child(left_box)
	
	var left_vbox = VBoxContainer.new()
	left_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	left_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_theme_constant_override("separation", 10)
	left_box.add_child(left_vbox)
	
	# Portrait texture scaled up
	var portrait_center = CenterContainer.new()
	left_vbox.add_child(portrait_center)
	
	var portrait_rect = TextureRect.new()
	portrait_rect.custom_minimum_size = Vector2(256, 256)
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var tex_path = "res://assets/sprites/%s.png" % selected_tavern_hero.to_lower()
	if ResourceLoader.exists(tex_path):
		var sheet = load(tex_path)
		var atlas = AtlasTexture.new()
		atlas.atlas = sheet
		var hframes = 14
		var vframes = 6
		var w_px = sheet.get_width() / hframes
		var h_px = sheet.get_height() / vframes
		atlas.region = Rect2(0, 0, w_px, h_px)
		portrait_rect.texture = atlas
		
	portrait_center.add_child(portrait_rect)
	
	var portrait_quote = Label.new()
	portrait_quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_style_control(portrait_quote, 16, Color("#edd1a1"))
	left_vbox.add_child(portrait_quote)
	
	# --- RIGHT COLUMN (2/3) ---
	var right_box = PanelContainer.new()
	right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_box.size_flags_stretch_ratio = 2.0
	right_box.add_theme_stylebox_override("panel", panel_style)
	content_hbox.add_child(right_box)
	
	var right_margin = MarginContainer.new()
	right_margin.add_theme_constant_override("margin_left", 15)
	right_margin.add_theme_constant_override("margin_right", 15)
	right_margin.add_theme_constant_override("margin_top", 15)
	right_margin.add_theme_constant_override("margin_bottom", 15)
	right_box.add_child(right_margin)
	
	var right_vbox = VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 15)
	right_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_margin.add_child(right_vbox)
	
	# Tab buttons for Crew vs Recruits
	var tab_hbox = HBoxContainer.new()
	tab_hbox.add_theme_constant_override("separation", 15)
	right_vbox.add_child(tab_hbox)
	
	var crew_tab_btn = Button.new()
	crew_tab_btn.text = "My Crew"
	_style_button(crew_tab_btn, Color("#252321") if selected_tavern_tab == "crew" else Color("#141414"), Color("#a7f070") if selected_tavern_tab == "crew" else Color("#2a2825"), 16)
	if selected_tavern_tab == "crew": crew_tab_btn.add_theme_color_override("font_color", Color("#a7f070"))
	crew_tab_btn.pressed.connect(func(): selected_tavern_tab = "crew"; update_tavern_tab())
	tab_hbox.add_child(crew_tab_btn)
	
	var recruits_tab_btn = Button.new()
	recruits_tab_btn.text = "Available Recruits"
	_style_button(recruits_tab_btn, Color("#252321") if selected_tavern_tab == "recruits" else Color("#141414"), Color("#a7f070") if selected_tavern_tab == "recruits" else Color("#2a2825"), 16)
	if selected_tavern_tab == "recruits": recruits_tab_btn.add_theme_color_override("font_color", Color("#a7f070"))
	recruits_tab_btn.pressed.connect(func(): selected_tavern_tab = "recruits"; update_tavern_tab())
	tab_hbox.add_child(recruits_tab_btn)
	
	# Tab Content
	if selected_tavern_tab == "crew":
		var crew_hbox = HBoxContainer.new()
		crew_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		crew_hbox.add_theme_constant_override("separation", 15)
		right_vbox.add_child(crew_hbox)
		
		var list_vbox = VBoxContainer.new()
		list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list_vbox.size_flags_stretch_ratio = 1.0
		list_vbox.add_theme_constant_override("separation", 8)
		crew_hbox.add_child(list_vbox)
		
		for crew in ["Eldrin", "Lyra", "Caelen", "Valerie"]:
			if GameManager.unlocked_characters.has(crew):
				var btn = Button.new()
				btn.text = crew
				var is_hero_sel = selected_tavern_hero == crew
				_style_button(btn, Color("#252321") if is_hero_sel else Color("#141414"), Color("#a7f070") if is_hero_sel else Color("#2a2825"), 16)
				if is_hero_sel: btn.add_theme_color_override("font_color", Color("#a7f070"))
				btn.pressed.connect(func(): selected_tavern_hero = crew; update_tavern_tab())
				list_vbox.add_child(btn)
				
		var details_vbox = VBoxContainer.new()
		details_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		details_vbox.size_flags_stretch_ratio = 2.0
		details_vbox.add_theme_constant_override("separation", 12)
		crew_hbox.add_child(details_vbox)
		
		var title_lbl = Label.new()
		title_lbl.text = selected_tavern_hero.to_upper()
		_style_control(title_lbl, 28, Color("#a7f070"))
		details_vbox.add_child(title_lbl)
		
		var status_lbl = Label.new()
		status_lbl.text = "STATUS: UNLOCKED"
		_style_control(status_lbl, 20, Color("#98FB98"))
		details_vbox.add_child(status_lbl)
		
		var desc_lbl = Label.new()
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_style_control(desc_lbl, 18, Color("#edd1a1"))
		details_vbox.add_child(desc_lbl)
		
		match selected_tavern_hero:
			"Eldrin":
				portrait_quote.text = "\"My blade is ready.\""
				desc_lbl.text = "Role: Active Vanguard Warrior\nDefault guild crew leader. Eldrin commands frontline defense with a heavy steel sword and high armor."
			"Lyra":
				portrait_quote.text = "\"Aethelgard will see light again.\""
				desc_lbl.text = "Role: Dedicated Cleric / Active Healer\nFrom the sun isles, Lyra brings healing and light to the battlefield. indispensable to any serious expedition."
			"Caelen":
				portrait_quote.text = "\"Direct strike!\""
				desc_lbl.text = "Role: DPS Elven Ranger\nDefault woodland sniper. Caelen attacks from safety, dealing heavy critical damage with precision archery."
			"Valerie":
				portrait_quote.text = "\"Time is just a dimension.\""
				desc_lbl.text = "Role: Chronomancer Time Controller\nValerie manipulates speed and timelines, freezing enemies and speeding up the vanguard."
				
		var ai_hbox = HBoxContainer.new()
		ai_hbox.add_theme_constant_override("separation", 10)
		details_vbox.add_child(ai_hbox)
		
		var ai_lbl = Label.new()
		ai_lbl.text = "AI Priority:"
		_style_control(ai_lbl, 16, Color("#edd1a1"))
		ai_hbox.add_child(ai_lbl)
		
		var ai_opt = OptionButton.new()
		ai_opt.custom_minimum_size = Vector2(160, 32)
		_style_option_button(ai_opt, 16)
		ai_hbox.add_child(ai_opt)
		
		set_option_priority(ai_opt, selected_tavern_hero)
		ai_opt.item_selected.connect(func(id): set_behavior(selected_tavern_hero, id))
		
	else:
		var scroll = ScrollContainer.new()
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		right_vbox.add_child(scroll)
		
		var list_vbox = VBoxContainer.new()
		list_vbox.add_theme_constant_override("separation", 15)
		list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(list_vbox)
		
		if not GameManager.unlocked_characters.has("Caelen"):
			var card = PanelContainer.new()
			card.add_theme_stylebox_override("panel", _create_style_flat(Color("#141414"), Color("#8c6a3c"), 1, 4))
			list_vbox.add_child(card)
			
			var card_margin = MarginContainer.new()
			card_margin.add_theme_constant_override("margin_left", 12)
			card_margin.add_theme_constant_override("margin_right", 12)
			card_margin.add_theme_constant_override("margin_top", 10)
			card_margin.add_theme_constant_override("margin_bottom", 10)
			card.add_child(card_margin)
			
			var card_hbox = HBoxContainer.new()
			card_hbox.add_theme_constant_override("separation", 15)
			card_margin.add_child(card_hbox)
			
			var r_icon = TextureRect.new()
			r_icon.custom_minimum_size = Vector2(48, 48)
			r_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r_icon.texture = load("res://assets/sprites/caelen.png")
			card_hbox.add_child(r_icon)
			
			var card_vbox = VBoxContainer.new()
			card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card_hbox.add_child(card_vbox)
			
			var card_name = Label.new()
			card_name.text = "CAELEN THE RANGER"
			_style_control(card_name, 18, Color("#ff5555"))
			card_vbox.add_child(card_name)
			
			var card_req = Label.new()
			card_req.text = "Defeat 500 enemies to unlock: (%d/500)" % GameManager.total_kills
			_style_control(card_req, 14, Color("#edd1a1"))
			card_vbox.add_child(card_req)
			
		if not GameManager.unlocked_characters.has("Valerie"):
			var card = PanelContainer.new()
			card.add_theme_stylebox_override("panel", _create_style_flat(Color("#141414"), Color("#8c6a3c"), 1, 4))
			list_vbox.add_child(card)
			
			var card_margin = MarginContainer.new()
			card_margin.add_theme_constant_override("margin_left", 12)
			card_margin.add_theme_constant_override("margin_right", 12)
			card_margin.add_theme_constant_override("margin_top", 10)
			card_margin.add_theme_constant_override("margin_bottom", 10)
			card.add_child(card_margin)
			
			var card_hbox = HBoxContainer.new()
			card_hbox.add_theme_constant_override("separation", 15)
			card_margin.add_child(card_hbox)
			
			var r_icon = TextureRect.new()
			r_icon.custom_minimum_size = Vector2(48, 48)
			r_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r_icon.texture = load("res://assets/sprites/valerie.png")
			card_hbox.add_child(r_icon)
			
			var card_vbox = VBoxContainer.new()
			card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card_hbox.add_child(card_vbox)
			
			var card_name = Label.new()
			card_name.text = "VALERIE THE CHRONOMANCER"
			_style_control(card_name, 18, Color("#ff5555"))
			card_vbox.add_child(card_name)
			
			var card_req = Label.new()
			card_req.text = "Recruitment Cost: 50,000 Gold"
			_style_control(card_req, 14, Color("#F0E68C"))
			card_vbox.add_child(card_req)
			
			var recruit_btn = Button.new()
			recruit_btn.text = "RECRUIT"
			recruit_btn.custom_minimum_size = Vector2(120, 36)
			_style_button(recruit_btn, Color("#d4a359"), Color("#edd1a1"), 16)
			recruit_btn.add_theme_color_override("font_color", Color("#141414"))
			recruit_btn.disabled = InventoryManager.gold < 50000
			if recruit_btn.disabled:
				recruit_btn.modulate = Color(0.5, 0.5, 0.5)
			recruit_btn.pressed.connect(_on_recruit_valerie_pressed)
			card_hbox.add_child(recruit_btn)
			
		if not GameManager.unlocked_characters.has("Lyra"):
			var card = PanelContainer.new()
			card.add_theme_stylebox_override("panel", _create_style_flat(Color("#141414"), Color("#8c6a3c"), 1, 4))
			list_vbox.add_child(card)
			
			var card_margin = MarginContainer.new()
			card_margin.add_theme_constant_override("margin_left", 12)
			card_margin.add_theme_constant_override("margin_right", 12)
			card_margin.add_theme_constant_override("margin_top", 10)
			card_margin.add_theme_constant_override("margin_bottom", 10)
			card.add_child(card_margin)
			
			var card_hbox = HBoxContainer.new()
			card_hbox.add_theme_constant_override("separation", 15)
			card_margin.add_child(card_hbox)
			
			var r_icon = TextureRect.new()
			r_icon.custom_minimum_size = Vector2(48, 48)
			r_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r_icon.texture = load("res://assets/sprites/lyra.png")
			card_hbox.add_child(r_icon)
			
			var card_vbox = VBoxContainer.new()
			card_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card_hbox.add_child(card_vbox)
			
			var card_name = Label.new()
			card_name.text = "LYRA THE CLERIC"
			_style_control(card_name, 18, Color("#ff5555"))
			card_vbox.add_child(card_name)
			
			var card_req = Label.new()
			card_req.text = "Clear Stage 1 to unlock."
			_style_control(card_req, 14, Color("#edd1a1"))
			card_vbox.add_child(card_req)
			
		if GameManager.unlocked_characters.has("Caelen") and GameManager.unlocked_characters.has("Valerie") and GameManager.unlocked_characters.has("Lyra"):
			var card = PanelContainer.new()
			card.add_theme_stylebox_override("panel", _create_style_flat(Color("#141414"), Color("#8c6a3c"), 1, 4))
			list_vbox.add_child(card)
			
			var card_margin = MarginContainer.new()
			card_margin.add_theme_constant_override("margin_left", 15)
			card_margin.add_theme_constant_override("margin_right", 15)
			card_margin.add_theme_constant_override("margin_top", 15)
			card_margin.add_theme_constant_override("margin_bottom", 15)
			card.add_child(card_margin)
			
			var lbl = Label.new()
			lbl.text = "All heroes successfully recruited!"
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_style_control(lbl, 18, Color("#a7f070"))
			card_margin.add_child(lbl)

# ----------------- HELPER METHODS -----------------
func _create_style_flat(bg: Color, border: Color, border_w: int = 2, corner_r: int = 6) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_w)
	style.corner_radius_top_left = corner_r
	style.corner_radius_top_right = corner_r
	style.corner_radius_bottom_left = corner_r
	style.corner_radius_bottom_right = corner_r
	return style

func _style_control(control: Control, size: int, color: Color = Color.TRANSPARENT):
	if custom_font:
		control.add_theme_font_override("font", custom_font)
	
	# Massive font scaling to fill blank space
	var final_size = size * 1.5
	control.add_theme_font_size_override("font_size", final_size)
	if color != Color.TRANSPARENT:
		control.add_theme_color_override("font_color", color)
		
	# Ensure Control Node utilizes vertical/horizontal space if possible
	if control is Label and not control.autowrap_mode:
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _style_button(btn: Button, bg_normal: Color, border_normal: Color, font_size: int = 18):
	_style_control(btn, font_size)
	
	# Set size flags for button so it utilizes horizontal space
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var normal_sb = _create_style_flat(bg_normal, border_normal, 2, 4)
	var hover_sb = _create_style_flat(bg_normal.lightened(0.15), border_normal.lightened(0.2), 2, 4)
	var pressed_sb = _create_style_flat(bg_normal.darkened(0.15), border_normal.lightened(0.1), 2, 4)
	var disabled_sb = _create_style_flat(bg_normal.darkened(0.3), border_normal.darkened(0.3), 2, 4)
	
	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("disabled", disabled_sb)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	btn.add_theme_color_override("font_color", Color("#edd1a1"))
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", Color("#edd1a1"))
	btn.add_theme_color_override("font_disabled_color", Color("#887060"))

func _style_option_button(opt: OptionButton, font_size: int = 16):
	_style_control(opt, font_size)
	
	var normal_sb = _create_style_flat(Color("#141414"), Color("#8c6a3c"), 1, 4)
	var hover_sb = _create_style_flat(Color("#252321"), Color("#edd1a1"), 1, 4)
	
	opt.add_theme_stylebox_override("normal", normal_sb)
	opt.add_theme_stylebox_override("hover", hover_sb)
	opt.add_theme_stylebox_override("pressed", normal_sb)
	opt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	opt.add_theme_color_override("font_color", Color("#edd1a1"))
	opt.add_theme_color_override("font_hover_color", Color("#ffffff"))
	
	var popup = opt.get_popup()
	if popup:
		popup.add_theme_font_override("font", custom_font)
		# Popup item font sizes should scale too
		var final_size = font_size
		if font_size <= 14:
			final_size = 18
		elif font_size <= 16:
			final_size = 20
		elif font_size <= 18:
			final_size = 22
		popup.add_theme_font_size_override("font_size", final_size)
		
		var panel_sb = _create_style_flat(Color("#1e1e1e"), Color("#8c6a3c"), 2, 6)
		popup.add_theme_stylebox_override("panel", panel_sb)
		
		popup.add_theme_color_override("font_color", Color("#edd1a1"))
		popup.add_theme_color_override("font_hover_color", Color("#ffffff"))

func create_scaled_miniature(parent: Control, sheet_path: String, frame_idx: int, hframes: int, vframes: int, modulate_color: Color = Color.WHITE):
	var port_center = CenterContainer.new()
	parent.add_child(port_center)
	
	var rect = TextureRect.new()
	rect.custom_minimum_size = Vector2(128, 128) # Scaled up to 128x128 for clear preview
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var tex = load(sheet_path)
	if tex:
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		var w = tex.get_width() / hframes
		var h = tex.get_height() / vframes
		var col = frame_idx % hframes
		var row = frame_idx / hframes
		atlas.region = Rect2(col * w, row * h, w, h)
		rect.texture = atlas
		rect.modulate = modulate_color
		
	port_center.add_child(rect)

# Helper to load sprite frame into TextureRect (unscaled)
func create_enemy_miniature(parent: Control, sheet_path: String, frame_idx: int, hframes: int, vframes: int, modulate_color: Color = Color.WHITE):
	var rect = TextureRect.new()
	rect.custom_minimum_size = Vector2(32, 32)
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var tex = load(sheet_path)
	if tex:
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		var w = tex.get_width() / hframes
		var h = tex.get_height() / vframes
		var col = frame_idx % hframes
		var row = frame_idx / hframes
		atlas.region = Rect2(col * w, row * h, w, h)
		rect.texture = atlas
		rect.modulate = modulate_color
		
	parent.add_child(rect)

# Helper to create icon + stat label row
func create_icon_stat_row(parent: Control, icon_name: String, value_text: String):
	var hbox = HBoxContainer.new()
	hbox.theme_override_constants_separation = 10
	parent.add_child(hbox)
	
	var rect = TextureRect.new()
	rect.custom_minimum_size = Vector2(16, 16)
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var icon_path = "res://assets/icons/icon_%s.png" % icon_name
	if ResourceLoader.exists(icon_path):
		rect.texture = load(icon_path)
	hbox.add_child(rect)
	
	var val_lbl = Label.new()
	val_lbl.text = value_text
	_style_control(val_lbl, 16, Color("#edd1a1"))
	hbox.add_child(val_lbl)

func get_tavern_reputation() -> Dictionary:
	var kills = GameManager.total_kills
	var level = 1
	var next_req = 100
	var current_prev = 0
	
	if kills >= 1000:
		level = 5
		next_req = 5000
		current_prev = 1000
	elif kills >= 500:
		level = 4
		next_req = 1000
		current_prev = 500
	elif kills >= 250:
		level = 3
		next_req = 500
		current_prev = 250
	elif kills >= 100:
		level = 2
		next_req = 250
		current_prev = 100
	else:
		level = 1
		next_req = 100
		current_prev = 0
		
	return {
		"level": level,
		"next_req": next_req,
		"current_prev": current_prev
	}

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		GameManager.change_state(GameManager.GameState.MAIN_MENU)
		get_viewport().set_input_as_handled()
