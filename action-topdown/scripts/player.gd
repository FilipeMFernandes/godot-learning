extends CharacterBody2D


const SPEED = 200.0
const ACCELERATION = 2000.0
const FRICTION = 2000.0

@onready var weapon: Node2D = $Weapon
@onready var player_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _process(delta: float) -> void:
	if get_global_mouse_position().x > position.x:
		player_sprite.flip_h = false
		weapon.position.x = 5.0
	else:
		player_sprite.flip_h = true
		weapon.position.x = -5.0

func _physics_process(delta: float) -> void:


	#handle movement
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
	    "move_down"
	)
	if direction:
		velocity = velocity.move_toward(
			direction * SPEED,
			ACCELERATION * delta
		)
	else:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			FRICTION * delta
		)
	
	move_and_slide()
