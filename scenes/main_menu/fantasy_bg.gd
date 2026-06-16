extends Control

var time: float = 0.0
var stars: Array = []
var far_mountain_pts: PackedVector2Array = PackedVector2Array()
var mid_mountain_pts: PackedVector2Array = PackedVector2Array()
var particles: Array = []

func _ready():
	# Generate random star coordinates
	for i in range(70):
		stars.append({
			"pos": Vector2(randf_range(0, 1920), randf_range(0, 650)),
			"phase": randf_range(0, 2.0 * PI),
			"speed": randf_range(1.0, 3.5),
			"size": randf_range(1.5, 3.5)
		})
		
	# Generate Far mountain peak heights
	var x = 0.0
	while x <= 1960:
		var y = 620.0 + sin(x * 0.007) * 70.0 + cos(x * 0.015) * 25.0
		far_mountain_pts.append(Vector2(x, y))
		x += 60.0
		
	# Generate Mid mountain peak heights
	x = 0.0
	while x <= 1960:
		var y = 740.0 + sin(x * 0.012) * 50.0 + cos(x * 0.022) * 18.0
		mid_mountain_pts.append(Vector2(x, y))
		x += 40.0
		
	# Initialize particles
	for i in range(40):
		spawn_particle(true)

func spawn_particle(random_y: bool = false):
	particles.append({
		"pos": Vector2(randf_range(0, 1920), randf_range(0, 1080) if random_y else 1090),
		"vel": Vector2(randf_range(-30, 30), randf_range(-50, -120)),
		"life": randf_range(0.0, 1.0) if random_y else 0.0,
		"max_life": randf_range(4.0, 7.0),
		"size": randf_range(3.0, 7.0)
	})

func _process(delta):
	time += delta
	
	# Update particles
	var to_remove = []
	for i in range(particles.size()):
		var p = particles[i]
		p["pos"] += p["vel"] * delta
		p["life"] += delta
		if p["life"] >= p["max_life"] or p["pos"].y < -20:
			to_remove.append(i)
			
	# Remove dead particles in reverse order
	to_remove.reverse()
	for idx in to_remove:
		particles.remove_at(idx)
		spawn_particle(false)
		
	queue_redraw()

func _draw():
	# 0. Draw solid charcoal background sky
	draw_rect(Rect2(0, 0, 1920, 1080), Color("#141414"))

	# 1. Draw Starry Sky
	for star in stars:
		var alpha = 0.2 + 0.8 * abs(sin(time * star["speed"] + star["phase"]))
		draw_rect(Rect2(star["pos"], Vector2(star["size"], star["size"])), Color(1, 1, 1, alpha))
		
	# 2. Draw Far Mountains (Atmospheric copper/grey tint)
	var far_color = Color("#1e1b18")
	var far_offset = fmod(time * 9.0, 1920.0)
	draw_mountain_layer(far_mountain_pts, far_offset, far_color, 1080.0)
	
	# 3. Draw Mid Mountains (Darker charcoal/wood tint)
	var mid_color = Color("#25211e")
	var mid_offset = fmod(time * 20.0, 1920.0)
	draw_mountain_layer(mid_mountain_pts, mid_offset, mid_color, 1080.0)
	
	# 4. Draw Moving Clouds
	var cloud_color = Color(0.15, 0.13, 0.12, 0.06)
	var cloud1_offset = fmod(time * 5.0, 1920.0)
	var cloud2_offset = fmod(time * 8.0 + 960.0, 1920.0)
	draw_cloud(Vector2(cloud1_offset, 200), 90.0, cloud_color)
	draw_cloud(Vector2(cloud2_offset, 320), 65.0, cloud_color)
	
	# 5. Draw Magic Particles (Yellowish green glow #a7f070)
	var p_color = Color("#a7f070")
	for p in particles:
		var alpha = 1.0 - (p["life"] / p["max_life"])
		var color_with_alpha = Color(p_color.r, p_color.g, p_color.b, alpha * 0.6)
		draw_rect(Rect2(p["pos"] - Vector2(p["size"]/2, p["size"]/2), Vector2(p["size"], p["size"])), color_with_alpha)

func draw_mountain_layer(points: PackedVector2Array, offset: float, color: Color, screen_height: float):
	for o in [offset, offset - 1920.0]:
		var poly_pts = PackedVector2Array()
		for pt in points:
			poly_pts.append(pt + Vector2(o, 0))
		poly_pts.append(Vector2(poly_pts[-1].x, screen_height))
		poly_pts.append(Vector2(poly_pts[0].x, screen_height))
		
		draw_polygon(poly_pts, [color])

func draw_cloud(center: Vector2, radius: float, color: Color):
	for cx in [center.x, center.x - 1920.0]:
		draw_circle(Vector2(cx, center.y), radius, color)
		draw_circle(Vector2(cx - radius * 0.6, center.y + radius * 0.2), radius * 0.7, color)
		draw_circle(Vector2(cx + radius * 0.6, center.y + radius * 0.2), radius * 0.7, color)
		draw_circle(Vector2(cx, center.y - radius * 0.3), radius * 0.8, color)
