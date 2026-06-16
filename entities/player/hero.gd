extends CharacterBody2D

# Hero configuration
@export var character_name: String = "Eldrin"
var queue_slot: int = 0
var is_leader: bool = false
var behavior_priority: String = "Aggressive" # "Aggressive", "Defensive", "Support-Only"

# Dynamic stats
var hp: float = 100.0
var max_hp: float = 100.0
var mp: float = 100.0
var max_mp: float = 100.0
var attack_power: float = 10.0
var defense: float = 10.0
var crit_rate: float = 0.05
var speed: float = 150.0
var cd_reduction: float = 0.0

# Combat variables
var attack_cooldown: float = 0.0
var attack_speed_delay: float = 0.8 # Seconds between auto attacks
var target_enemy: CharacterBody2D = null

# Active Skill Cooldowns (in seconds)
var skill_cooldowns = {
	"skill1": 0.0,
	"skill2": 0.0,
	"skill3": 0.0,
	"skill4": 0.0,
	"ult1": 0.0,
	"ult2": 0.0
}

# Skill Cooldown Max values
var skill_cooldown_max = {
	"skill1": 4.0,   # Vanguard Slash
	"skill2": 12.0,  # Iron Fortress
	"skill3": 8.0,   # Provoking Shout
	"skill4": 10.0,  # Blazing Charge
	"ult1": 45.0,    # Judgement of Chronos
	"ult2": 60.0     # Aegis Renewal
}

var skill_mana_cost = {
	"skill1": 15.0,
	"skill2": 25.0,
	"skill3": 20.0,
	"skill4": 30.0,
	"ult1": 100.0,
	"ult2": 80.0
}

# Buff/State variables
var iron_fortress_timer: float = 0.0
var undying_will_timer: float = 0.0
var hit_flash_timer: float = 0.0
var is_dashing: bool = false
var dash_dir: Vector2 = Vector2.ZERO
var dash_timer: float = 0.0

# UI elements (created dynamically)
var hp_bar: TextureProgressBar
var mp_bar: TextureProgressBar
var name_label: Label
var shader_material: ShaderMaterial

# Animation variables
var anim_frame: float = 0.0
var anim_state: String = "idle"
var face_direction: Vector2 = Vector2.RIGHT
var target_move_pos: Vector2 = Vector2.ZERO

func _ready():
	z_index = 10 # Render player on top of enemies
	add_to_group("party")
	setup_collision()
	update_stats()
	hp = max_hp
	mp = max_mp
	setup_visuals()
	target_move_pos = global_position

func setup_collision():
	# Layer 2: Player body
	collision_layer = 2
	
	if queue_slot == 0:
		# Eldrin (Front Tank): collides with World (1) and Enemies (4)
		collision_mask = 1 | 4
	else:
		# Backline: collides with World (1) only, enabling them to stand close and shoot through
		collision_mask = 1
		
	# Main Collision Shape for body
	var main_col = CollisionShape2D.new()
	main_col.name = "BodyCollision"
	var shape = CircleShape2D.new()
	shape.radius = 12.0
	main_col.shape = shape
	add_child(main_col)
	
	# Navigation Agent (for pathfinding around obstacles)
	var nav = NavigationAgent2D.new()
	nav.name = "NavAgent"
	nav.avoidance_enabled = false
	nav.path_desired_distance = 20.0
	nav.target_desired_distance = 20.0
	add_child(nav)

func update_stats():
	var stats = CharacterProgression.get_stats(character_name)
	if stats.is_empty():
		return
		
	max_hp = stats["hp_max"]
	max_mp = stats["mana_max"]
	attack_power = stats["attack"]
	defense = stats["defense"]
	crit_rate = stats["crit_rate"]
	speed = stats["speed"]
	cd_reduction = stats["cd_reduction"]
	
	# Clamp HP/MP if they exceed max
	hp = clampf(hp, 0.0, max_hp)
	mp = clampf(mp, 0.0, max_mp)

