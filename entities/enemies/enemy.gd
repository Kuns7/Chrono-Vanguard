extends CharacterBody2D

# Enemy configuration
@export var enemy_type: String = "slime" # "slime", "scout", "archer", "skeleton", "imp", "orc", "queen", "necromancer", "boss_wolf", "boss_ent", "boss_malakor"

# Core stats
var hp: float = 80.0
var max_hp: float = 80.0
var attack_power: float = 12.0
var speed: float = 80.0
var gold_drop: int = 15
var exp_drop: float = 20.0

# State variables
var target_hero: CharacterBody2D = null
var attack_cooldown: float = 0.0
var attack_delay: float = 1.5 # default interval
var path_update_timer: float = 0.0

# Special enemy states/timers
var charge_timer: float = 0.0
var is_charging: bool = false
var charge_dir: Vector2 = Vector2.ZERO
var shield_timer: float = 0.0
var whirlwind_timer: float = 0.0
var miasma_timer: float = 0.0
var summon_timer: float = 8.0
var freeze_timer: float = 0.0
var stun_timer: float = 0.0
var root_cooldown: float = 4.0
var slam_cooldown: float = 6.0
var boss_action_timer: float = 0.0
var hit_stop_timer: float = 0.0

# Boss state
var is_boss: bool = false
var is_elite: bool = false
var boss_phase: int = 1

# Hit flash
var hit_flash_timer: float = 0.0
var shader_material: ShaderMaterial
var hp_bar: TextureProgressBar

# Drawing/animation variables
var anim_frame: float = 0.0
var face_direction: Vector2 = Vector2.LEFT
var original_modulate: Color = Color.WHITE
var attack_anim_timer: float = 0.0

func _ready():
	add_to_group("enemies")
	setup_type_stats()
	apply_difficulty_modifiers()
	hp = max_hp
	setup_physics_and_visuals()

func setup_type_stats():
	# --- Data-driven stats via EnemyData autoload ---
	var data = EnemyData.get_stats(enemy_type)
	
	if data.is_empty():
		# Unknown type — use slime defaults
		max_hp = 80.0
		attack_power = 12.0
		speed = 50.0
		gold_drop = 15
		exp_drop = 15.0
		attack_delay = 1.5
		return
	
	max_hp      = data["hp"]
	attack_power = data["attack"]
	speed       = data["speed"]
	gold_drop   = data["gold"]
	exp_drop    = data["exp"]
	attack_delay = data["attack_delay"]
	is_boss     = data["is_boss"]
	is_elite    = data["is_elite"]

func apply_difficulty_modifiers():
	var stats = {
		"hp": max_hp,
		"attack": attack_power,
		"gold": gold_drop,
		"exp": exp_drop,
		"attack_delay": attack_delay
	}
	var diff_stats = EnemyData.apply_difficulty(stats, GameManager.current_difficulty)
	max_hp = diff_stats["hp"]
	attack_power = diff_stats["attack"]
	gold_drop = diff_stats["gold"]
	exp_drop = diff_stats["exp"]
	attack_delay = diff_stats["attack_delay"]

