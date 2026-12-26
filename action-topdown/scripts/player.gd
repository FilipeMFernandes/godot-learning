extends CharacterBody2D

enum State {
	IDLE,
	MOVE,
	ROLL,
	ATTACK
}

const SPEED = 175.0
const ACCELERATION = 2000.0
const FRICTION = 2000.0

const ROLL_SPEED = 225.0
const ROLL_DURATION = 0.15
const RECOVERY_TIME = 0.5

var current_state: State = State.IDLE
var movement_mult: float = 1.0

@onready var attack_area: Area2D = $Weapon/AttackArea
@onready var attack_collision: CollisionShape2D = $Weapon/AttackArea/CollisionShape2D
@onready var weapon: Node2D = $Weapon
@onready var player_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_visual: ColorRect = $Weapon/AttackArea/ColorRect
@onready var attack_timer: Timer = $Weapon/AttackTimer
@onready var health_bar: ProgressBar = $HealthBar

var mouse_position: Vector2
var look_direction: Vector2
var attack_range: float = 10.0
var total_health: float = 10.0
var current_health: float

var hit_targets: Array[Node2D] = []

var roll_direction: Vector2
var roll_timer: float

func _ready() -> void:
	current_health = total_health
	health_bar.max_value = total_health
	enter_state()


#Stats modifiers
func take_damage(amount: float) -> void:
	current_health -= amount
	health_bar.value = current_health
	if current_health <=0:
		get_tree().reload_current_scene()

# STATE MACHINE

func change_state(new_state: State) -> void:
	if current_state == new_state:
		return

	exit_state()
	current_state = new_state
	enter_state()


func enter_state() -> void:
	match current_state:

		State.IDLE:
			pass

		State.MOVE:
			pass

		State.ROLL:
			roll_enter()

		State.ATTACK:
			attack_enter()


func exit_state() -> void:
	match current_state:

		State.IDLE:
			pass

		State.MOVE:
			pass

		State.ROLL:
			pass

		State.ATTACK:
			movement_mult = 1.0
			attack_visual.visible = false


# PROCESS

func update_facing_direction() -> void:
	if current_state == State.ATTACK:
		return

	if mouse_position.x > position.x:
		player_sprite.flip_h = false
		weapon.position.x = 5.0
	else:
		player_sprite.flip_h = true
		weapon.position.x = -5.0

func _process(delta: float) -> void:
	mouse_position = get_global_mouse_position()

	update_facing_direction()

	update_state(delta)


func _physics_process(delta: float) -> void:
	physics_update_state(delta)
	move_and_slide()


# STATE UPDATE

func update_state(delta: float) -> void:
	match current_state:

		State.IDLE:
			idle_update(delta)

		State.MOVE:
			move_update(delta)

		State.ROLL:
			roll_update(delta)

		State.ATTACK:
			attack_update(delta)


func physics_update_state(delta: float) -> void:
	match current_state:

		State.IDLE:
			idle_physics_update(delta)

		State.MOVE:
			move_physics_update(delta)

		State.ROLL:
			roll_physics_update(delta)

		State.ATTACK:
			attack_physics_update(delta)


# IDLE STATE

func idle_update(_delta: float) -> void:
	if Input.is_action_just_pressed("attack"):
		change_state(State.ATTACK)
		return
	
	if Input.is_action_just_pressed("roll"):
		change_state(State.ROLL)
		return
	
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	if direction:
		change_state(State.MOVE)


func idle_physics_update(delta: float) -> void:
	velocity = velocity.move_toward(
		Vector2.ZERO,
		FRICTION * delta
	)


# MOVE STATE

func move_update(_delta: float) -> void:
	if Input.is_action_just_pressed("attack"):
		change_state(State.ATTACK)
		return

	if Input.is_action_just_pressed("roll"):
		change_state(State.ROLL)
		return

	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	if !direction:
		change_state(State.IDLE)
		return



func move_physics_update(delta: float) -> void:
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	

	velocity = velocity.move_toward(
		direction * SPEED * movement_mult,
		ACCELERATION * delta
	)

#ROLL STATE
func roll_enter() -> void:
	roll_timer = ROLL_DURATION
	set_collision_mask_value(2, false)
	# Retira o player da Layer 1
	set_collision_layer_value(1, false)
	# Coloca o player na Layer 4
	set_collision_layer_value(4, true)
		

func roll_update(delta: float) -> void:
	pass
	

func roll_physics_update(delta: float) -> void:
	var direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	if direction:
		velocity = direction * ROLL_SPEED
	else:
		look_direction = global_position.direction_to(mouse_position)
		velocity = look_direction * ROLL_SPEED
	move_and_slide()
	roll_timer -= delta
	if roll_timer <= 0:
		velocity = velocity.move_toward(
			Vector2.ZERO,
			FRICTION * delta
		)
		roll_timer = ROLL_DURATION
		set_collision_mask_value(2, true)
		# Retira o player da Layer 4
		set_collision_layer_value(4, false)
		# Coloca o inimigo na Layer 1
		set_collision_layer_value(1, true)
		change_state(State.IDLE)

# ATTACK STATE

func attack_enter() -> void:
	movement_mult = 0.4
	attack_visual.visible = true
	hit_targets.clear()

	attack_timer.start()

	look_direction = global_position.direction_to(mouse_position)

	attack_area.position = look_direction * attack_range
	attack_area.look_at(mouse_position)

func attack_update(delta: float) -> void:
	pass


func attack_physics_update(delta: float) -> void:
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

	detect_attack_collision()


func detect_attack_collision() -> void:
	var physics_space = get_world_2d().direct_space_state

	var attack_collision_query = PhysicsShapeQueryParameters2D.new()
	attack_collision_query.shape = attack_collision.shape
	attack_collision_query.transform = attack_collision.global_transform
	attack_collision_query.collision_mask = attack_area.collision_mask
	attack_collision_query.collide_with_bodies = true

	var bodies_hit = physics_space.intersect_shape(attack_collision_query)

	for body_hit in bodies_hit:
		var enemy = body_hit.collider

		if enemy.has_method("take_damage") and enemy not in hit_targets:
			enemy.take_damage(1)
			hit_targets.append(enemy)


# SIGNALS

func _on_attack_timer_timeout() -> void:
	if current_state == State.ATTACK:
		change_state(State.IDLE)