func setup_visuals():
	# Create sprite node with hit flash shader
	var sprite = Sprite2D.new()
	sprite.name = "Sprite"
	add_child(sprite)
	
	# Setup hit flash shader
	var shader = load("res://scripts/shaders/hit_flash.gdshader")
	shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	shader_material.set_shader_parameter("active", false)
	sprite.material = shader_material
	
	# --- Data-driven sprite setup via SpriteRegistry ---
	var reg_data = SpriteRegistry.get_hero_data(character_name)
	var tex_path: String
	if reg_data.is_empty():
		# Fallback: direct path by lowercase name
		tex_path = "res://assets/sprites/%s.png" % character_name.to_lower()
	else:
		tex_path = reg_data["tex_path"]
	
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if reg_data.is_empty():
			sprite.hframes = 14
			sprite.vframes = 6
			sprite.scale = Vector2(3.0, 3.0)
			sprite.offset = Vector2(0, -6)
		else:
			sprite.hframes = reg_data["hframes"]
			sprite.vframes = reg_data["vframes"]
			sprite.scale = reg_data["scale"]
			sprite.offset = reg_data["offset"]
		sprite.frame = 0
	sprite.modulate = Color(1, 1, 1, 1)
	
	# Draw UI progress bars overhead
	var bar_container = VBoxContainer.new()
	bar_container.name = "HUD"
	bar_container.custom_minimum_size = Vector2(100, 40)
	bar_container.anchors_preset = Control.PRESET_CENTER
	bar_container.position = Vector2(-50, -170)
	add_child(bar_container)
	
	# HP Bar
	hp_bar = TextureProgressBar.new()
	hp_bar.name = "HPBar"
	hp_bar.value = 100
	hp_bar.min_value = 0
	hp_bar.max_value = 100
	hp_bar.custom_minimum_size = Vector2(100, 8)
	hp_bar.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
	hp_bar.nine_patch_stretch = true
	hp_bar.texture_under = create_solid_color_texture(Color(0.2, 0.1, 0.1), 100, 8)
	hp_bar.texture_progress = create_solid_color_texture(Color(0.8, 0.1, 0.1), 100, 8)
	bar_container.add_child(hp_bar)
	
	# MP Bar
	mp_bar = TextureProgressBar.new()
	mp_bar.name = "MPBar"
	mp_bar.value = 100
	mp_bar.min_value = 0
	mp_bar.max_value = 100
	mp_bar.custom_minimum_size = Vector2(100, 6)
	mp_bar.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
	mp_bar.nine_patch_stretch = true
	mp_bar.texture_under = create_solid_color_texture(Color(0.1, 0.1, 0.2), 100, 6)
	mp_bar.texture_progress = create_solid_color_texture(Color(0.2, 0.4, 0.9), 100, 6)
	bar_container.add_child(mp_bar)
	
	# Name Label
	name_label = Label.new()
	name_label.text = character_name
	var settings = LabelSettings.new()
	settings.font_size = 14
	settings.outline_color = Color.BLACK
	settings.outline_size = 2
	if ResourceLoader.exists("res://assets/fonts/m5x7.ttf"):
		settings.font = load("res://assets/fonts/m5x7.ttf")
	name_label.label_settings = settings
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bar_container.add_child(name_label)

func create_solid_color_texture(color: Color, w: int, h: int) -> ImageTexture:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)

