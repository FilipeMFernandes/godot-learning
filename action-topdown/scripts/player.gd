extends CharacterBody2D


const SPEED = 200.0
const ACCELERATION = 2000.0
const FRICTION = 2000.0

var movement_mult = 1.0

@onready var attack_area: Area2D = $Weapon/AttackArea
@onready var attack_collision: CollisionShape2D = $Weapon/AttackArea/CollisionShape2D
@onready var weapon: Node2D = $Weapon
@onready var player_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_visual: ColorRect = $Weapon/AttackArea/ColorRect
@onready var mouse_position: Vector2
@onready var attack_direction: Vector2
@onready var attack_rotation: Vector2
@onready var attack_range: float = 10.0
@onready var attack_timer: Timer = $Weapon/AttackTimer
@onready var is_attacking: bool = false

func _process(delta: float) -> void:
	mouse_position = get_global_mouse_position()
	if !is_attacking:
		if mouse_position.x > position.x:
			player_sprite.flip_h = false
			weapon.position.x = 5.0
		else:
			player_sprite.flip_h = true
			weapon.position.x = -5.0
			
	if Input.is_action_just_pressed("attack") and !is_attacking:
		attack()

func attack() -> void:
	is_attacking = true
	movement_mult = 0.4
	attack_visual.visible = true
	attack_timer.start()

	attack_direction = global_position.direction_to(mouse_position)

	# Posiciona e rotaciona a área de ataque em direção ao mouse
	attack_area.position = attack_direction * attack_range
	attack_area.look_at(mouse_position)

	# Consulta de colisão
	var physics_space = get_world_2d().direct_space_state

	var attack_collision_query = PhysicsShapeQueryParameters2D.new()
	attack_collision_query.shape = attack_collision.shape
	attack_collision_query.transform = attack_collision.global_transform
	attack_collision_query.collision_mask = attack_area.collision_mask
	attack_collision_query.collide_with_bodies = true

	var bodies_hit = physics_space.intersect_shape(attack_collision_query)

	for body_hit in bodies_hit:
		var enemy = body_hit.collider
		if enemy.has_method("take_damage"):
			enemy.take_damage(1)

func _on_attack_timer_timeout() -> void:
	is_attacking = false
	attack_visual.visible = false
	movement_mult = 1.0
	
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
			direction * SPEED * movement_mult,
			ACCELERATION * delta
		)
	else:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			FRICTION * delta
		)
	
	move_and_slide()