func setup_physics_and_visuals():
	# Collision Layer 4: Enemy body
	collision_layer = 4
	# Mask 1: World bounds, 2: Player body, 16: Player projectiles, 4: Other enemies
	collision_mask = 1 | 2 | 4 | 16
	
	# Sprite and shader setup
	var sprite = Sprite2D.new()
	sprite.name = "Sprite"
	add_child(sprite)
	
	var shader = load("res://scripts/shaders/hit_flash.gdshader")
	shader_material = ShaderMaterial.new()
	shader_material.shader = shader
	shader_material.set_shader_parameter("active", false)
	sprite.material = shader_material

	# --- Data-driven sprite setup via SpriteRegistry ---
	var reg_data = SpriteRegistry.get_enemy_data(enemy_type)
	var tex_file: String
	var grid_w: int
	var grid_h: int
	var scale_factor: Vector2
	var tint: Color
	var y_offset: float
	
	if reg_data.is_empty():
		# Fallback defaults
		tex_file = "res://assets/sprites/slime.png"
		grid_w = 7; grid_h = 13
		scale_factor = Vector2(3.0, 3.0)
		tint = Color.WHITE; y_offset = 0.0
	else:
		tex_file = reg_data["tex_path"]
		grid_w = reg_data["hframes"]
		grid_h = reg_data["vframes"]
		scale_factor = reg_data["scale"]
		y_offset = reg_data["offset"].y
		# Apply per-type tint from EnemyData
		var edata = EnemyData.get_stats(enemy_type)
		tint = edata.get("tint", Color.WHITE)
		# Apply extra scale multiplier from EnemyData
		var scale_mult = edata.get("scale_mult", 1.0)
		scale_factor *= scale_mult

	if ResourceLoader.exists(tex_file):
		sprite.texture = load(tex_file)
		sprite.hframes = grid_w
		sprite.vframes = grid_h
		sprite.frame = 0
		sprite.scale = scale_factor  # SpriteRegistry already includes the correct final scale
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.modulate = tint
		sprite.offset = Vector2(0, y_offset)
	
	# Overhead HP Bar for Elites/Bosses/All
	var hp_bar_height = -105.0
	if is_boss: hp_bar_height = -225.0
	elif is_elite: hp_bar_height = -150.0
	
	hp_bar = TextureProgressBar.new()
	hp_bar.name = "HPBar"
	hp_bar.value = 100
	hp_bar.min_value = 0
	hp_bar.max_value = 100
	hp_bar.nine_patch_stretch = true
	hp_bar.custom_minimum_size = Vector2(160 if is_boss else 80, 12 if is_boss else 8)
	hp_bar.position = Vector2(-80 if is_boss else -40, hp_bar_height)
	hp_bar.fill_mode = TextureProgressBar.FILL_LEFT_TO_RIGHT
	hp_bar.texture_under = create_solid_color_texture(Color(0.2, 0.1, 0.1), 160, 12)
	hp_bar.texture_progress = create_solid_color_texture(Color(0.8, 0.1, 0.1) if not is_boss else Color(0.9, 0.5, 0.1), 160, 12)
	add_child(hp_bar)
	
	# Navigation Agent
	var nav = NavigationAgent2D.new()
	nav.name = "NavAgent"
	nav.avoidance_enabled = false
	nav.path_desired_distance = 15.0
	nav.target_desired_distance = 15.0
	add_child(nav)
	
	# Main Collision Shape for body
	var main_col = CollisionShape2D.new()
	main_col.name = "BodyCollision"
	var shape = CircleShape2D.new()
	# Scale collision size proportionally based on scale_factor (default scale 3.0 has radius 12.0)
	shape.radius = 12.0 * (scale_factor.x / 3.0)
	main_col.shape = shape
	add_child(main_col)

func create_solid_color_texture(color: Color, w: int, h: int) -> ImageTexture:
	var img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)

func _physics_process(delta):
	# Update animation frames
	anim_frame += delta * 6.0
	update_sprite_animation(delta)

	# Decrement timers
	if hit_stop_timer > 0:
		hit_stop_timer -= delta
		return
		
	if attack_cooldown > 0:
		attack_cooldown -= delta
		
	if attack_anim_timer > 0:
		attack_anim_timer -= delta
		
	if hit_flash_timer > 0:
		hit_flash_timer -= delta
		if hit_flash_timer <= 0:
			shader_material.set_shader_parameter("active", false)
			
	if freeze_timer > 0:
		freeze_timer -= delta
		velocity = Vector2.ZERO
		return
		
	if stun_timer > 0:
		stun_timer -= delta
		velocity = Vector2.ZERO
		return
		
	# Hard Mode Passive Regeneration (2% max HP per second)
	if GameManager.current_difficulty == "Hard" and hp > 0:
		hp = minf(hp + (max_hp * 0.02) * delta, max_hp)
		
	# Update hp bar
	if is_instance_valid(hp_bar):
		hp_bar.value = (hp / max_hp) * 100.0
		
	if hp <= 0:
		play_death_flow(delta)
		return

	# Handle specific AI states
	if is_charging:
		# Rebel Scout Dash Slash
		velocity = charge_dir * 300.0
		move_and_slide()
		charge_timer -= delta
		if charge_timer <= 0:
			is_charging = false
			attack_cooldown = attack_delay
		check_melee_collisions(attack_power, 15.0)
		return
		
	# Decrement specific shields/actions
	if shield_timer > 0: shield_timer -= delta
	if whirlwind_timer > 0:
		whirlwind_timer -= delta
		execute_whirlwind_tick(delta)
	if miasma_timer > 0: miasma_timer -= delta
	if summon_timer > 0: summon_timer -= delta
	
	# Find target hero based on aggro
	target_hero = find_target_by_aggro()
	
	if is_instance_valid(target_hero):
		face_direction = (target_hero.global_position - global_position).normalized()
		
		# AI loops per type
		if speed > 0:
			var attack_range = get_attack_range()
			var dist = global_position.distance_to(target_hero.global_position)
			
			if dist > attack_range:
				move_towards(target_hero.global_position)
			else:
				# In range, execute attack
				velocity = Vector2.ZERO
				move_and_slide()
				if attack_cooldown <= 0:
					execute_attack()
		else:
			# Stationary (spore queen, corrupted ent boss)
			if attack_cooldown <= 0:
				execute_attack()
	else:
		velocity = Vector2.ZERO
		move_and_slide()
		
	# Lock Y axis for side-scroller perspective
	velocity.y = 0
	global_position.y = 80

	queue_redraw()