func _physics_process(delta):
	# Decrement cooldowns
	if attack_cooldown > 0:
		attack_cooldown -= delta
		
	for skill in skill_cooldowns.keys():
		if skill_cooldowns[skill] > 0:
			# Apply Valerie's CDR or equipment CDR
			var actual_cdr = cd_reduction
			skill_cooldowns[skill] -= delta * (1.0 + actual_cdr)
			if skill_cooldowns[skill] < 0:
				skill_cooldowns[skill] = 0.0

	# Process active buffs/states
	if iron_fortress_timer > 0:
		iron_fortress_timer -= delta
		
	if undying_will_timer > 0:
		undying_will_timer -= delta
		
	if hit_flash_timer > 0:
		hit_flash_timer -= delta
		if hit_flash_timer <= 0:
			shader_material.set_shader_parameter("active", false)
			
	# Passive mana regeneration
	mp = clampf(mp + 5.0 * delta, 0.0, max_mp)
	
	# Update overhead bars
	if is_instance_valid(hp_bar):
		hp_bar.value = (hp / max_hp) * 100.0
	if is_instance_valid(mp_bar):
		mp_bar.value = (mp / max_mp) * 100.0

	# Handle death state
	if hp <= 0:
		play_death_flow(delta)
		return

	# Dashing (Blazing Charge)
	if is_dashing:
		velocity = dash_dir * (speed * 3.5)
		velocity.y = 0
		move_and_slide()
		global_position.y = 80
		
		# Collision check during dash for stun
		var slide_count = get_slide_collision_count()
		for i in range(slide_count):
			var collision = get_slide_collision(i)
			var collider = collision.get_collider()
			if collider.is_in_group("enemies"):
				# Stun & Knockback first hit
				if collider.has_method("take_damage"):
					var is_crit = randf() < crit_rate
					var base_dmg = attack_power * 1.4
					collider.take_damage(base_dmg, is_crit, 1.0, (collider.global_position - global_position).normalized())
					collider.apply_stun(1.0) # 1 sec stun
				is_dashing = false
				break
				
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
		queue_redraw()
		return

	# Auto-Battler Movement & Combat
	process_auto_movement(delta)
	
	# Manual Skill Activations for Eldrin (Warrior)
	if character_name == "Eldrin":
		if Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_1):
			cast_warrior_skill(1)
		elif Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_2):
			cast_warrior_skill(2)
		elif Input.is_key_pressed(KEY_R) or Input.is_key_pressed(KEY_3):
			cast_warrior_skill(3)
		elif Input.is_key_pressed(KEY_F) or Input.is_key_pressed(KEY_4):
			cast_warrior_skill(4)
		elif Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_5):
			cast_warrior_ultimate(1)
		elif Input.is_key_pressed(KEY_SHIFT) or Input.is_key_pressed(KEY_6):
			cast_warrior_ultimate(2)

	# Lock Y axis for side-scroller perspective
	velocity.y = 0
	global_position.y = 80

	# Animation framing
	update_animation(delta)
	queue_redraw()

func process_auto_movement(delta):
	if hp <= 0:
		return
		
	# Check automatic skills / heals for Lyra & Valerie
	if character_name == "Lyra": # Healer
		var weak_ally = find_weakest_party_member()
		if weak_ally and weak_ally.hp / weak_ally.max_hp < 0.60:
			# Face ally
			face_direction = (weak_ally.global_position - global_position).normalized()
			cast_healer_spell(weak_ally)
	elif character_name == "Valerie" and attack_cooldown <= 0: # Support
		cast_support_buff()
		
	if queue_slot == 0:
		# Eldrin (Frontline Tank)
		var nearest = find_nearest_enemy()
		if is_instance_valid(nearest) and nearest.hp > 0:
			# Enemy detected!
			var dist_to_enemy = abs(nearest.global_position.x - global_position.x)
			var attack_range = get_attack_range() # 35.0
			
			if dist_to_enemy > attack_range:
				# Move towards enemy (horizontal only)
				var dir = Vector2(sign(nearest.global_position.x - global_position.x), 0)
				if dir.x == 0: dir.x = 1
				velocity = dir * speed
				face_direction = dir
				anim_state = "walk"
				move_and_slide()
			else:
				# In range! Stop and attack
				velocity = Vector2.ZERO
				anim_state = "idle"
				face_direction = Vector2.RIGHT if nearest.global_position.x > global_position.x else Vector2.LEFT
				if attack_cooldown <= 0:
					target_enemy = nearest
					auto_attack_enemy()
		else:
			# No enemies, automatically walk right
			var stage = get_parent()
			var is_ended = false
			if stage and stage.get("battle_ended") != null:
				is_ended = stage.battle_ended
			
			if not is_ended:
				velocity = Vector2.RIGHT * speed
				face_direction = Vector2.RIGHT
				anim_state = "walk"
				move_and_slide()
			else:
				velocity = Vector2.ZERO
				anim_state = "idle"
	else:
		# Backline characters follow Eldrin in queue
		var eldrin = get_eldrin()
		if is_instance_valid(eldrin):
			# Target position is offset behind Eldrin horizontally
			var target_pos = eldrin.global_position - Vector2(queue_slot * 70.0, 0.0)
			var dist = global_position.distance_to(target_pos)
			
			if dist > 6.0:
				var dir = (target_pos - global_position).normalized()
				velocity = dir * speed
				face_direction = Vector2.RIGHT
				anim_state = "walk"
				move_and_slide()
			else:
				velocity = Vector2.ZERO
				anim_state = "idle"
				face_direction = Vector2.RIGHT
				
			# Auto-attack if there is an enemy in range
			if attack_cooldown <= 0:
				var nearest_enemy = find_nearest_enemy()
				if is_instance_valid(nearest_enemy) and nearest_enemy.hp > 0:
					var dist_to_enemy = global_position.distance_to(nearest_enemy.global_position)
					var attack_range = get_attack_range()
					if dist_to_enemy <= attack_range:
						target_enemy = nearest_enemy
						auto_attack_enemy()

