extends Node

var active_popups: Array = []

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS # UIManager must always run to handle close buttons/keys

func push_popup(popup: Control):
	if active_popups.has(popup):
		return
	active_popups.append(popup)
	popup.show()
	get_tree().paused = true
	print("Pushed popup: ", popup.name)

func pop_popup() -> Control:
	if active_popups.is_empty():
		return null
	var popup = active_popups.pop_back()
	popup.hide()
	if active_popups.is_empty():
		get_tree().paused = false
	print("Popped popup: ", popup.name)
	return popup

func clear_popups():
	for popup in active_popups:
		if is_instance_valid(popup):
			popup.hide()
	active_popups.clear()
	get_tree().paused = false

func _input(event):
	# Allow escape key to close popups
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE):
		if not active_popups.is_empty():
			pop_popup()
			get_viewport().set_input_as_handled()
