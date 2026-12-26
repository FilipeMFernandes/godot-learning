extends CharacterBody2D

enum State { CHASE, WINDUP, LEAP, RECOVERY }

const SPEED = 50.0
const STOP_DISTANCE = 15.0

const ATTACK_RANGE = 40.0
const WINDUP_TIME = 0.6
const LEAP_SPEED = 500.0
const LEAP_DURATION = 0.12
const RECOVERY_TIME = 1

@export var max_health: float = 2.0
var current_health: float

var player: CharacterBody2D

var current_state = State.CHASE
var state_timer: float = 0.0

var attack_direction: Vector2
var has_hit_player: bool = false

@onready var windup_bar: ProgressBar = $WindupBar

@onready var health_bar: ProgressBar = $HealthBar
@onready var enemy_collision: CollisionShape2D = $CollisionShape2D

var leap_collision_query: PhysicsShapeQueryParameters2D
var physics_space: PhysicsDirectSpaceState2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	
	current_health = max_health
	health_bar.max_value = current_health
	health_bar.value = current_health

	windup_bar.max_value = WINDUP_TIME
	windup_bar.value = state_timer
	
	physics_space = get_world_2d().direct_space_state

	leap_collision_query = PhysicsShapeQueryParameters2D.new()
	leap_collision_query.shape = enemy_collision.shape
	leap_collision_query.collision_mask = 1
	leap_collision_query.collide_with_bodies = true


func take_damage(amount: float) -> void:
	current_health -= amount
	health_bar.value = current_health

	if current_health <= 0:
		queue_free()


func _physics_process(delta: float) -> void:

	if !player:
		return

	match current_state:

		State.CHASE:
			chase_player()

		State.WINDUP:
			prepare_attack(delta)

		State.LEAP:
			leap_attack(delta)

		State.RECOVERY:
			recover_attack(delta)


func chase_player() -> void:

	var distance = global_position.distance_to(player.global_position)

	if distance <= ATTACK_RANGE:
		windup_bar.visible = true
		current_state = State.WINDUP
		state_timer = WINDUP_TIME
		velocity = Vector2.ZERO
		return

	if distance > STOP_DISTANCE:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * SPEED
	else:
		velocity = Vector2.ZERO

	move_and_slide()


func prepare_attack(delta: float) -> void:
	
	var distance = global_position.distance_to(player.global_position)
	
	if distance > STOP_DISTANCE:
		var direction = global_position.direction_to(player.global_position)
		velocity = direction * SPEED / 3
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	state_timer -= delta
	windup_bar.value = windup_bar.max_value - state_timer
	
	if state_timer <= 0:
		attack_direction = global_position.direction_to(player.global_position)
		has_hit_player = false
		windup_bar.visible = false
		current_state = State.LEAP
		state_timer = LEAP_DURATION
		set_collision_mask_value(1, false)
		set_collision_mask_value(2, false)
		# Retira o inimigo da Layer 2
		set_collision_layer_value(2, false)
		# Coloca o inimigo na Layer 4
		set_collision_layer_value(4, true)


func leap_attack(delta: float) -> void:
	
	
	velocity = attack_direction * LEAP_SPEED
	move_and_slide()

	leap_collision_query.transform = enemy_collision.global_transform

	var bodies_hit = physics_space.intersect_shape(leap_collision_query)

	for body_hit in bodies_hit:
		var player_hit = body_hit.collider

		if player_hit == player and !has_hit_player:
			player.take_damage(1)
			has_hit_player = true

	state_timer -= delta

	if state_timer <= 0:
		set_collision_mask_value(1, true)
		set_collision_mask_value(2, true)
		set_collision_layer_value(4, false)
		set_collision_layer_value(2, true)
		current_state = State.RECOVERY
		state_timer = RECOVERY_TIME
		velocity = Vector2.ZERO

func recover_attack(delta: float) -> void:

	velocity = Vector2.ZERO
	move_and_slide()

	state_timer -= delta

	if state_timer <= 0:
		current_state = State.CHASE