func get_eldrin() -> CharacterBody2D:
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.character_name == "Eldrin":
			return member
	return null

func get_attack_range() -> float:
	match character_name:
		"Caelen": return 120.0 # Ranged Archer
		"Lyra": return 80.0 # Mid range cleric
		"Valerie": return 100.0
		_: return 35.0 # Eldrin / Melee Warrior

func find_nearest_enemy() -> CharacterBody2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var nearest = null
	var min_dist = 999999.0
	for enemy in enemies:
		if enemy.hp > 0:
			var d = global_position.distance_to(enemy.global_position)
			if d < min_dist:
				min_dist = d
				nearest = enemy
	return nearest

func find_weakest_party_member() -> CharacterBody2D:
	var party = get_tree().get_nodes_in_group("party")
	var weakest = null
	var min_ratio = 1.0
	for member in party:
		if member.hp > 0:
			var ratio = member.hp / member.max_hp
			if ratio < min_ratio:
				min_ratio = ratio
				weakest = member
	return weakest

func move_towards_target(target_pos: Vector2, _delta):
	# Use NavigationAgent2D if path is available
	var nav = get_node_or_null("NavAgent")
	if nav:
		nav.target_position = target_pos
		var next_path_pos = nav.get_next_path_position()
		var dir = (next_path_pos - global_position).normalized()
		velocity = dir * speed
		face_direction = dir
		anim_state = "walk"
	else:
		# Direct steering fallback
		var dir = (target_pos - global_position).normalized()
		velocity = dir * speed
		face_direction = dir
		anim_state = "walk"
	move_and_slide()

# Attack functions
func manual_attack():
	# Attack in the direction of mouse cursor
	var mouse_pos = get_global_mouse_position()
	face_direction = (mouse_pos - global_position).normalized()
	trigger_attack()

func auto_attack_enemy():
	if not is_instance_valid(target_enemy):
		return
	face_direction = (target_enemy.global_position - global_position).normalized()
	trigger_attack()

