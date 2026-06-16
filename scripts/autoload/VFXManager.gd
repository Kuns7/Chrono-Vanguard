## VFXManager.gd — Autoload Singleton
## Centralized procedural VFX system with object pooling.
## Spawns visual effects for attacks, skills, heals, and death events.
## All VFX are procedural (no external textures required).
##
## Usage (from anywhere in the game):
##   VFXManager.spawn_vfx("slash", global_pos, parent_node)
##   VFXManager.spawn_vfx("heal",  global_pos, parent_node)
##   VFXManager.spawn_death_vfx(enemy_type, global_pos, parent_node)
##
extends Node

# ============================================================
# POOL SETTINGS
# ============================================================
const MAX_POOL_SIZE: int = 40
var _vfx_pool: Array = []

# Convert r/g/b/a float dict to Color object
func _get_color(data: Dictionary) -> Color:
	return Color(
		data.get("r", 1.0),
		data.get("g", 1.0),
		data.get("b", 1.0),
		data.get("a", 1.0)
	)

# ============================================================
# SPAWN HELPERS
# ============================================================

func spawn_vfx(vfx_name: String, world_pos: Vector2, parent: Node) -> void:
	if not is_instance_valid(parent):
		return
	var vfx_data = SpriteRegistry.get_vfx_data(vfx_name)
	if vfx_data.is_empty():
		return

	match vfx_name:
		"slash", "heavy_slash":
			_spawn_slash_arc(vfx_data, world_pos, parent)
		"crit_hit":
			_spawn_starburst(vfx_data, world_pos, parent)
		"heal":
			_spawn_heal_ring(vfx_data, world_pos, parent)
		"holy_aura":
			_spawn_holy_pillar(vfx_data, world_pos, parent)
		"shield_barrier":
			_spawn_hex_shield(vfx_data, world_pos, parent)
		"poison_cloud", "curse":
			_spawn_aoe_cloud(vfx_data, world_pos, parent)
		"fireball", "ice_spike", "lightning", "arcane_burst", "dark_energy":
			_spawn_magic_burst(vfx_data, world_pos, parent)
		_:
			_spawn_generic_ring(vfx_data, world_pos, parent)

func spawn_death_vfx(enemy_type: String, world_pos: Vector2, parent: Node) -> void:
	if not is_instance_valid(parent):
		return

	var is_boss = enemy_type.begins_with("boss_") or enemy_type in ["dullahan", "slime_king"]
	var vfx_data = SpriteRegistry.get_vfx_data("boss_death" if is_boss else "death_burst")

	# Expand ring
	_spawn_death_explosion(vfx_data, world_pos, parent, is_boss)

	# Spawn floating particles
	_spawn_death_particles(world_pos, parent, is_boss)

func spawn_skill_vfx(skill_name: String, world_pos: Vector2, parent: Node) -> void:
	match skill_name:
		"vanguard_slash":
			spawn_vfx("slash", world_pos, parent)
			spawn_vfx("heavy_slash", world_pos + Vector2(5, 0), parent)
		"iron_fortress":
			spawn_vfx("shield_barrier", world_pos, parent)
		"provoking_shout":
			_spawn_shout_ring(world_pos, parent)
		"blazing_charge":
			_spawn_dash_trail(world_pos, parent)
		"heal", "aegis_renewal":
			spawn_vfx("heal", world_pos, parent)
			spawn_vfx("holy_aura", world_pos, parent)
		"judgement_of_chronos":
			_spawn_chronos_beam(world_pos, parent)
		_:
			spawn_vfx("arcane_burst", world_pos, parent)

func spawn_attack_impact(crit: bool, world_pos: Vector2, parent: Node) -> void:
	if crit:
		spawn_vfx("crit_hit", world_pos, parent)
	else:
		spawn_vfx("slash", world_pos, parent)

# ============================================================
# PROCEDURAL VFX PRIMITIVES
# ============================================================