func find_target_by_aggro() -> CharacterBody2D:
	var party = get_tree().get_nodes_in_group("party")
	var selected = null
	var max_aggro_score = -9999.0
	
	for member in party:
		if member.hp > 0:
			var base_score = 1000.0 - global_position.distance_to(member.global_position)
			
			# Aggro modifier additions
			var aggro_mod = 0.0
			if member.character_name == "Eldrin":
				aggro_mod += 50.0 # constant taunt aura
				
			# If taunted by someone
			if taunted_by == member:
				aggro_mod += 1000.0
				
			var total_score = base_score + aggro_mod
			
			# Hard mode focuses on fragile targets (Healer, DPS)
			if GameManager.current_difficulty == "Hard" and (member.character_name == "Lyra" or member.character_name == "Caelen"):
				total_score += 150.0
				
			if total_score > max_aggro_score:
				max_aggro_score = total_score
				selected = member
	return selected

func get_attack_range() -> float:
	match enemy_type:
		"archer": return 150.0
		"imp": return 130.0
		"necromancer": return 160.0
		"boss_wolf": return 80.0
		"boss_ent": return 250.0
		"boss_malakor": return 100.0
		_: return 30.0 # slime, scout, skeleton, orc

func move_towards(pos: Vector2):
	# Archer/Imp keep distance behavior
	if enemy_type == "archer" or enemy_type == "imp":
		var dist = abs(pos.x - global_position.x)
		if dist < 80.0:
			# Too close, back away!
			var dir = Vector2(sign(global_position.x - pos.x), 0)
			if dir.x == 0: dir.x = 1
			velocity = dir * speed
			move_and_slide()
			return
			
	# Normal horizontal pursuit (no navigation grid needed)
	var dir = Vector2(sign(pos.x - global_position.x), 0)
	if dir.x == 0: dir.x = -1
	velocity = dir * speed
	move_and_slide()

