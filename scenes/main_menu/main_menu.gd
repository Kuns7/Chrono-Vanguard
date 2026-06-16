extends Control

@onready var start_btn = $Buttons/StartButton
@onready var tavern_btn = $Buttons/TavernButton
@onready var options_btn = $Buttons/OptionsButton
@onready var exit_btn = $Buttons/ExitButton
@onready var buttons_container = $Buttons
@onready var title_label = $Title

# Custom visual nodes
var arrow_indicator: Label
var clock_time: float = 0.0
var title_orig_y: float = 0.0
var fade_overlay: ColorRect

# Options Panel reference
var options_panel: Panel
var credits_panel: Panel

func _ready():
	# Play Main Menu Theme
	AudioManager.play_bgm("Title_Theme_Aethelgard.ogg")
	
	# Apply Custom Theme Programmatically
	theme = create_custom_theme()
	
	# Initial positioning for entry animations
	title_orig_y = title_label.position.y
	title_label.position.y = -150
	
	var orig_buttons_y = buttons_container.position.y
	buttons_container.position.y = 1200
	buttons_container.modulate.a = 0.0
	
	# Setup selector arrow
	arrow_indicator = Label.new()
	arrow_indicator.text = ">"
	arrow_indicator.add_theme_font_size_override("font_size", 28)
	arrow_indicator.modulate = Color(0.65, 0.94, 0.44) # Yellowish green
	add_child(arrow_indicator)
	arrow_indicator.hide()
	
	# Setup Credits Button Dynamically
	var credits_btn = Button.new()
	credits_btn.name = "CreditsButton"
	credits_btn.text = "Credits"
	credits_btn.custom_minimum_size = Vector2(0, 60)
	buttons_container.add_child(credits_btn)
	buttons_container.move_child(credits_btn, exit_btn.get_index())
	
	# Connect Button Events (Unified hover and focus)
	for btn in [start_btn, tavern_btn, options_btn, credits_btn, exit_btn]:
		btn.focus_entered.connect(func(): _on_button_focused(btn))
		btn.focus_exited.connect(func(): _on_button_unfocused(btn))
		btn.mouse_entered.connect(func(): btn.grab_focus())
		btn.theme_type_variation = "Button"
		btn.add_theme_font_size_override("font_size", 24)
		# Pivot offset for smooth scale changes
		btn.pivot_offset = btn.size / 2
		
	start_btn.pressed.connect(_on_start_pressed)
	tavern_btn.pressed.connect(_on_tavern_pressed)
	options_btn.pressed.connect(_on_options_pressed)
	credits_btn.pressed.connect(_on_credits_pressed)
	exit_btn.pressed.connect(_on_exit_pressed)
	
	# Staggered entry animations
	var entry_tween = create_tween()
	entry_tween.set_parallel(true)
	# Slide in Title
	entry_tween.tween_property(title_label, "position:y", title_orig_y, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Slide in Buttons Container
	entry_tween.tween_property(buttons_container, "position:y", orig_buttons_y, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2)
	entry_tween.tween_property(buttons_container, "modulate:a", 1.0, 0.8).set_delay(0.2)
	
	# Default focus first button after slide in
	entry_tween.chain().tween_callback(func(): start_btn.grab_focus())

func _process(delta):
	clock_time += delta
	
	# Animate Title Bobbing (Smooth sine-wave)
	title_label.position.y = title_orig_y + sin(clock_time * 2.0) * 8.0
	
	# Animate Arrow indicator bobbing next to active button
	if arrow_indicator.visible:
		var active_btn = get_viewport().gui_get_focus_owner()
		if active_btn and active_btn is Button:
			var target_x = active_btn.global_position.x - 30 + sin(clock_time * 8.0) * 5.0
			var target_y = active_btn.global_position.y + (active_btn.size.y - arrow_indicator.size.y) / 2.0
			arrow_indicator.global_position = arrow_indicator.global_position.lerp(Vector2(target_x, target_y), 20.0 * delta)
			
	# Redraw clock hands
	queue_redraw()

func _draw():
	# Draw rotating Clock Hands behind the title logo representing temporal theme
	var center = Vector2(960, 150)
	
	# Clock face outline
	draw_arc(center, 120.0, 0, 2.0 * PI, 36, Color(0.65, 0.94, 0.44, 0.08), 2.0)
	
	# Clock ticks
	for i in range(12):
		var ang = i * PI / 6.0
		var inner = center + Vector2(cos(ang), sin(ang)) * 105.0
		var outer = center + Vector2(cos(ang), sin(ang)) * 120.0
		draw_line(inner, outer, Color(0.65, 0.94, 0.44, 0.1), 2.0)
		
	# Hour hand
	var hr_ang = clock_time * 0.05 - PI/2
	var hr_pt = center + Vector2(cos(hr_ang), sin(hr_ang)) * 60.0
	draw_line(center, hr_pt, Color(0.65, 0.94, 0.44, 0.12), 3.0)
	
	# Minute hand
	var min_ang = clock_time * 0.6 - PI/2
	var min_pt = center + Vector2(cos(min_ang), sin(min_ang)) * 95.0
	draw_line(center, min_pt, Color(0.65, 0.94, 0.44, 0.08), 2.0)

# Custom StyleBox Styling Generator
func create_custom_theme() -> Theme:
	var th = Theme.new()
	
	# Custom Font setup if exists
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		th.default_font = load("res://assets/fonts/m5x7.ttf")
		
	# Normal Button Box (#252321 warm charcoal, copper border #8c6a3c)
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color("#252321")
	style_normal.border_width_left = 2
	style_normal.border_width_top = 2
	style_normal.border_width_right = 2
	style_normal.border_width_bottom = 2
	style_normal.border_color = Color("#8c6a3c")
	style_normal.corner_radius_top_left = 4
	style_normal.corner_radius_top_right = 4
	style_normal.corner_radius_bottom_left = 4
	style_normal.corner_radius_bottom_right = 4
	
	# Hover/Focus Box (Yellowish-green glow #a7f070)
	var style_hover = StyleBoxFlat.new()
	style_hover.bg_color = Color("#2e2a27")
	style_hover.border_width_left = 2
	style_hover.border_width_top = 2
	style_hover.border_width_right = 2
	style_hover.border_width_bottom = 2
	style_hover.border_color = Color("#a7f070")
	style_hover.corner_radius_top_left = 4
	style_hover.corner_radius_top_right = 4
	style_hover.corner_radius_bottom_left = 4
	style_hover.corner_radius_bottom_right = 4
	
	# Pressed Box
	var style_pressed = StyleBoxFlat.new()
	style_pressed.bg_color = Color("#141414")
	style_pressed.border_width_left = 2
	style_pressed.border_width_top = 2
	style_pressed.border_width_right = 2
	style_pressed.border_width_bottom = 2
	style_pressed.border_color = Color("#edd1a1")
	style_pressed.corner_radius_top_left = 4
	style_pressed.corner_radius_top_right = 4
	style_pressed.corner_radius_bottom_left = 4
	style_pressed.corner_radius_bottom_right = 4
	
	th.set_stylebox("normal", "Button", style_normal)
	th.set_stylebox("hover", "Button", style_hover)
	th.set_stylebox("focus", "Button", style_hover)
	th.set_stylebox("pressed", "Button", style_pressed)
	
	# Text colors
	th.set_color("font_color", "Button", Color("#edd1a1"))
	th.set_color("font_hover_color", "Button", Color("#a7f070"))
	th.set_color("font_focus_color", "Button", Color("#a7f070"))
	th.set_color("font_pressed_color", "Button", Color("#ffffff"))
	
	return th

# Unified Focus and Hover Feedbacks
func _on_button_focused(btn: Button):
	# Audio feedback
	AudioManager.play_sfx("Sfx_UI_Hover.wav")
	
	# Visual slide offset + scale
	var t = create_tween()
	t.set_parallel(true)
	t.tween_property(btn, "position:x", 12.0, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(btn, "scale", Vector2(1.06, 1.06), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	# Display and snap arrow indicator position immediately
	if not arrow_indicator.visible:
		arrow_indicator.show()
		arrow_indicator.global_position = Vector2(btn.global_position.x - 30, btn.global_position.y + (btn.size.y - arrow_indicator.size.y) / 2)

func _on_button_unfocused(btn: Button):
	# Reset offset + scale
	var t = create_tween()
	t.set_parallel(true)
	t.tween_property(btn, "position:x", 0.0, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

# Exit Fade Animation Flow
func trigger_fade_exit(next_state: GameManager.GameState):
	# Spawn dark overlay
	fade_overlay = ColorRect.new()
	fade_overlay.color = Color(0, 0, 0, 0)
	fade_overlay.size = Vector2(1920, 1080) # Fullscreen viewport size
	add_child(fade_overlay)
	
	var t = create_tween()
	t.tween_property(fade_overlay, "color:a", 1.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.chain().tween_callback(func():
		GameManager.change_state(next_state)
	)

func _on_start_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	arrow_indicator.hide()
	trigger_fade_exit(GameManager.GameState.STORY_INTRO)

func _on_tavern_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	arrow_indicator.hide()
	trigger_fade_exit(GameManager.GameState.BASE_TOWN)

func _on_options_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	show_options_popup()

func _on_exit_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	# Fade and quit
	var t = create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.chain().tween_callback(func(): get_tree().quit())

func show_options_popup():
	if is_instance_valid(options_panel):
		options_panel.show()
		UIManager.push_popup(options_panel)
		return
		
	# Create options panel (sized larger to fit reset progress button)
	options_panel = Panel.new()
	options_panel.name = "OptionsPanel"
	options_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	options_panel.size = Vector2(500, 380)
	options_panel.custom_minimum_size = Vector2(500, 380)
	add_child(options_panel)
	
	# Center options panel in the parent viewport dynamically
	options_panel.anchor_left = 0.5
	options_panel.anchor_top = 0.5
	options_panel.anchor_right = 0.5
	options_panel.anchor_bottom = 0.5
	options_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	options_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	options_panel.offset_left = -250
	options_panel.offset_right = 250
	options_panel.offset_top = -190
	options_panel.offset_bottom = 190
	
	# Apply stylebox flat style (charcoal background with copper border)
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color("#1e1e1e")
	panel_sb.border_color = Color("#8c6a3c")
	panel_sb.set_border_width_all(3)
	panel_sb.corner_radius_top_left = 6
	panel_sb.corner_radius_top_right = 6
	panel_sb.corner_radius_bottom_left = 6
	panel_sb.corner_radius_bottom_right = 6
	options_panel.add_theme_stylebox_override("panel", panel_sb)
	
	# Margin Container
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 15)
	margin.add_theme_constant_override("margin_bottom", 15)
	options_panel.add_child(margin)
	
	# VBox
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 15)
	margin.add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = "OPTIONS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if theme.default_font:
		title.add_theme_font_override("font", theme.default_font)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color("#edd1a1"))
	vbox.add_child(title)
	
	# BGM Volume Control Row
	var bgm_hbox = HBoxContainer.new()
	bgm_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(bgm_hbox)
	
	var bgm_lbl = Label.new()
	bgm_lbl.text = "BGM Volume"
	bgm_lbl.custom_minimum_size = Vector2(120, 0)
	if theme.default_font:
		bgm_lbl.add_theme_font_override("font", theme.default_font)
	bgm_lbl.add_theme_font_size_override("font_size", 20)
	bgm_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	bgm_hbox.add_child(bgm_lbl)
	
	var bgm_slider = HSlider.new()
	bgm_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bgm_slider.min_value = 0.0
	bgm_slider.max_value = 1.0
	bgm_slider.step = 0.05
	var bgm_bus_idx = AudioServer.get_bus_index("BGM")
	if bgm_bus_idx == -1:
		bgm_bus_idx = AudioServer.get_bus_index("Master")
	bgm_slider.value = db_to_linear(AudioServer.get_bus_volume_db(bgm_bus_idx))
	bgm_slider.value_changed.connect(func(val):
		AudioServer.set_bus_volume_db(bgm_bus_idx, linear_to_db(val))
	)
	bgm_hbox.add_child(bgm_slider)
	
	# SFX Volume Control Row
	var sfx_hbox = HBoxContainer.new()
	sfx_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(sfx_hbox)
	
	var sfx_lbl = Label.new()
	sfx_lbl.text = "SFX Volume"
	sfx_lbl.custom_minimum_size = Vector2(120, 0)
	if theme.default_font:
		sfx_lbl.add_theme_font_override("font", theme.default_font)
	sfx_lbl.add_theme_font_size_override("font_size", 20)
	sfx_lbl.add_theme_color_override("font_color", Color("#ffffff"))
	sfx_hbox.add_child(sfx_lbl)
	
	var sfx_slider = HSlider.new()
	sfx_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 1.0
	sfx_slider.step = 0.05
	var sfx_bus_idx = AudioServer.get_bus_index("SFX")
	if sfx_bus_idx == -1:
		sfx_bus_idx = AudioServer.get_bus_index("Master")
	sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(sfx_bus_idx))
	sfx_slider.value_changed.connect(func(val):
		AudioServer.set_bus_volume_db(sfx_bus_idx, linear_to_db(val))
	)
	sfx_hbox.add_child(sfx_slider)
	
	# Reset Progress Button (Styled Red with click confirmation safety check)
	var reset_btn = Button.new()
	reset_btn.text = "RESET PROGRESS"
	reset_btn.custom_minimum_size = Vector2(200, 40)
	reset_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	
	var r_btn_normal = StyleBoxFlat.new()
	r_btn_normal.bg_color = Color("#5a1818")
	r_btn_normal.border_color = Color("#ff5555")
	r_btn_normal.set_border_width_all(2)
	r_btn_normal.corner_radius_top_left = 4
	r_btn_normal.corner_radius_top_right = 4
	r_btn_normal.corner_radius_bottom_left = 4
	r_btn_normal.corner_radius_bottom_right = 4
	
	var r_btn_hover = StyleBoxFlat.new()
	r_btn_hover.bg_color = Color("#7a2222")
	r_btn_hover.border_color = Color("#ff8888")
	r_btn_hover.set_border_width_all(2)
	r_btn_hover.corner_radius_top_left = 4
	r_btn_hover.corner_radius_top_right = 4
	r_btn_hover.corner_radius_bottom_left = 4
	r_btn_hover.corner_radius_bottom_right = 4
	
	reset_btn.add_theme_stylebox_override("normal", r_btn_normal)
	reset_btn.add_theme_stylebox_override("hover", r_btn_hover)
	reset_btn.add_theme_stylebox_override("pressed", r_btn_normal)
	reset_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	if theme.default_font:
		reset_btn.add_theme_font_override("font", theme.default_font)
	reset_btn.add_theme_font_size_override("font_size", 18)
	reset_btn.add_theme_color_override("font_color", Color("#ffffff"))
	reset_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	
	var reset_state = {"confirm": false}
	reset_btn.pressed.connect(func():
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		if not reset_state["confirm"]:
			reset_state["confirm"] = true
			reset_btn.text = "CONFIRM RESET?"
			r_btn_normal.bg_color = Color("#9e1c1c")
			reset_btn.add_theme_color_override("font_color", Color("#ffff00"))
		else:
			GameManager.reset_game_progress()
			reset_state["confirm"] = false
			reset_btn.text = "RESET PROGRESS"
			r_btn_normal.bg_color = Color("#5a1818")
			reset_btn.add_theme_color_override("font_color", Color("#ffffff"))
			AudioManager.play_sfx("Sfx_Magic_Chime.wav")
			options_panel.hide()
			UIManager.pop_popup()
			get_tree().reload_current_scene()
	)
	vbox.add_child(reset_btn)
	
	# Spacer
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 10)
	vbox.add_child(spacer)
	
	# Close button
	var close_btn = Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(150, 40)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	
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
	
	close_btn.add_theme_stylebox_override("normal", btn_normal)
	close_btn.add_theme_stylebox_override("hover", btn_hover)
	close_btn.add_theme_stylebox_override("pressed", btn_normal)
	close_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	if theme.default_font:
		close_btn.add_theme_font_override("font", theme.default_font)
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.add_theme_color_override("font_color", Color("#edd1a1"))
	close_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		options_panel.hide()
		UIManager.pop_popup()
	)
	vbox.add_child(close_btn)
	
	UIManager.push_popup(options_panel)