var combo_counter: int = 0
func trigger_attack():
	anim_state = "attack"
	anim_frame = 0.0
	attack_cooldown = attack_speed_delay
	
	# Play attack SFX
	AudioManager.play_sfx("Sfx_Sword_Swing.wav")
	
	if character_name == "Eldrin":
		# Eldrin 3-Combo melee attack
		combo_counter = (combo_counter + 1) % 4
		
		# Check Heavy Handed Passive (every 4th attack crit rate +25%)
		var crit_chance = crit_rate
		var is_heavy = (combo_counter == 0)
		if is_heavy:
			crit_chance += 0.25
			AudioManager.play_sfx("Spark_Passive.wav")
			
		var is_crit = randf() < crit_chance
		var base_dmg = attack_power
		
		# Melee sweep area
		var hit_count = execute_melee_strike(global_position + face_direction * 20, 24.0, base_dmg, is_crit)
		if hit_count > 0:
			AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
			if is_crit:
				AudioManager.play_sfx("Sfx_Crit_Shatter.wav")
				
	elif character_name == "Caelen":
		# Archer: shoot projectile
		var arrow_scene = load("res://scripts/projectile.gd")
		var arrow = Area2D.new()
		arrow.set_script(arrow_scene)
		arrow.global_position = global_position + face_direction * 10
		arrow.source_character = "Caelen"
		
		var is_crit = randf() < crit_rate
		arrow.damage = attack_power
		if is_crit: arrow.damage *= 1.5
		arrow.is_crit = is_crit
		arrow.velocity = face_direction * 300.0 # Speed 300
		
		get_parent().add_child(arrow)
		
	elif character_name == "Lyra":
		# Healer magic burst (or light attack)
		var is_crit = randf() < crit_rate
		execute_magic_beam(face_direction, attack_power, is_crit)
		
	elif character_name == "Valerie":
		# Chrono orb attack
		var is_crit = randf() < crit_rate
		execute_magic_beam(face_direction, attack_power, is_crit)

func execute_melee_strike(strike_pos: Vector2, radius: float, base_damage: float, is_critical: bool) -> int:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var hit_count = 0
	for enemy in enemies:
		if enemy.hp > 0 and enemy.global_position.distance_to(strike_pos) <= radius:
			enemy.take_damage(base_damage, is_critical, 0.4, face_direction)
			hit_count += 1
	return hit_count

func execute_magic_beam(dir: Vector2, base_damage: float, is_critical: bool):
	# Raycast hit check in direction
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, global_position + dir * 150.0, 4) # Mask 4 = Enemy
	var result = space_state.intersect_ray(query)
	if result:
		var enemy = result.collider
		if enemy.has_method("take_damage"):
			enemy.take_damage(base_damage, is_critical, 0.2, dir)
			AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
			if is_critical:
				AudioManager.play_sfx("Sfx_Crit_Shatter.wav")
				
	# Spawn a small magic line effect
	var beam = Line2D.new()
	beam.points = PackedVector2Array([Vector2.ZERO, dir * 150.0 if not result else to_local(result.position)])
	beam.width = 1.5
	beam.default_color = Color(0.6, 0.9, 1.0, 0.8)
	add_child(beam)
	
	var tween = create_tween()
	tween.tween_property(beam, "width", 0.0, 0.15)
	tween.chain().tween_callback(beam.queue_free)

# Skill functions
func cast_warrior_skill(idx: int):
	var skill_key = "skill" + str(idx)
	if skill_cooldowns[skill_key] > 0 or mp < skill_mana_cost[skill_key]:
		return
		
	var skill_lvl = CharacterProgression.skill_upgrades[
		"vanguard_slash" if idx == 1 else 
		"iron_fortress" if idx == 2 else 
		"provoking_shout" if idx == 3 else 
		"blazing_charge"
	]
	# Must have at least level 1 to cast
	if skill_lvl <= 0:
		print("Skill not unlocked yet!")
		return
		
	mp -= skill_mana_cost[skill_key]
	skill_cooldowns[skill_key] = skill_cooldown_max[skill_key]
	
	AudioManager.play_sfx("Sfx_Magic_Chime.wav")
	
	match idx:
		1: # Vanguard Slash
			print("Casting Vanguard Slash!")
			anim_state = "attack"
			anim_frame = 0.0
			var is_crit = randf() < crit_rate
			# 180% damage + 10% per skill level above 1
			var skill_mult = 1.8 + (skill_lvl - 1) * 0.15
			var dmg = attack_power * skill_mult
			# execute a wider melee strike in front
			execute_melee_strike(global_position + face_direction * 25, 45.0, dmg, is_crit)
			
			# VFX slash arc via VFXManager
			VFXManager.spawn_vfx("heavy_slash", global_position + face_direction * 25, get_parent())
			VFXManager.spawn_skill_vfx("vanguard_slash", global_position, get_parent())
			
		2: # Iron Fortress
			print("Casting Iron Fortress!")
			# 5 seconds duration + 0.5s per level
			iron_fortress_timer = 5.0 + (skill_lvl - 1) * 0.5
			AudioManager.play_sfx("Shield_Activate.wav")
			
			# Hex shield VFX via VFXManager
			VFXManager.spawn_skill_vfx("iron_fortress", global_position, get_parent())
			
		3: # Provoking Shout
			print("Casting Provoking Shout!")
			# AoE damage (50% attack) + Taunt for 4 seconds
			var base_dmg = attack_power * 0.5
			var taunt_duration = 4.0 + (skill_lvl - 1) * 1.0
			AudioManager.play_sfx("War_Cry.wav")
			
			var enemies = get_tree().get_nodes_in_group("enemies")
			for enemy in enemies:
				if enemy.hp > 0 and enemy.global_position.distance_to(global_position) <= 120.0:
					enemy.take_damage(base_dmg, false, 0.1, (enemy.global_position - global_position).normalized())
					enemy.apply_taunt(self, taunt_duration)
					
			# Shout ring VFX via VFXManager
			VFXManager.spawn_skill_vfx("provoking_shout", global_position, get_parent())
			
		4: # Blazing Charge
			print("Casting Blazing Charge!")
			is_dashing = true
			dash_dir = Vector2(sign(face_direction.x), 0) if face_direction.x != 0 else Vector2.RIGHT
			dash_timer = 0.25 # duration
			AudioManager.play_sfx("Dash_Fire.wav")