# AI Attack execution
func execute_attack():
	attack_cooldown = attack_delay
	attack_anim_timer = 0.4
	
	match enemy_type:
		"slime":
			# Bouncy Slap leap
			var t = create_tween()
			var jump_pos = global_position + face_direction * 25.0
			t.tween_property(self, "global_position", jump_pos, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			t.chain().tween_callback(func():
				check_melee_collisions(attack_power, 20.0)
			)
			AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			
		"scout":
			# Charge up before dash
			is_charging = true
			charge_timer = 0.4 # dash duration
			charge_dir = face_direction
			AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			
		"archer":
			# Shoot thorn needle
			spawn_projectile(Color.GREEN)
			
		"skeleton":
			# Melee strike
			check_melee_collisions(attack_power, 25.0)
			AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			# Randomly activate Shield Block 30% chance
			if randf() < 0.30:
				shield_timer = 1.0
				
		"imp":
			# Shoot Curse Ball
			spawn_projectile(Color(0.5, 0.1, 0.6), "curse")
			
		"orc":
			# elite orc: Frenzy Whirlwind 40% chance, else heavy swing
			if randf() < 0.40 and whirlwind_timer <= 0:
				whirlwind_timer = 3.0 # Whirlwind active
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			else:
				check_melee_collisions(attack_power, 40.0)
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")
				
		"queen":
			# Miasma Cloud
			trigger_miasma_cloud()
			
		"necromancer":
			# Summon skeletons if count is low
			if summon_timer <= 0:
				var skeletons = get_tree().get_nodes_in_group("enemies")
				var sk_count = 0
				for s in skeletons:
					if s.enemy_type == "skeleton": sk_count += 1
				if sk_count < 5:
					raise_dead()
					summon_timer = 8.0
					
		"boss_wolf":
			# Phase check
			if hp / max_hp < 0.50 and boss_phase == 1:
				boss_phase = 2
				attack_delay *= 0.60 # speed up attacks by 40%
				execute_alpha_howl()
				return
				
			# 30% chance sonic shred, 30% alpha howl, 40% claw
			var rng = randf()
			if rng < 0.30:
				execute_sonic_shred()
			elif rng < 0.60:
				execute_alpha_howl()
			else:
				check_melee_collisions(attack_power, 50.0)
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")
				
		"boss_ent":
			# Stationary tree boss
			# Alternate between Root and Slam
			var rng = randf()
			if rng < 0.50:
				execute_root_entanglement()
			else:
				execute_timber_slam()
				
		"zombie":
			# Slow shambling grab attack
			check_melee_collisions(attack_power, 28.0)
			AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
			VFXManager.spawn_vfx("dark_energy", global_position + face_direction * 14, get_parent())
			
		"goblin":
			# Fast dagger rush
			is_charging = true
			charge_timer = 0.3
			charge_dir = face_direction
			AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			VFXManager.spawn_vfx("slash", global_position + face_direction * 11, get_parent())
			
		"ogre":
			# Massive club slam — AoE knockback
			var rng = randf()
			if rng < 0.40 and slam_cooldown <= 0:
				# Ground slam
				slam_cooldown = 6.0
				AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
				VFXManager.spawn_vfx("heavy_slash", global_position, get_parent())
				check_melee_collisions(attack_power * 1.5, 55.0)
			else:
				check_melee_collisions(attack_power, 40.0)
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			
		"lich":
			# Floating mage — dark projectile or summon
			if summon_timer <= 0:
				raise_dead()
				summon_timer = 10.0
				VFXManager.spawn_vfx("dark_energy", global_position, get_parent())
			else:
				spawn_projectile(Color(0.4, 0.1, 0.7), "curse")
				VFXManager.spawn_vfx("arcane_burst", global_position, get_parent())
			
		"dullahan":
			# Boss: headless knight — charge or heavy slash
			if hp / max_hp < 0.50 and boss_phase == 1:
				boss_phase = 2
				attack_delay *= 0.70
				VFXManager.spawn_vfx("dark_energy", global_position, get_parent())
				return
			var rng = randf()
			if rng < 0.35:
				# Charge dash across screen
				execute_sonic_shred()
			elif rng < 0.65:
				# AoE spectral slam
				check_melee_collisions(attack_power * 1.3, 60.0)
				VFXManager.spawn_vfx("heavy_slash", global_position, get_parent())
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			else:
				# Head throw — ranged
				spawn_projectile(Color(0.1, 0.8, 0.2))
				VFXManager.spawn_vfx("arcane_burst", global_position, get_parent())
				
		"slime_king":
			# Boss: royal slime — jump slam or summon slimes
			if hp / max_hp < 0.50 and boss_phase == 1:
				boss_phase = 2
				attack_delay *= 0.75
				# Summon 4 slimes on phase 2
				for i in range(4):
					var slime_spawn = CharacterBody2D.new()
					slime_spawn.set_script(load("res://entities/enemies/enemy.gd"))
					slime_spawn.enemy_type = "slime"
					slime_spawn.global_position = global_position + Vector2(randf_range(-80, 80), randf_range(-60, 60))
					get_parent().add_child(slime_spawn)
				return
			var rng = randf()
			if rng < 0.40:
				# Jump slam
				var t = create_tween()
				if is_instance_valid(target_hero):
					var jump_pos = target_hero.global_position
					t.tween_property(self, "global_position", jump_pos, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
					t.chain().tween_callback(func():
						check_melee_collisions(attack_power * 1.4, 55.0)
						VFXManager.spawn_vfx("heavy_slash", global_position, get_parent())
						AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
					)
			elif rng < 0.70:
				# Summon minion slime
				var slime_spawn = CharacterBody2D.new()
				slime_spawn.set_script(load("res://entities/enemies/enemy.gd"))
				slime_spawn.enemy_type = "slime"
				slime_spawn.global_position = global_position + Vector2(randf_range(-50, 50), randf_range(-40, 40))
				get_parent().add_child(slime_spawn)
				VFXManager.spawn_vfx("poison_cloud", global_position, get_parent())
			else:
				check_melee_collisions(attack_power, 50.0)
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")
			
		"boss_malakor":
			# Shadow Vanguard
			# 40% Vortex Temporal Rifting, 30% Chrono Prison, 30% Zweihander sweep
			var rng = randf()
			if rng < 0.40:
				execute_temporal_rifting()
			elif rng < 0.70:
				execute_chrono_prison()
			else:
				check_melee_collisions(attack_power, 65.0)
				AudioManager.play_sfx("Sfx_Sword_Swing.wav")

func check_melee_collisions(dmg: float, radius: float):
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.hp > 0 and member.global_position.distance_to(global_position) <= radius:
			var is_crit = (GameManager.current_difficulty == "Hard" and randf() < 0.15)
			var final_dmg = dmg
			if is_crit: final_dmg *= 1.5
			member.take_damage(final_dmg, is_crit)
			# Apply damage aggro shifts in target calculation

func spawn_projectile(col: Color, proj_type: String = "damage"):
	var arrow_scene = load("res://scripts/projectile.gd")
	var proj = Area2D.new()
	proj.set_script(arrow_scene)
	proj.global_position = global_position + face_direction * 15
	proj.source_character = "enemy"
	
	# Layer 32 (Enemy Projectile Hitbox)
	proj.collision_layer = 32
	# Mask 2 (Player body)
	proj.collision_mask = 2
	
	proj.damage = attack_power
	var is_crit = (GameManager.current_difficulty == "Hard" and randf() < 0.15)
	if is_crit: proj.damage *= 1.5
	proj.is_crit = is_crit
	proj.velocity = face_direction * 220.0
	
	if proj_type == "curse":
		# Customize projectile behavior to apply slow
		proj.body_entered.disconnect(proj._on_body_entered)
		proj.body_entered.connect(func(body):
			if body.has_method("take_damage"):
				body.take_damage(proj.damage, proj.is_crit)
				body.trigger_support_buff(-0.30) # slow by 30% (reuses speedup with negative)
				proj.queue_free()
		)
		
	get_parent().add_child(proj)

func execute_whirlwind_tick(delta):
	# Spin area damage every 0.5s
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.hp > 0 and member.global_position.distance_to(global_position) <= 60.0:
			member.take_damage(attack_power * 0.3 * delta, false) # tick damage

func trigger_miasma_cloud():
	miasma_timer = 2.0
	var cloud = Area2D.new()
	cloud.name = "MiasmaCloud"
	var col = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 80.0
	col.shape = shape
	cloud.add_child(col)
	
	# Draw cloud circles
	var cloud_visual = Line2D.new()
	var points = []
	for i in range(25):
		var a = i * PI / 12.0
		points.append(Vector2(cos(a), sin(a)) * 80.0)
	cloud_visual.points = PackedVector2Array(points)
	cloud_visual.width = 3.0
	cloud_visual.default_color = Color(0.5, 0.05, 0.6, 0.4)
	cloud.add_child(cloud_visual)
	
	get_parent().add_child(cloud)
	cloud.global_position = global_position
	
	# Periodic ticks
	var ticks = 3
	var deal_poison = func():
		var party = get_tree().get_nodes_in_group("party")
		for member in party:
			if member.hp > 0 and member.global_position.distance_to(cloud.global_position) <= 80.0:
				member.take_damage(15.0, false)
				
	for i in range(ticks):
		get_tree().create_timer(i * 1.0).timeout.connect(deal_poison)
		
	get_tree().create_timer(3.0).timeout.connect(cloud.queue_free)

func raise_dead():
	print("Necromancer casts Raise Dead!")
	for i in range(2):
		var spawn_offset = Vector2(randf_range(-40, 40), randf_range(-40, 40))
		var sk = duplicate()
		sk.enemy_type = "skeleton"
		sk.global_position = global_position + spawn_offset
		get_parent().add_child(sk)
		
		# Summon spawn dust effect
		var dust = Line2D.new()
		dust.points = PackedVector2Array([Vector2.ZERO, Vector2.UP * 10])
		dust.default_color = Color.DARK_GRAY
		sk.add_child(dust)
		var t = create_tween()
		t.tween_property(dust, "modulate:a", 0.0, 0.5)
		t.chain().tween_callback(dust.queue_free)

# Boss 1 actions
func execute_alpha_howl():
	print("Boss Wolf casts Alpha Howl!")
	AudioManager.play_sfx("War_Cry.wav")
	
	# Buff other enemies attack
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if enemy != self and enemy.hp > 0:
			enemy.attack_power *= 1.20 # +20%
			enemy.modulate = Color(1.2, 0.8, 0.8) # red tint
			
	# Spawn 3 Wolf Minions (on the ground Y = 80)
	for i in range(3):
		var wolf = CharacterBody2D.new()
		wolf.set_script(load("res://entities/enemies/enemy.gd"))
		wolf.enemy_type = "wolf_minion"
		wolf.global_position = Vector2(global_position.x + randf_range(-80, 80), 80)
		get_parent().add_child(wolf)

func execute_sonic_shred():
	print("Boss Wolf casts Sonic Shred!")
	# Dash across screen from current pos to opposite side
	var right_dest = Vector2(300, global_position.y) if global_position.x < 160 else Vector2(20, global_position.y)
	var t = create_tween()
	t.tween_property(self, "global_position", right_dest, 0.6).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.parallel().tween_callback(func():
		check_melee_collisions(attack_power * 1.3, 40.0)
	)

# Boss 2 actions
func execute_root_entanglement():
	print("Boss Ent casts Root Entanglement!")
	# Target 2 random heroes and root them
	var party = get_tree().get_nodes_in_group("party")
	var candidates = []
	for member in party:
		if member.hp > 0:
			candidates.append(member)
			
	candidates.shuffle()
	var targets = candidates.slice(0, 2)
	for member in targets:
		member.trigger_support_buff(-0.99) # 99% slow -> root
		# visual vine box
		var vine = Polygon2D.new()
		vine.polygon = PackedVector2Array([Vector2(-8,-2), Vector2(8,-2), Vector2(6,6), Vector2(-6,6)])
		vine.color = Color(0.3, 0.5, 0.1, 0.7)
		member.add_child(vine)
		
		# Revert after 2 seconds
		var rt = get_tree().create_timer(2.0)
		rt.timeout.connect(func():
			member.trigger_support_buff(0.0) # Reset slow/root
			vine.queue_free()
		)

func execute_timber_slam():
	print("Boss Ent casts Timber Slam!")
	if not is_instance_valid(target_hero): return
	var target_pos = target_hero.global_position
	
	# Spawn warning circle
	var warn = Line2D.new()
	var points = []
	for i in range(25):
		var a = i * PI / 12.0
		points.append(Vector2(cos(a), sin(a)) * 50.0)
	warn.points = PackedVector2Array(points)
	warn.width = 2.0
	warn.default_color = Color(1.0, 0.1, 0.1, 0.6)
	get_parent().add_child(warn)
	warn.global_position = target_pos
	
	# Slam after 1.5 seconds
	var st = get_tree().create_timer(1.5)
	st.timeout.connect(func():
		AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
		var party = get_tree().get_nodes_in_group("party")
		for member in party:
			if member.hp > 0 and member.global_position.distance_to(target_pos) <= 50.0:
				member.take_damage(attack_power * 1.5, false, 0.5, (member.global_position - target_pos).normalized())
		warn.queue_free()
	)

# Boss 3 actions
func execute_temporal_rifting():
	print("Boss Malakor casts Temporal Rifting!")
	# Pull all party members to his position (Vortex)
	var party = get_tree().get_nodes_in_group("party")
	for member in party:
		if member.hp > 0:
			var t = create_tween()
			t.tween_property(member, "global_position", global_position + (member.global_position - global_position).normalized() * 15.0, 0.3)
			
	# Heavy spin slash after pull
	var st = get_tree().create_timer(0.4)
	st.timeout.connect(func():
		check_melee_collisions(attack_power * 1.2, 50.0)
		AudioManager.play_sfx("Sfx_Sword_Swing.wav")
	)

func execute_chrono_prison():
	print("Boss Malakor casts Chrono Prison!")
	# Random hero targets
	var party = get_tree().get_nodes_in_group("party")
	var alive = []
	for m in party:
		if m.hp > 0: alive.append(m)
	if alive.is_empty(): return
	var target = alive.pick_random()
	
	# Block target completely
	target.process_mode = Node.PROCESS_MODE_DISABLED
	target.modulate = Color(0.4, 0.4, 0.8, 0.6) # frozen shadow color
	
	var pt = get_tree().create_timer(4.0)
	pt.timeout.connect(func():
		if is_instance_valid(target):
			target.process_mode = Node.PROCESS_MODE_INHERIT
			target.modulate = Color.WHITE
	)

# Defensive/Health functions
var taunted_by: CharacterBody2D = null
var taunt_timer: float = 0.0

func apply_taunt(hero: CharacterBody2D, duration: float):
	taunted_by = hero
	taunt_timer = duration
	get_tree().create_timer(duration).timeout.connect(func():
		if taunted_by == hero:
			taunted_by = null
	)

func apply_freeze(duration: float):
	if is_boss: return # Bosses immune to freeze
	freeze_timer = duration

func apply_stun(duration: float):
	stun_timer = duration

func take_damage(amount: float, is_critical: bool = false, knockback_force: float = 0.0, dir: Vector2 = Vector2.ZERO):
	if hp <= 0:
		return
		
	# Shield block reduces damage by 50%
	var final_damage = amount
	if shield_timer > 0:
		final_damage *= 0.5
		
	hp -= final_damage
	
	# Register hit for combo and stage score
	var current_scene = get_tree().current_scene
	if current_scene and current_scene.has_method("register_hit"):
		current_scene.register_hit(final_damage)
	
	# Spawn Floating Combat Text
	var text_scene = load("res://scripts/floating_text.gd")
	var text_node = Marker2D.new()
	text_node.set_script(text_scene)
	text_node.text = str(clampi(int(final_damage), 1, 99999))
	text_node.color = Color(1.0, 0.8, 0.1) if is_critical else Color.WHITE
	text_node.is_crit = is_critical
	text_node.global_position = global_position + Vector2(0, -10)
	get_parent().add_child(text_node)
	
	# Hit flash
	if is_instance_valid(shader_material):
		shader_material.set_shader_parameter("active", true)
		hit_flash_timer = 0.1
		
	# Screen freeze (Hit Stop)
	hit_stop_timer = 0.05
	
	# Knockback (ignore for Orc and stationary bosses)
	if knockback_force > 0 and dir.length_squared() > 0 and enemy_type != "orc" and speed > 0:
		# Apply horizontal push
		var push_dir = Vector2(sign(dir.x), 0) if dir.x != 0 else Vector2.LEFT
		velocity = push_dir * (knockback_force * 200.0)
		move_and_slide()
		
	if hp <= 0:
		hp = 0
		die()

func die():
	print("Enemy died: ", enemy_type)
	AudioManager.play_sfx("Sfx_Impact_Flesh.wav")
	
	# --- Spawn death VFX via VFXManager ---
	var death_vfx_key = EnemyData.get_stat(enemy_type, "death_vfx", "death_burst")
	VFXManager.spawn_death_vfx(enemy_type, global_position, get_parent())
	if death_vfx_key != "death_burst":
		VFXManager.spawn_vfx(death_vfx_key, global_position, get_parent())
	
	# Spawn Exp Orbs and Gold drops
	spawn_exp_drops()
	
	# Spawn materials drop based on odds
	check_materials_drop()
	
	# Register kill to GameManager
	GameManager.add_kills(1)
	
	queue_free()

func spawn_exp_drops():
	# Spawn multiple exp orbs that fly to the nearest hero
	var orb_count = clampi(int(exp_drop / 10), 1, 5)
	var exp_per_orb = exp_drop / orb_count
	
	for i in range(orb_count):
		var orb = Line2D.new()
		orb.name = "ExpOrb"
		orb.points = PackedVector2Array([Vector2.ZERO, Vector2.RIGHT * 3])
		orb.width = 2.0
		orb.default_color = Color(0.65, 0.94, 0.44) # Yellowish green glow
		get_parent().add_child(orb)
		orb.global_position = global_position + Vector2(randf_range(-15, 15), randf_range(-15, 15))
		
		# Script logic for lerping exp orb to leader
		var script = load("res://scripts/exp_orb_logic.gd")
		if script:
			orb.set_script(script)
			orb.exp_amount = exp_per_orb
			orb.gold_amount = int(gold_drop / orb_count)
			
	# Small particle explosion
	var dust = Line2D.new()
	dust.points = PackedVector2Array([Vector2.ZERO, Vector2.DOWN * 5])
	dust.default_color = Color.GRAY
	get_parent().add_child(dust)
	dust.global_position = global_position
	var t = create_tween()
	t.tween_property(dust, "scale", Vector2(3.0, 3.0), 0.3)
	t.parallel().tween_property(dust, "modulate:a", 0.0, 0.3)
	t.chain().tween_callback(dust.queue_free)

func check_materials_drop():
	# Rusty iron ingot, elven wood, mithril depending on stage
	var stage = GameManager.current_stage_index
	var chance = 0.35
	if GameManager.current_difficulty == "Hard": chance = 0.50
	
	if randf() < chance:
		var mat_name = "rusty_iron"
		if stage == 2: mat_name = "elven_wood"
		elif stage == 3: mat_name = "mithril"
		
		InventoryManager.materials[mat_name] += 1
		print("Dropped material: ", mat_name, ", Total: ", InventoryManager.materials[mat_name])

func play_death_flow(delta):
	velocity = Vector2.ZERO
	modulate.a -= delta * 2.0
	if modulate.a <= 0:
		queue_free()

func _draw():
	if hp <= 0:
		return
		
	# Draw shadow
	var draw_radius = 8.0
	var sprite = get_node_or_null("Sprite")
	if sprite:
		draw_radius = 8.0 * sprite.scale.x
		
	draw_ellipse(Vector2(0, draw_radius + 1.0), draw_radius, draw_radius * 0.25, Color(0, 0, 0, 0.25))
	
	var bob = sin(anim_frame * 1.5) * 1.5
	
	# Block indicator for skeleton
	if enemy_type == "skeleton" and shield_timer > 0:
		draw_arc(Vector2(0, bob), 10.0, 0, 2*PI, 8, Color.YELLOW, 1.0)

func update_sprite_animation(_delta):
	var sprite = get_node_or_null("Sprite")
	if not is_instance_valid(sprite) or not sprite.texture:
		return
		
	var anim_state = "idle"
	if hp <= 0:
		anim_state = "death"
	elif hit_flash_timer > 0:
		anim_state = "hurt"
	elif attack_anim_timer > 0:
		anim_state = "attack"
	elif velocity.length_squared() > 1.0:
		anim_state = "walk"
		
	# --- Data-driven via SpriteRegistry ---
	var reg_data = SpriteRegistry.get_enemy_data(enemy_type)
	var row = 0
	var max_frames = sprite.hframes
	
	if not reg_data.is_empty() and reg_data.has("anims"):
		var anims: Dictionary = reg_data["anims"]
		var anim_key = anim_state
		if not anims.has(anim_key): anim_key = "idle"
		var anim_info = anims[anim_key]
		row = anim_info["row"]
		max_frames = anim_info["frames"]
	else:
		# Legacy 13-row fallback
		var flip = false
		var is_side = abs(face_direction.x) > abs(face_direction.y)
		if is_side:
			flip = face_direction.x < 0
		
		if sprite.vframes == 6:
			match anim_state:
				"idle":   row = 0
				"walk":   row = 1
				"attack": row = 2
				"hurt":   row = 3
				"death":  row = 4
			sprite.flip_h = (face_direction.x < 0)
		else:
			match anim_state:
				"idle":   row = 0
				"walk":   row = 3
				"attack": row = 6
				"hurt":   row = 9
				"death":  row = 12
			sprite.flip_h = flip
	
	var col = 0
	if anim_state == "death":
		col = clampi(int(anim_frame), 0, max_frames - 1)
	else:
		col = int(anim_frame) % max(max_frames, 1)
	
	var hframes = sprite.hframes if sprite.hframes > 0 else 7
	sprite.frame = row * hframes + col
	sprite.flip_h = (face_direction.x < 0)