func _spawn_slash_arc(data: Dictionary, pos: Vector2, parent: Node) -> void:
	var slash = Line2D.new()
	var pts: Array = []
	for i in range(-6, 7):
		var angle = i * 0.18
		pts.append(Vector2(cos(angle + PI * 0.5), sin(angle + PI * 0.5)) * data["radius"])
	slash.points = PackedVector2Array(pts)
	slash.width = 3.0
	slash.default_color = _get_color(data)
	slash.begin_cap_mode = Line2D.LINE_CAP_ROUND
	slash.end_cap_mode = Line2D.LINE_CAP_ROUND
	parent.add_child(slash)
	slash.global_position = pos

	var t = slash.create_tween()
	t.set_parallel(true)
	t.tween_property(slash, "width", 0.0, data["duration"])
	t.tween_property(slash, "modulate:a", 0.0, data["duration"])
	t.chain().tween_callback(slash.queue_free)

func _spawn_starburst(data: Dictionary, pos: Vector2, parent: Node) -> void:
	# 8-point starburst for critical hits
	for i in range(8):
		var ray = Line2D.new()
		var angle = i * PI / 4.0
		ray.points = PackedVector2Array([
			Vector2(cos(angle) * 3, sin(angle) * 3),
			Vector2(cos(angle) * data["radius"], sin(angle) * data["radius"])
		])
		ray.width = 2.0
		ray.default_color = _get_color(data)
		parent.add_child(ray)
		ray.global_position = pos

		var t = ray.create_tween()
		t.set_parallel(true)
		t.tween_property(ray, "scale", Vector2(1.5, 1.5), data["duration"])
		t.tween_property(ray, "modulate:a", 0.0, data["duration"])
		t.chain().tween_callback(ray.queue_free)

func _spawn_heal_ring(data: Dictionary, pos: Vector2, parent: Node) -> void:
	var ring = Line2D.new()
	var pts: Array = []
	for i in range(25):
		var a = i * (2 * PI / 24.0)
		pts.append(Vector2(cos(a), sin(a)) * data["radius"])
	pts.append(pts[0])  # close ring
	ring.points = PackedVector2Array(pts)
	ring.width = 2.5
	ring.default_color = _get_color(data)
	parent.add_child(ring)
	ring.global_position = pos

	var t = ring.create_tween()
	t.set_parallel(true)
	t.tween_property(ring, "scale", Vector2(2.5, 2.5), data["duration"] * 1.5)
	t.tween_property(ring, "modulate:a", 0.0, data["duration"] * 1.5)
	t.chain().tween_callback(ring.queue_free)

	# Plus small cross rising label
	var plus_lbl = Label.new()
	plus_lbl.text = "+"
	plus_lbl.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3))
	plus_lbl.add_theme_font_size_override("font_size", 20)
	parent.add_child(plus_lbl)
	plus_lbl.global_position = pos + Vector2(-5, -8)

	var lt = plus_lbl.create_tween()
	lt.tween_property(plus_lbl, "position:y", plus_lbl.position.y - 20, 0.5)
	lt.parallel().tween_property(plus_lbl, "modulate:a", 0.0, 0.5)
	lt.chain().tween_callback(plus_lbl.queue_free)

func _spawn_holy_pillar(data: Dictionary, pos: Vector2, parent: Node) -> void:
	var pillar = Line2D.new()
	pillar.points = PackedVector2Array([Vector2(0, -80), Vector2(0, 0)])
	pillar.width = 8.0
	pillar.default_color = _get_color(data)
	parent.add_child(pillar)
	pillar.global_position = pos

	var t = pillar.create_tween()
	t.set_parallel(true)
	t.tween_property(pillar, "width", 0.0, data["duration"] * 2.0)
	t.tween_property(pillar, "modulate:a", 0.0, data["duration"] * 2.0)
	t.chain().tween_callback(pillar.queue_free)

func _spawn_hex_shield(data: Dictionary, pos: Vector2, parent: Node) -> void:
	var shield = Polygon2D.new()
	var pts: Array = []
	for i in range(6):
		var a = i * PI / 3.0
		pts.append(Vector2(cos(a), sin(a)) * data["radius"])
	shield.polygon = PackedVector2Array(pts)
	shield.color = _get_color(data)
	parent.add_child(shield)
	shield.global_position = pos

	var t = shield.create_tween()
	t.tween_property(shield, "color:a", 0.0, data["duration"])
	t.chain().tween_callback(shield.queue_free)