func _on_credits_pressed():
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	show_credits_popup()

func show_credits_popup():
	if is_instance_valid(credits_panel):
		credits_panel.show()
		UIManager.push_popup(credits_panel)
		return
		
	# Create credits panel
	credits_panel = Panel.new()
	credits_panel.name = "CreditsPanel"
	credits_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	credits_panel.size = Vector2(600, 480)
	credits_panel.custom_minimum_size = Vector2(600, 480)
	add_child(credits_panel)
	
	# Center credits panel dynamically
	credits_panel.anchor_left = 0.5
	credits_panel.anchor_top = 0.5
	credits_panel.anchor_right = 0.5
	credits_panel.anchor_bottom = 0.5
	credits_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	credits_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	credits_panel.offset_left = -300
	credits_panel.offset_right = 300
	credits_panel.offset_top = -240
	credits_panel.offset_bottom = 240
	
	# Flat stylebox matching options menu
	var panel_sb = StyleBoxFlat.new()
	panel_sb.bg_color = Color("#1e1e1e")
	panel_sb.border_color = Color("#8c6a3c")
	panel_sb.set_border_width_all(3)
	panel_sb.corner_radius_top_left = 6
	panel_sb.corner_radius_top_right = 6
	panel_sb.corner_radius_bottom_left = 6
	panel_sb.corner_radius_bottom_right = 6
	credits_panel.add_theme_stylebox_override("panel", panel_sb)
	
	# Margin Container
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 25)
	credits_panel.add_child(margin)
	
	# VBox
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 20)
	margin.add_child(vbox)
	
	# Title
	var title = Label.new()
	title.text = "CREDITS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if theme.default_font:
		title.add_theme_font_override("font", theme.default_font)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("#edd1a1"))
	vbox.add_child(title)
	
	# Separator line
	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = Color("#8c6a3c")
	vbox.add_child(sep)
	
	# Credits Text
	var credits_text = RichTextLabel.new()
	credits_text.bbcode_enabled = true
	credits_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if theme.default_font:
		credits_text.add_theme_font_override("normal_font", theme.default_font)
		credits_text.add_theme_font_override("bold_font", theme.default_font)
	credits_text.add_theme_font_size_override("normal_font_size", 20)
	credits_text.add_theme_font_size_override("bold_font_size", 22)
	
	# BBCode content
	credits_text.text = "[center]" + \
		"[color=#a7f070][b]CHRONO VANGUARD[/b][/color]\n" + \
		"[color=#888888]Version 1.0.0[/color]\n\n" + \
		"[b]Lead Developer & Design[/b]\n" + \
		"[color=#edd1a1]Google DeepMind Advanced Agentic Coding Team[/color]\n\n" + \
		"[b]Art & Sprite Assets[/b]\n" + \
		"[color=#edd1a1]Pixel Art Heritage Pack[/color]\n\n" + \
		"[b]Music & Sound Effects[/b]\n" + \
		"[color=#edd1a1]Chronoguard Sound Studio[/color]\n\n" + \
		"[b]Special Thanks[/b]\n" + \
		"[color=#a7f070]You, the Player![/color]" + \
		"[/center]"
	
	vbox.add_child(credits_text)
	
	# Close button
	var close_btn = Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(150, 40)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	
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
	
	close_btn.add_theme_stylebox_override("normal", btn_normal)
	close_btn.add_theme_stylebox_override("hover", btn_hover)
	close_btn.add_theme_stylebox_override("pressed", btn_normal)
	close_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	
	if theme.default_font:
		close_btn.add_theme_font_override("font", theme.default_font)
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.add_theme_color_override("font_color", Color("#edd1a1"))
	close_btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	
	close_btn.pressed.connect(func():
		AudioManager.play_sfx("Sfx_UI_Click.wav")
		credits_panel.hide()
		UIManager.pop_popup()
	)
	vbox.add_child(close_btn)
	
	UIManager.push_popup(credits_panel)
