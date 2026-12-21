extends CharacterBody2D

const SPEED = 20.0
const STOP_DISTANCE = 15.0

@export var max_health: float = 2.0
var current_health:float
@onready var health_bar: ProgressBar = $HealthBar

var player: CharacterBody2D

func take_damage(amount: float) -> void:
	current_health -= amount
	health_bar.value = current_health


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	current_health = max_health
	health_bar.max_value = current_health
	health_bar.value = current_health
	

	
func _physics_process(_delta: float) -> void:
	if player:
		var distance = global_position.distance_to(player.global_position)
		if distance > STOP_DISTANCE:
			var direction = global_position.direction_to(player.global_position)
			velocity = direction * SPEED
		else:
			velocity = Vector2.ZERO
	
	move_and_slide()
	
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("attack"):
		take_damage(1)
