extends Control

@onready var try_again_btn = $VBox/TryAgainButton
@onready var town_btn = $VBox/TownButton

var custom_font: Font = null

func _ready():
	AudioManager.play_bgm("Requiem_of_Time.ogg")
	
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		custom_font = load("res://assets/fonts/m5x7.ttf")
		
	# Setup solid charcoal background
	var bg_rect = ColorRect.new()
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg_rect)
	move_child(bg_rect, 0)
	
	# Style labels programmatically
	for child in get_children() + $VBox.get_children():
		if child is Label:
			if custom_font:
				child.add_theme_font_override("font", custom_font)
			if "OVER" in child.text.to_upper():
				child.add_theme_font_size_override("font_size", 40)
				child.add_theme_color_override("font_color", Color("#ff5555")) # Warning red
			else:
				child.add_theme_font_size_override("font_size", 20)
				child.add_theme_color_override("font_color", Color("#edd1a1"))
				
	try_again_btn.pressed.connect(_on_try_again_pressed)
	town_btn.pressed.connect(_on_town_pressed)
	
	for btn in [try_again_btn, town_btn]:
		btn.mouse_entered.connect(func(): AudioManager.play_sfx("Sfx_UI_Hover.wav"))
		
		if custom_font:
			btn.add_theme_font_override("font", custom_font)
		btn.add_theme_font_size_override("font_size", 22)
		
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
		
		btn.add_theme_stylebox_override("normal", btn_normal)
		btn.add_theme_stylebox_override("hover", btn_hover)
		btn.add_theme_stylebox_override("pressed", btn_normal)
		btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		
		btn.add_theme_color_override("font_color", Color("#edd1a1"))
		btn.add_theme_color_override("font_hover_color", Color("#ffffff"))

func _on_try_again_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	# Reload current stage
	GameManager.load_stage(GameManager.current_stage_index, GameManager.current_difficulty)

func _on_town_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	GameManager.change_state(GameManager.GameState.BASE_TOWN)
