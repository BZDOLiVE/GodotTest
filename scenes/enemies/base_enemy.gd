extends CharacterBody2D
class_name BaseEnemy

signal enemy_died

const GRAVITY = 1200.0

@export var max_health: int = 2
@export var damage: int = 1
@export var speed: float = 60.0
@export var knockback_force: Vector2 = Vector2(150, -120)

var health: int
var is_hurt: bool = false
var hurt_timer: float = 0.0
const HURT_DURATION = 0.3

@onready var sprite: Node2D = $Sprite2D
@onready var hitbox_shape: CollisionShape2D = $HitBox/CollisionShape2D

func _ready() -> void:
	health = max_health

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Hurt flash
	if is_hurt:
		hurt_timer -= delta
		sprite.visible = fmod(hurt_timer, 0.08) > 0.04
		if hurt_timer <= 0.0:
			is_hurt = false
			sprite.visible = true

	if not is_hurt:
		_behavior(delta)

	move_and_slide()

# Override in subclass for specific AI
func _behavior(_delta: float) -> void:
	pass

func take_damage(amount: int, from_position: Vector2 = Vector2.ZERO) -> void:
	if is_hurt:
		return
	health -= amount
	is_hurt = true
	hurt_timer = HURT_DURATION
	# Knockback away from attacker
	var dir = (global_position - from_position).normalized()
	velocity = Vector2(dir.x * knockback_force.x, knockback_force.y)
	if health <= 0:
		_die()

func _die() -> void:
	enemy_died.emit()
	# Disable collision immediately
	set_physics_process(false)
	hitbox_shape.set_deferred("disabled", true)
	# Simple death: shrink and disappear
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ZERO, 0.3)
	tween.tween_callback(queue_free)

func _on_hit_box_area_entered(area: Area2D) -> void:
	# Detect player's HurtBox
	var body = area.get_parent()
	if body.has_method("take_damage") and body.name == "Player":
		body.take_damage(damage, global_position)