func _spawn_aoe_cloud(data: Dictionary, pos: Vector2, parent: Node) -> void:
	# Three overlapping circles for cloud effect
	for i in range(3):
		var blob = Line2D.new()
		var pts: Array = []
		var r = data["radius"] * randf_range(0.6, 1.0)
		var offset = Vector2(randf_range(-8, 8), randf_range(-8, 8))
		for j in range(13):
			var a = j * (2 * PI / 12.0)
			pts.append(Vector2(cos(a), sin(a)) * r + offset)
		blob.points = PackedVector2Array(pts)
		blob.width = 2.0
		blob.default_color = _get_color(data)
		parent.add_child(blob)
		blob.global_position = pos

		var t = blob.create_tween()
		t.tween_property(blob, "modulate:a", 0.0, data["duration"] * 1.5)
		t.chain().tween_callback(blob.queue_free)

func _spawn_magic_burst(data: Dictionary, pos: Vector2, parent: Node) -> void:
	# Central glow disc
	var disc = Polygon2D.new()
	var pts: Array = []
	for i in range(16):
		var a = i * (2 * PI / 15.0)
		pts.append(Vector2(cos(a), sin(a)) * data["radius"])
	disc.polygon = PackedVector2Array(pts)
	disc.color = _get_color(data)
	parent.add_child(disc)
	disc.global_position = pos

	var t = disc.create_tween()
	t.set_parallel(true)
	t.tween_property(disc, "scale", Vector2(2.0, 2.0), data["duration"])
	t.tween_property(disc, "color:a", 0.0, data["duration"])
	t.chain().tween_callback(disc.queue_free)

	# Radiating spikes
	for i in range(6):
		var spike = Line2D.new()
		var a = i * PI / 3.0
		spike.points = PackedVector2Array([
			Vector2(cos(a) * 4, sin(a) * 4),
			Vector2(cos(a) * data["radius"] * 1.5, sin(a) * data["radius"] * 1.5)
		])
		spike.width = 1.5
		spike.default_color = _get_color(data)
		parent.add_child(spike)
		spike.global_position = pos

		var st = spike.create_tween()
		st.set_parallel(true)
		st.tween_property(spike, "scale", Vector2(1.8, 1.8), data["duration"])
		st.tween_property(spike, "modulate:a", 0.0, data["duration"])
		st.chain().tween_callback(spike.queue_free)

func _spawn_generic_ring(data: Dictionary, pos: Vector2, parent: Node) -> void:
	var ring = Line2D.new()
	var pts: Array = []
	for i in range(25):
		var a = i * (2 * PI / 24.0)
		pts.append(Vector2(cos(a), sin(a)) * data["radius"])
	pts.append(pts[0])
	ring.points = PackedVector2Array(pts)
	ring.width = 2.0
	ring.default_color = _get_color(data)
	parent.add_child(ring)
	ring.global_position = pos

	var t = ring.create_tween()
	t.set_parallel(true)
	t.tween_property(ring, "scale", Vector2(3.0, 3.0), data["duration"])
	t.tween_property(ring, "modulate:a", 0.0, data["duration"])
	t.chain().tween_callback(ring.queue_free)

func _spawn_shout_ring(pos: Vector2, parent: Node) -> void:
	var ring = Line2D.new()
	var pts: Array = []
	for i in range(37):
		var a = i * PI / 18.0
		pts.append(Vector2(cos(a), sin(a)) * 20.0)
	ring.points = PackedVector2Array(pts)
	ring.width = 2.0
	ring.default_color = Color(0.9, 0.3, 0.2, 0.8)
	parent.add_child(ring)
	ring.global_position = pos

	var t = ring.create_tween()
	t.set_parallel(true)
	t.tween_property(ring, "scale", Vector2(7.0, 7.0), 0.5)
	t.tween_property(ring, "modulate:a", 0.0, 0.5)
	t.chain().tween_callback(ring.queue_free)

