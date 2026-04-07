extends BaseEnemy

@export var patrol_speed: float = 60.0
@export var chase_speed: float = 120.0
@export var detect_range: float = 250.0

var direction: float = -1.0
var player: CharacterBody2D = null

@onready var edge_ray: RayCast2D = $EdgeDetector
@onready var wall_ray: RayCast2D = $WallDetector

func _ready() -> void:
	super._ready()
	player = get_tree().get_first_node_in_group("player")

func _behavior(delta: float) -> void:
	var is_chasing = false

	# Chase player if in range
	if player and is_instance_valid(player):
		var dist = global_position.distance_to(player.global_position)
		if dist < detect_range:
			is_chasing = true
			direction = sign(player.global_position.x - global_position.x)

	# Patrol: flip at edges and walls
	if not is_chasing and is_on_floor():
		if edge_ray.is_colliding() == false or wall_ray.is_colliding():
			direction *= -1

	var current_speed = chase_speed if is_chasing else patrol_speed
	velocity.x = direction * current_speed

	# Flip sprite
	sprite.scale.x = 1 if direction > 0 else -1
