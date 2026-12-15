extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $Animation
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound

var SPEED = 300
var JUMP_VELOCITY = -1000.0

# Stores the player's original spawn position
var spawn_position: Vector2


func _ready() -> void:
	# Save initial spawn position
	spawn_position = global_position


func respawn() -> void:
	# Teleport player back to spawn
	global_position = spawn_position

	# Reset movement
	velocity = Vector2.ZERO

	# Reset animation
	animated_sprite_2d.play("idle")


func _physics_process(delta: float) -> void:
	# Add gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump input
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()

	# Get input direction and handle horizontal movement
	var direction := Input.get_axis("left", "right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Flip sprite based
