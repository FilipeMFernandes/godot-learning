extends CharacterBody2D

const SPEED = 20.0

var player: CharacterBody2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	print(player)
	

	
func _physics_process(delta: float) -> void:
	
	if player:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * SPEED
	
	move_and_slide()
	
	
