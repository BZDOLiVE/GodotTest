extends CanvasLayer

@onready var health_label: Label = $MarginContainer/HBoxContainer/HealthLabel
@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var lives_label: Label = $MarginContainer/HBoxContainer/LivesLabel

func _ready() -> void:
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.lives_changed.connect(_on_lives_changed)
	# Initialize display
	_on_health_changed(GameManager.current_health)
	_on_score_changed(GameManager.score)
	_on_lives_changed(GameManager.lives)

func _on_health_changed(new_health: int) -> void:
	# Show hearts
	var hearts = ""
	for i in range(new_health):
		hearts += "[#]"
	for i in range(3 - new_health):
		hearts += "[ ]"
	health_label.text = "HP: " + hearts
	

func _on_score_changed(new_score: int) -> void:
	score_label.text = "SCORE: " + str(new_score)

func _on_lives_changed(new_lives: int) -> void:
	lives_label.text = "LIVES: " + str(new_lives)