func cast_warrior_ultimate(idx: int):
	var skill_key = "ult" + str(idx)
	if skill_cooldowns[skill_key] > 0 or mp < skill_mana_cost[skill_key]:
		return
		
	var skill_name = "judgement_of_chronos" if idx == 1 else "aegis_renewal"
	var skill_lvl = CharacterProgression.skill_upgrades[skill_name]
	if skill_lvl <= 0:
		print("Ultimate not unlocked yet!")
		return
		
	mp -= skill_mana_cost[skill_key]
	skill_cooldowns[skill_key] = skill_cooldown_max[skill_key]
	
	match idx:
		1: # Judgement of Chronos
			print("Casting Judgement of Chronos!")
			AudioManager.play_sfx("Chronos_Bell_Explosion.wav")
			
			# Chronos beam VFX via VFXManager
			VFXManager.spawn_skill_vfx("judgement_of_chronos", global_position, get_parent())
			# Screen darken briefly
			var overlay = ColorRect.new()
			overlay.color = Color(0, 0, 0, 0.5)
			overlay.size = Vector2(320, 180)
			overlay.position = -global_position + Vector2(-160, -90)
			get_parent().add_child(overlay)
			var ot = create_tween()
			ot.tween_property(overlay, "color:a", 0.0, 1.0)
			ot.chain().tween_callback(overlay.queue_free)
			
			# Damage and freeze enemies
			var dmg = attack_power * (4.5 + (skill_lvl - 1) * 0.5)
			var enemies = get_tree().get_nodes_in_group("enemies")
			for enemy in enemies:
				if enemy.hp > 0:
					enemy.take_damage(dmg, false)
					enemy.apply_freeze(3.0 + (skill_lvl - 1) * 0.5) # Freeze all non-boss for 3 seconds
					
		2: # Aegis Renewal: Undying Will
			print("Casting Aegis Renewal!")
			AudioManager.play_sfx("Aegis_Holy_Choir.wav")
			undying_will_timer = 6.0 # 6 seconds duration
			
			# Golden dome VFX
			VFXManager.spawn_skill_vfx("aegis_renewal", global_position, get_parent())
			# Create golden dome collision area
			var dome = Area2D.new()
			dome.name = "AegisDome"
			var col = CollisionShape2D.new()
			var shape = CircleShape2D.new()
			shape.radius = 150.0
			col.shape = shape
			dome.add_child(col)
			get_parent().add_child(dome)
			dome.global_position = global_position
			
			# Periodic heal and safety check
			var tick_time = 0.0
			var dome_timer = get_tree().create_timer(6.0)
			
			var process_dome = func():
				var party = get_tree().get_nodes_in_group("party")
				for member in party:
					if member.global_position.distance_to(global_position) <= 150.0:
						member.undying_will_timer = 1.0 # Keep refreshed
						member.heal(member.max_hp * 0.05) # 5% heal per second
						
			# Run every 1 second
			for tick in range(6):
				get_tree().create_timer(tick).timeout.connect(process_dome)
				
			dome_timer.timeout.connect(dome.queue_free)

