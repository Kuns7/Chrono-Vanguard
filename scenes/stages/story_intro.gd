extends Control

@onready var story_label = $StoryLabel
@onready var continue_btn = $ContinueButton

var story_text = [
	"The world of Aethelgard was once a fertile land protected by the Grand Chronos Crystal...",
	"But then, a mysterious phenomenon called The Temporal Fractures appeared, spewing ancient monsters and dystopian beasts.",
	"The great Hero Guild collapsed, leaving adventurers scattered and hopeless.",
	"Eldrin, an apprentice warrior who survived the frontline fortress collapse, woke up in a remote village...",
	"Realizing the heavy burden on his shoulders, Eldrin vows to seal the Temporal Fractures and save Aethelgard alone as the lone vanguard.",
	"His journey starts now..."
]

var custom_font: Font = null
var current_line: int = 0

func _ready():
	AudioManager.play_bgm("The_Fracture_History.ogg")
	
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		custom_font = load("res://assets/fonts/m5x7.ttf")
		
	# Setup background ColorRect to ensure pure #141414 charcoal backdrop
	var bg_rect = ColorRect.new()
	bg_rect.color = Color("#141414")
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg_rect)
	move_child(bg_rect, 0)
	
	# Style story label
	if custom_font:
		story_label.add_theme_font_override("font", custom_font)
	story_label.add_theme_font_size_override("font_size", 24)
	story_label.add_theme_color_override("font_color", Color("#edd1a1"))
	
	# Style continue button
	if custom_font:
		continue_btn.add_theme_font_override("font", custom_font)
	continue_btn.add_theme_font_size_override("font_size", 20)
	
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
	
	continue_btn.add_theme_stylebox_override("normal", btn_normal)
	continue_btn.add_theme_stylebox_override("hover", btn_hover)
	continue_btn.add_theme_stylebox_override("pressed", btn_normal)
	continue_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	continue_btn.add_theme_color_override("font_color", Color("#edd1a1"))
	continue_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	
	show_line()
	continue_btn.pressed.connect(_on_continue_pressed)

func show_line():
	story_label.text = story_text[current_line]
	story_label.modulate.a = 0.0
	var t = create_tween()
	t.tween_property(story_label, "modulate:a", 1.0, 1.0)

func _on_continue_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	current_line += 1
	if current_line < story_text.size():
		show_line()
	else:
		GameManager.change_state(GameManager.GameState.BASE_TOWN)
