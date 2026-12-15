# Code tested

extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $Animation
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound

# Movement
var SPEED = 300
var JUMP_VELOCITY = -1000.0

# Spawn and distance
var spawn_position: Vector2
var distance_from_spawn: float = 0.0

# Progression
var progression: int = 1
var next_progression_distance: float = 87.0


func _ready() -> void:
	# Save original spawn position
	spawn_position = global_position


func respawn() -> void:
	# Return player to original spawn
	global_position = spawn_position
	velocity = Vector2.ZERO

	# Reset distance
	distance_from_spawn = 0.0

	# Reset progression
	progression = 1
	next_progression_distance = 87.0

	# Reset animation
	animated_sprite_2d.play("idle")


func update_distance() -> void:
	# Calculate distance from original spawn
	distance_from_spawn = spawn_position.distance_to(global_position)


func update_progression() -> void:
	if distance_from_spawn >= next_progression_distance:
		progression += 1

		# Generate next progression threshold
		next_progression_distance += randf_range(75.0, 150.0)

		print("Progression: ", progression)
		print("Distance: ", round(distance_from_spawn))


func _physics_process(delta: float) -> void:
	# Add gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump input
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()

	# Get input direction
	var direction := Input.get_axis("left", "right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Flip sprite
	if direction > 0:
		animated_sprite_2d.flip_h = false
	elif direction < 0:
		animated_sprite_2d.flip_h = true

	# Handle animations
	if not is_on_floor():
		animated_sprite_2d.play("jump")
	elif velocity.x != 0:
		animated_sprite_2d.play("run")
	else:
		animated_sprite_2d.play("idle")

	# Apply movement
	move_and_slide()

	# Update distance and progression
	update_distance()
	update_progression()