# AI Lyra heals
func cast_healer_spell(ally: CharacterBody2D):
	if skill_cooldowns["skill1"] > 0 or mp < 20.0:
		return
	mp -= 20.0
	skill_cooldowns["skill1"] = 5.0 # 5s cooldown
	
	AudioManager.play_sfx("Sfx_Magic_Chime.wav")
	ally.heal(max_hp * 0.30) # Heals 30% HP
	
	# Heal ring VFX via VFXManager
	VFXManager.spawn_vfx("heal", ally.global_position, get_parent())

# AI Valerie speed buff
func cast_support_buff():
	if skill_cooldowns["skill1"] > 0 or mp < 25.0:
		return
	mp -= 25.0
	skill_cooldowns["skill1"] = 10.0 # 10s cooldown
	
	AudioManager.play_sfx("Sfx_Magic_Chime.wav")
	
	# Apply buff to all nearby allies
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.global_position.distance_to(global_position) <= 200.0:
			# Temporary buff speed and CDR
			member.trigger_support_buff(4.0)

var support_buff_timer: float = 0.0
func trigger_support_buff(duration: float):
	support_buff_timer = duration
	# Apply buff modifiers
	speed *= 1.2
	cd_reduction += 0.20
	
	# Clock particles representation
	var label_buff = Label.new()
	label_buff.text = "SPEED UP!"
	label_buff.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ls = LabelSettings.new()
	ls.font_size = 14
	ls.font_color = Color(0.65, 0.94, 0.44) # Yellowish green
	label_buff.label_settings = ls
	label_buff.position = Vector2(-40, -70)
	add_child(label_buff)
	
	var t = create_tween()
	t.tween_property(label_buff, "position:y", -90, 0.5)
	t.tween_property(label_buff, "modulate:a", 0.0, 0.5).set_delay(0.5)
	t.chain().tween_callback(label_buff.queue_free)
	
	# Revert after duration
	var revert_timer = get_tree().create_timer(duration)
	revert_timer.timeout.connect(func():
		speed /= 1.2
		cd_reduction -= 0.20
	)

# Defensive/Health functions
func take_damage(amount: float, is_critical: bool = false, knockback_force: float = 0.0, dir: Vector2 = Vector2.ZERO):
	if hp <= 0:
		return
		
	# Mitigation formula
	var mitigated_damage = amount * (100.0 / (100.0 + defense))
	
	# Iron fortress active buff reduces damage by half
	if iron_fortress_timer > 0:
		mitigated_damage *= 0.5
		
	# Round to integer
	var final_damage = clampi(int(mitigated_damage), 1, 99999)
	
	# Undying will immunity
	if undying_will_timer > 0:
		if hp - final_damage <= 1:
			final_damage = hp - 1 # Keeps at least 1 HP
			
	hp -= final_damage
	
	# Floating text
	var text_scene = load("res://scripts/floating_text.gd")
	var text_node = Marker2D.new()
	text_node.set_script(text_scene)
	text_node.text = str(final_damage)
	text_node.color = Color(0.9, 0.9, 0.1) if is_critical else Color(0.9, 0.1, 0.1)
	text_node.is_crit = is_critical
	text_node.global_position = global_position + Vector2(0, -10)
	get_parent().add_child(text_node)
	
	# Hit flash
	if is_instance_valid(shader_material):
		shader_material.set_shader_parameter("active", true)
		hit_flash_timer = 0.1
	anim_state = "hurt"
	anim_frame = 0.0
		
	# Knockback
	if knockback_force > 0 and dir.length_squared() > 0:
		velocity = dir * (knockback_force * 300.0)
		move_and_slide()
		
	# Play hurt SFX
	AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
	
	if hp <= 0:
		hp = 0
		die()

