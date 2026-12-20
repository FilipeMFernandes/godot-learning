extends Area2D

@onready var game_manager: Node = %GameManager
signal collected

func _on_body_entered(body: Node2D) -> void:
	game_manager.add_point()
	collected.emit()
	queue_free()
