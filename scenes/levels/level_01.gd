extends Node2D

@onready var player: CharacterBody2D = $Player

func _on_killzone_body_entered(body: Node2D) -> void:
	if body == player:
		GameManager.on_player_died()

func _on_level_end_body_entered(body: Node2D) -> void:
	if body == player:
		GameManager.load_next_level()
