extends CharacterBody2D

signal died
signal health_changed(new_health: int)

# Movement parameters
const SPEED = 300.0
const JUMP_VELOCITY = -500.0
const GRAVITY = 1200.0

# Jump enhancements
const COYOTE_TIME = 0.12
const JUMP_BUFFER_TIME = 0.1
const MAX_AIR_JUMPS = 1
const AIR_JUMP_VELOCITY = -450.0

# Combat
const MAX_HEALTH = 3
const ATTACK_DAMAGE = 1
const ATTACK_DURATION = 0.3
const ATTACK_COOLDOWN = 0.4
const HURT_DURATION = 0.4
const KNOCKBACK_FORCE = Vector2(200, -150)

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var air_jumps_left: int = MAX_AIR_JUMPS
var was_on_floor: bool = false

var health: int = MAX_HEALTH
var is_attacking: bool = false
var attack_timer: float = 0.0
var attack_cooldown_timer: float = 0.0
var is_hurt: bool = false
var hurt_timer: float = 0.0
var facing_right: bool = true

@onready var hitbox: Area2D = $HitBox
@onready var hitbox_shape: CollisionShape2D = $HitBox/CollisionShape2D
@onready var sprite: Node2D = $Sprite2D
@onready var attack_visual: ColorRect = $HitBox/AttackVisual

func _ready() -> void:
	hitbox_shape.disabled = true
	attack_visual.visible = false

func _physics_process(delta: float) -> void:
	_update_timers(delta)

	if is_hurt:
		move_and_slide()
		return

	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	# Coyote time
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		air_jumps_left = MAX_AIR_JUMPS
	else:
		coyote_timer -= delta

	# Jump buffer
	if Input.is_action_just_pressed("ui_accept"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer -= delta

	# Jump
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	elif Input.is_action_just_pressed("ui_accept") and air_jumps_left > 0 and coyote_timer <= 0.0:
		velocity.y = AIR_JUMP_VELOCITY
		air_jumps_left -= 1

	# Variable jump height
	if Input.is_action_just_released("ui_accept") and velocity.y < 0:
		velocity.y *= 0.5

	# Attack (Z key mapped to ui_text_backspace as placeholder, we use a custom check)
	if Input.is_action_just_pressed("attack") and not is_attacking and attack_cooldown_timer <= 0.0:
		_start_attack()

	# Horizontal movement
	if not is_attacking:
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * SPEED
			facing_right = direction > 0
			sprite.scale.x = 1 if facing_right else -1
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED * 0.2)

	was_on_floor = is_on_floor()
	move_and_slide()

func _update_timers(delta: float) -> void:
	# Attack timer
	if is_attacking:
		attack_timer -= delta
		if attack_timer <= 0.0:
			_end_attack()

	# Attack cooldown
	if attack_cooldown_timer > 0.0:
		attack_cooldown_timer -= delta

	# Hurt timer
	if is_hurt:
		hurt_timer -= delta
		# Blink effect
		sprite.visible = fmod(hurt_timer, 0.1) > 0.05
		if hurt_timer <= 0.0:
			is_hurt = false
			sprite.visible = true

func _start_attack() -> void:
	is_attacking = true
	attack_timer = ATTACK_DURATION
	hitbox_shape.disabled = false
	attack_visual.visible = true
	# Slight forward boost when attacking
	velocity.x += (1 if facing_right else -1) * 100

func _end_attack() -> void:
	is_attacking = false
	attack_cooldown_timer = ATTACK_COOLDOWN
	hitbox_shape.disabled = true
	attack_visual.visible = false

func take_damage(amount: int, from_position: Vector2 = Vector2.ZERO) -> void:
	if is_hurt:
		return
	health -= amount
	health_changed.emit(health)
	GameManager.on_player_health_changed(health)
	if health <= 0:
		_die()
		return
	# Knockback
	is_hurt = true
	hurt_timer = HURT_DURATION
	var knockback_dir = (global_position - from_position).normalized()
	velocity = Vector2(knockback_dir.x * KNOCKBACK_FORCE.x, KNOCKBACK_FORCE.y)

func _die() -> void:
	died.emit()
	set_physics_process(false)
	GameManager.on_player_died()

func _on_hit_box_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(ATTACK_DAMAGE, global_position)
		GameManager.add_score(100)
