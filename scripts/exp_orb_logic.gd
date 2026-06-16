extends Line2D

var exp_amount: float = 0.0
var gold_amount: int = 0
var target_hero: CharacterBody2D = null

func _ready():
	# Make it look like a glowing green line/dot
	width = 3.0
	default_color = Color(0.65, 0.94, 0.44) # Yellowish green glow
	points = PackedVector2Array([Vector2.ZERO, Vector2(2, 2)])

func _physics_process(delta):
	# Find current leader
	if not is_instance_valid(target_hero) or target_hero.hp <= 0:
		target_hero = get_leader()
		
	if is_instance_valid(target_hero):
		# Lerp position to hero
		global_position = global_position.lerp(target_hero.global_position, 7.0 * delta)
		
		# Collision check
		if global_position.distance_to(target_hero.global_position) < 12.0:
			collect()
	else:
		# Just float around if no leader
		position += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 10 * delta

func get_leader() -> CharacterBody2D:
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.character_name == "Eldrin" and member.hp > 0:
			return member
	for member in party:
		if member.hp > 0:
			return member
	return null

func collect():
	CharacterProgression.add_exp(exp_amount)
	InventoryManager.gold += gold_amount
	# Play a quiet pick up SFX
	AudioManager.play_sfx("Sfx_UI_Click.wav")
	queue_free()
