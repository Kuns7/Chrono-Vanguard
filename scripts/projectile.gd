extends Area2D

var velocity: Vector2 = Vector2.ZERO
var damage: float = 0.0
var is_crit: bool = false
var source_character: String = ""

func _ready():
	# Collision Layer 16 (Player Projectile Hitbox)
	collision_layer = 16
	# Collision Mask 4 (Enemy body)
	collision_mask = 4
	
	body_entered.connect(_on_body_entered)
	
	# Auto cleanup after 3 seconds if no hit
	var timer = get_tree().create_timer(3.0)
	timer.timeout.connect(queue_free)

func _physics_process(delta):
	position += velocity * delta
	# Rotate arrow towards its movement direction
	if velocity.length_squared() > 0:
		rotation = velocity.angle()

func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(damage, is_crit)
		queue_free()

func _draw():
	# Draw a simple pixel arrow shape
	# Shaft
	draw_line(Vector2(-6, 0), Vector2(6, 0), Color(0.9, 0.9, 0.9), 1.5)
	# Arrowhead
	draw_line(Vector2(6, 0), Vector2(3, -3), Color(0.9, 0.6, 0.2), 1.5)
	draw_line(Vector2(6, 0), Vector2(3, 3), Color(0.9, 0.6, 0.2), 1.5)
	# Fletching
	draw_line(Vector2(-6, 0), Vector2(-8, -2), Color(0.2, 0.6, 0.9), 1.5)
	draw_line(Vector2(-6, 0), Vector2(-8, 2), Color(0.2, 0.6, 0.9), 1.5)
