extends Control

@onready var kills_val = $VBox/Grid/KillsVal
@onready var combo_val = $VBox/Grid/ComboVal
@onready var time_val = $VBox/Grid/TimeVal
@onready var damage_val = $VBox/Grid/DamageVal
@onready var bonuses_val = $VBox/Grid/BonusesVal
@onready var total_val = $VBox/TotalScoreVal
@onready var grade_stamp = $GradeStamp
@onready var loot_label = $VBox/LootLabel
@onready var town_btn = $VBox/TownButton

var custom_font: Font = null
var title_lbl: Label
var gold_val_node: Label
var exp_val_node: Label

func _ready():
	# Hide legacy scene node Title at the top
	var old_title = get_node_or_null("Title")
	if old_title: old_title.hide()
	
	# Hide legacy stamp
	if grade_stamp: grade_stamp.hide()
	
	# Hide grid and total score
	var grid = $VBox/Grid
	if grid: grid.hide()
	if total_val: total_val.hide()
	
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		custom_font = load("res://assets/fonts/m5x7.ttf")
		
	# Setup charcoal background ColorRect
	var bg_rect = ColorRect.new()
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg_rect)
	move_child(bg_rect, 0)
	
	# Create new custom labels in VBox
	var vbox = $VBox
	vbox.add_theme_constant_override("separation", 24)
	
	title_lbl = Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_style_control(title_lbl, 36, Color("#ffffff"))
	vbox.add_child(title_lbl)
	vbox.move_child(title_lbl, 0)
	
	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 3)
	sep.color = Color("#edd1a1")
	vbox.add_child(sep)
	vbox.move_child(sep, 1)
	
	# Gold Display
	var gold_hbox = HBoxContainer.new()
	gold_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	gold_hbox.add_theme_constant_override("separation", 12)
	vbox.add_child(gold_hbox)
	vbox.move_child(gold_hbox, 2)
	
	var gold_icon = TextureRect.new()
	gold_icon.custom_minimum_size = Vector2(24, 24)
	gold_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gold_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists("res://assets/icons/icon_gold.png"):
		gold_icon.texture = load("res://assets/icons/icon_gold.png")
	gold_hbox.add_child(gold_icon)
	
	gold_val_node = Label.new()
	_style_control(gold_val_node, 24, Color("#F0E68C"))
	gold_val_node.hide()
	gold_hbox.add_child(gold_val_node)
	
	# EXP Display
	var exp_hbox = HBoxContainer.new()
	exp_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	exp_hbox.add_theme_constant_override("separation", 12)
	vbox.add_child(exp_hbox)
	vbox.move_child(exp_hbox, 3)
	
	var exp_icon = TextureRect.new()
	exp_icon.custom_minimum_size = Vector2(24, 24)
	exp_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	exp_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists("res://assets/icons/icon_spd.png"):
		exp_icon.texture = load("res://assets/icons/icon_spd.png")
	exp_hbox.add_child(exp_icon)
	
	exp_val_node = Label.new()
	_style_control(exp_val_node, 24, Color("#389cf2"))
	exp_val_node.hide()
	exp_hbox.add_child(exp_val_node)
	
	# Loot label style & reparent/position
	vbox.move_child(loot_label, 4)
	_style_control(loot_label, 24, Color("#edd1a1"))
	loot_label.hide()
	
	# Town Button positioning
	vbox.move_child(town_btn, 5)
	
	# Recursively style all labels
	if custom_font:
		_apply_menu_styles(self)
		
	_style_town_button()
	
	town_btn.pressed.connect(_on_town_pressed)
	town_btn.mouse_entered.connect(func(): AudioManager.play_sfx("Sfx_UI_Hover.wav"))

func _style_control(lbl: Label, size: int, color: Color):
	if custom_font:
		lbl.add_theme_font_override("font", custom_font)
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)

func _apply_menu_styles(node: Node):
	if node is Label:
		node.add_theme_font_override("font", custom_font)
		
	for child in node.get_children():
		_apply_menu_styles(child)

func _style_town_button():
	if custom_font:
		town_btn.add_theme_font_override("font", custom_font)
	town_btn.add_theme_font_size_override("font_size", 22)
	
	var btn_normal = StyleBoxFlat.new()
	btn_normal.bg_color = Color("#252321")
	btn_normal.border_color = Color("#8c6a3c")
	btn_normal.set_border_width_all(2)
	btn_normal.corner_radius_top_left = 4
	btn_normal.corner_radius_top_right = 4
	btn_normal.corner_radius_bottom_left = 4
	btn_normal.corner_radius_bottom_right = 4
	
	var btn_hover = StyleBoxFlat.new()
	btn_hover.bg_color = Color("#2e2a27")
	btn_hover.border_color = Color("#a7f070")
	btn_hover.set_border_width_all(2)
	btn_hover.corner_radius_top_left = 4
	btn_hover.corner_radius_top_right = 4
	btn_hover.corner_radius_bottom_left = 4
	btn_hover.corner_radius_bottom_right = 4
	
	town_btn.add_theme_stylebox_override("normal", btn_normal)
	town_btn.add_theme_stylebox_override("hover", btn_hover)
	town_btn.add_theme_stylebox_override("pressed", btn_normal)
	town_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	town_btn.add_theme_color_override("font_color", Color("#edd1a1"))
	town_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	
	# Load score data
	var data = GameManager.current_score_data
	if data.is_empty():
		data = {
			"gold_earned": 50,
			"exp_earned": 100,
			"loot_dropped": "Rare Greatsword",
			"victory": true
		}
		
	# Setup correct BGM based on victory
	if data.get("victory", false):
		AudioManager.play_bgm("Stage_Clear_Jingle.ogg")
		title_lbl.text = "EXPEDITION VICTORY"
		title_lbl.add_theme_color_override("font_color", Color("#a7f070"))
	else:
		AudioManager.play_bgm("Requiem_of_Time.ogg")
		title_lbl.text = "EXPEDITION DEFEATED"
		title_lbl.add_theme_color_override("font_color", Color("#ff5555"))
		
	reveal_metrics(data)

func reveal_metrics(data: Dictionary):
	var t = create_tween()
	
	t.tween_callback(func(): 
		gold_val_node.text = "+%d Gold" % data.get("gold_earned", 0)
		gold_val_node.show()
		AudioManager.play_sfx("Sfx_UI_Click.wav")
	).set_delay(0.4)
	
	t.tween_callback(func(): 
		exp_val_node.text = "+%d EXP" % data.get("exp_earned", 0)
		exp_val_node.show()
		AudioManager.play_sfx("Sfx_UI_Click.wav")
	).set_delay(0.4)
	
	t.tween_callback(func(): 
		var loot = data.get("loot_dropped", "None")
		if loot == "": loot = "None"
		loot_label.text = "Loot: " + loot
		loot_label.show()
		AudioManager.play_sfx("Sfx_Chest_Open.wav")
	).set_delay(0.4)

func stamp_shake():
	pass

func _on_town_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	GameManager.change_state(GameManager.GameState.BASE_TOWN)
