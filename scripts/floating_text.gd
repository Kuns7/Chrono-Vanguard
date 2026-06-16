extends Marker2D

var text: String = ""
var color: Color = Color.WHITE
var is_crit: bool = false

func _ready():
	var label = Label.new()
	add_child(label)
	label.text = text
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.grow_vertical = Control.GROW_DIRECTION_BOTH
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	var settings = LabelSettings.new()
	settings.font_color = color
	
	# Try loading font
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		settings.font = load("res://assets/fonts/m5x7.ttf")
		
	if is_crit:
		settings.font_size = 32
		settings.outline_color = Color(0.9, 0.7, 0.1) # Gold
		settings.outline_size = 6
		
		# Scale up animation for crit
		scale = Vector2(1.5, 1.5)
		var scale_tween = create_tween()
		scale_tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		settings.font_size = 22
		settings.outline_color = Color.BLACK
		settings.outline_size = 4
		
	label.label_settings = settings
	
	# Movement tween
	var tween = create_tween()
	tween.set_parallel(true)
	var target_pos = position + Vector2(randf_range(-20, 20), -35)
	tween.tween_property(self, "position", target_pos, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.6).set_delay(0.2)
	tween.chain().tween_callback(queue_free)
