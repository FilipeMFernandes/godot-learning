extends CharacterBody2D


const SPEED = 200.0
const ACCELERATION = 2000.0
const FRICTION = 2000.0

@onready var attack_area: Area2D = $Weapon/AttackArea
@onready var weapon: Node2D = $Weapon
@onready var player_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_visual: ColorRect = $Weapon/AttackArea/ColorRect
@onready var mouse_position: Vector2
@onready var attack_direction: Vector2
@onready var attack_rotation: Vector2
@onready var attack_range: float = 10.0
@onready var attack_timer: Timer = $Weapon/AttackTimer

func _process(delta: float) -> void:
	mouse_position = get_global_mouse_position()
	
	if mouse_position.x > position.x:
		player_sprite.flip_h = false
		weapon.position.x = 5.0
	else:
		player_sprite.flip_h = true
		weapon.position.x = -5.0

func attack() -> void:

	attack_visual.visible = true
	attack_timer.start()
	attack_direction = global_position.direction_to(mouse_position)
	attack_area.position = attack_direction * attack_range
	attack_area.look_at(mouse_position)
	
	var bodies_hit = attack_area.get_overlapping_bodies()
	for body in bodies_hit:
		if body.has_method("take_damage"): body.take_damage(1)

func _on_attack_timer_timeout() -> void:
	attack_visual.visible = false
	
func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("attack"):
		attack()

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
