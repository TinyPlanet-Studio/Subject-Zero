extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $Animation
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var robot_manager = get_node("/root/RobotManager")

# Movement
var SPEED = 300
var JUMP_VELOCITY = -1000.0

# Spawn and distance
var spawn_position: Vector2
var distance_from_spawn: float = 0.0

# Progression
var progression: int = 1
var next_progression_distance: float = 87.0

# Earnings
var earnings_multiplier: float = 1.0
var run_earnings: float = 0.0

# Death and records
var is_dead: bool = false
var best_distance: float = 0.0


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO

	update_earnings()

	best_distance = max(best_distance, distance_from_spawn)

	# Add run earnings to balance
	robot_manager.money += run