func _spawn_dash_trail(pos: Vector2, parent: Node) -> void:
	var trail = Line2D.new()
	trail.points = PackedVector2Array([Vector2(-40, 0), Vector2(0, 0)])
	trail.width = 4.0
	trail.default_color = Color(1.0, 0.5, 0.1, 0.8)
	parent.add_child(trail)
	trail.global_position = pos

	var t = trail.create_tween()
	t.tween_property(trail, "width", 0.0, 0.3)
	t.chain().tween_callback(trail.queue_free)

func _spawn_chronos_beam(pos: Vector2, parent: Node) -> void:
	# Vertical golden beam with expanding ring
	var beam = Line2D.new()
	beam.points = PackedVector2Array([Vector2(0, -120), Vector2(0, 20)])
	beam.width = 6.0
	beam.default_color = Color(0.65, 0.94, 0.44, 1.0)  # Yellowish green brand color
	parent.add_child(beam)
	beam.global_position = pos

	var t = beam.create_tween()
	t.set_parallel(true)
	t.tween_property(beam, "width", 0.0, 0.6)
	t.tween_property(beam, "modulate:a", 0.0, 0.6)
	t.chain().tween_callback(beam.queue_free)

	# Impact ring
	var ring = Line2D.new()
	var pts: Array = []
	for i in range(25):
		var a = i * (2 * PI / 24.0)
		pts.append(Vector2(cos(a), sin(a)) * 20.0)
	pts.append(pts[0])
	ring.points = PackedVector2Array(pts)
	ring.width = 3.0
	ring.default_color = Color(0.65, 0.94, 0.44, 0.8)
	parent.add_child(ring)
	ring.global_position = pos

	var rt = ring.create_tween()
	rt.set_parallel(true)
	rt.tween_property(ring, "scale", Vector2(5.0, 5.0), 0.5)
	rt.tween_property(ring, "modulate:a", 0.0, 0.5)
	rt.chain().tween_callback(ring.queue_free)

func _spawn_death_explosion(data: Dictionary, pos: Vector2, parent: Node, is_boss: bool) -> void:
	var rings = 3 if is_boss else 1
	for r in range(rings):
		var ring = Line2D.new()
		var pts: Array = []
		for i in range(25):
			var a = i * (2 * PI / 24.0)
			pts.append(Vector2(cos(a), sin(a)) * (data["radius"] * (1.0 + r * 0.5)))
		pts.append(pts[0])
		ring.points = PackedVector2Array(pts)
		ring.width = 3.0 if is_boss else 2.0
		ring.default_color = _get_color(data)
		parent.add_child(ring)
		ring.global_position = pos

		var delay = r * 0.1
		var t = ring.create_tween()
		t.tween_interval(delay)
		t.set_parallel(true)
		t.tween_property(ring, "scale", Vector2(4.0, 4.0), data["duration"])
		t.tween_property(ring, "modulate:a", 0.0, data["duration"])
		t.chain().tween_callback(ring.queue_free)

func _spawn_death_particles(pos: Vector2, parent: Node, is_boss: bool) -> void:
	var particle_count = 12 if is_boss else 6
	for i in range(particle_count):
		var particle = Line2D.new()
		var angle = i * (2 * PI / particle_count)
		var dist = randf_range(15.0, 35.0) * (2.0 if is_boss else 1.0)
		var target_pos = pos + Vector2(cos(angle), sin(angle)) * dist

		particle.points = PackedVector2Array([Vector2.ZERO, Vector2.RIGHT * 3])
		particle.width = 2.0
		particle.default_color = Color(0.7, 0.7, 0.7, 0.9)
		parent.add_child(particle)
		particle.global_position = pos

		var t = particle.create_tween()
		t.set_parallel(true)
		t.tween_property(particle, "global_position", target_pos, 0.4).set_trans(Tween.TRANS_EXPO)
		t.tween_property(particle, "modulate:a", 0.0, 0.4)
		t.chain().tween_callback(particle.queue_free)