func heal(amount: float):
	if hp <= 0:
		return
	var final_heal = clampi(int(amount), 1, 99999)
	hp = minf(hp + final_heal, max_hp)
	
	# Green floating text
	var text_scene = load("res://scripts/floating_text.gd")
	var text_node = Marker2D.new()
	text_node.set_script(text_scene)
	text_node.text = "+" + str(final_heal)
	text_node.color = Color(0.2, 0.9, 0.2)
	text_node.global_position = global_position + Vector2(0, -10)
	get_parent().add_child(text_node)

func die():
	print(character_name, " has died!")
	AudioManager.play_sfx("Requiem_of_Time.ogg")
	
	# Check if all party members are dead -> Game Over
	var party = get_tree().get_nodes_in_group("party")
	var all_dead = true
	for member in party:
		if member.hp > 0:
			all_dead = false
			break
			
	if all_dead:
		GameManager.fail_stage()

func play_death_flow(delta):
	anim_state = "death"
	velocity = Vector2.ZERO
	# Fade out
	modulate.a -= delta * 1.5
	if modulate.a <= 0:
		# If leader died but others alive, switch leader automatically!
		if is_leader:
			var party = get_tree().get_nodes_in_group("party")
			for member in party:
				if member != self and member.hp > 0:
					member.is_leader = true
					break
		queue_free()

func _draw():
	if hp <= 0:
		return
		
	# Shadow
	draw_ellipse(Vector2(0, 10.5), 30.0, 7.5, Color(0, 0, 0, 0.3))

	# Bobbing motion while walking
	var bob = 0.0
	if anim_state == "walk":
		bob = sin(anim_frame * 1.5) * 2.0

	# Draw special buff overlays
	if iron_fortress_timer > 0:
		# Blue shield highlight outline
		draw_arc(Vector2(0, bob - 2), 12.0, 0, 2 * PI, 12, Color(0.2, 0.6, 1.0, 0.6), 1.5)
	if undying_will_timer > 0:
		# Gold shield highlight outline
		draw_arc(Vector2(0, bob - 2), 14.0, 0, 2 * PI, 12, Color(1.0, 0.85, 0.0, 0.8), 2.0)

func update_animation(delta):
	# --- Data-driven animation via SpriteRegistry ---
	var reg_data = SpriteRegistry.get_hero_data(character_name)
	var fps = 8.0 if reg_data.is_empty() else reg_data.get("fps", 8.0)
	anim_frame += delta * fps
	
	var sprite = get_node_or_null("Sprite")
	if not is_instance_valid(sprite) or not sprite.texture:
		return
	
	var row = 0
	var max_frames = 6
	var loop = true
	
	if not reg_data.is_empty() and reg_data.has("anims"):
		# Registry-driven path
		var anims: Dictionary = reg_data["anims"]
		var anim_key = anim_state
		if anim_key == "hurt": anim_key = "hurt"
		if not anims.has(anim_key): anim_key = "idle"
		var anim_info = anims[anim_key]
		row = anim_info["row"]
		max_frames = anim_info["frames"]
		loop = anim_info.get("loop", true)
	else:
		# Legacy fallback
		match anim_state:
			"idle":   row = 0; max_frames = 6; loop = true
			"walk":   row = 1; max_frames = 8; loop = true
			"attack": row = 2; max_frames = 14; loop = false
			"hurt":   row = 3; max_frames = 3; loop = false
			"death":  row = 4; max_frames = 10; loop = false
			"cast":   row = 5; max_frames = 6; loop = false
	
	# Non-looping animation completion -> return to idle
	if not loop and anim_state != "death":
		if anim_frame >= float(max_frames):
			anim_state = "idle"
			anim_frame = 0.0
			
	var col = 0
	if anim_state == "death":
		col = clampi(int(anim_frame), 0, max_frames - 1)
	else:
		col = int(anim_frame) % max_frames
	
	var hframes = sprite.hframes if sprite.hframes > 0 else 14
	sprite.frame = row * hframes + col
	sprite.flip_h = (face_direction.x < 0)
