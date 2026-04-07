extends Node

signal score_changed(new_score: int)
signal health_changed(new_health: int)
signal lives_changed(new_lives: int)
signal player_died

const MAX_LIVES = 3

var score: int = 0
var lives: int = MAX_LIVES
var current_health: int = 3
var current_level_index: int = 0

var levels: Array[String] = [
	"res://scenes/levels/level_01.tscn",
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func reset_game() -> void:
	score = 0
	lives = MAX_LIVES
	current_health = 3
	current_level_index = 0
	score_changed.emit(score)
	lives_changed.emit(lives)
	health_changed.emit(current_health)

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func on_player_health_changed(new_health: int) -> void:
	current_health = new_health
	health_changed.emit(current_health)

func on_player_died() -> void:
	lives -= 1
	lives_changed.emit(lives)
	player_died.emit()
	if lives <= 0:
		# Game over — restart from beginning
		get_tree().create_timer(1.0).timeout.connect(_game_over)
	else:
		get_tree().create_timer(1.0).timeout.connect(_respawn)

func _respawn() -> void:
	current_health = 3
	health_changed.emit(current_health)
	get_tree().reload_current_scene()

func _game_over() -> void:
	reset_game()
	get_tree().change_scene_to_file("res://main.tscn")

func load_next_level() -> void:
	current_level_index += 1
	if current_level_index < levels.size():
		get_tree().change_scene_to_file(levels[current_level_index])
	else:
		# All levels cleared
		print("You Win!")
		reset_game()
		get_tree().change_scene_to_file("res://main.tscn")

func load_level(index: int) -> void:
	if index >= 0 and index < levels.size():
		current_level_index = index
		get_tree().change_scene_to_file(levels[index])
