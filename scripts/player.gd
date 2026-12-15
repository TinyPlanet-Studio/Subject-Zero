extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $Animation
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
@onready var robot_manager = get_node("/root/RobotManager")

var SPEED: float = 300.0
var JUMP_VELOCITY: float = -1000.0

var spawn_position: Vector2
var distance_from_spawn: float = 0.0

var progression: int = 1
var next_progression_distance: float = 87.0

var earnings_multiplier: float = 1.0
var run_earnings: float = 0.0
var run_time: float = 0.0
var death_count: int = 0

var is_dead: bool = false
var best_distance: float = 0.0
var fall_death_margin: float = 1200.0


func _ready() -> void:
	add_to_group("player")
	spawn_position = global_position
	earnings_multiplier = robot_manager.player_multiplier

	var data: Dictionary = SaveManager.load_game()
	best_distance = float(data.get("best_distance", 0.0))
	death_count = int(data.get("death_count", 0))


func die() -> void:
	if is_dead:
		return

	is_dead = true
	death_count += 1
	velocity = Vector2.ZERO
	update_earnings()

	if distance_from_spawn > best_distance:
		best_distance = distance_from_spawn
		save_best_distance()

	robot_manager.money += run_earnings
	robot_manager.save_progress()
	var save_data: Dictionary = SaveManager.load_game()
	save_data["death_count"] = death_count
	SaveManager.save_game(save_data)

	print("===== RUN SUMMARY =====")
	print("Distance: ", round(distance_from_spawn))
	print("Progression: ", progression)
	print("Earned: $", snapped(run_earnings, 0.01))
	print("Best distance: ", round(best_distance))
	print("Total money: $", robot_manager.money)

	animated_sprite_2d.play("idle")

	var hud = get_tree().get_first_node_in_group("game_hud")
	if hud:
		hud.show_summary(self)


func save_best_distance() -> void:
	var data: Dictionary = SaveManager.load_game()
	data["best_distance"] = best_distance
	SaveManager.save_game(data)


func respawn() -> void:
	if not is_dead:
		return

	global_position = spawn_position
	velocity = Vector2.ZERO
	distance_from_spawn = 0.0
	run_earnings = 0.0
	run_time = 0.0
	progression = 1
	next_progression_distance = 87.0
	is_dead = false
	robot_manager.player_distance = 0.0
	animated_sprite_2d.play("idle")


func update_distance() -> void:
	distance_from_spawn = spawn_position.distance_to(global_position)


func update_progression() -> void:
	if distance_from_spawn >= next_progression_distance:
		progression += 1
		next_progression_distance += randf_range(75.0, 150.0)
		print("Progression: ", progression)
		print("Distance: ", round(distance_from_spawn))


func update_earnings() -> void:
	run_earnings = distance_from_spawn * earnings_multiplier


func upgrade_earnings() -> void:
	# Kept as a compatibility helper; the shop now upgrades through RobotManager.
	earnings_multiplier = robot_manager.player_multiplier


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Falling far below the starting platform ends the run.
	if global_position.y > spawn_position.y + fall_death_margin:
		die()
		return

	# Read the latest saved shop multiplier before calculating this run's earnings.
	earnings_multiplier = robot_manager.player_multiplier
	run_time += delta

	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()

	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * (SPEED + float(progression - 1) * 5.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	if direction > 0.0:
		animated_sprite_2d.flip_h = false
	elif direction < 0.0:
		animated_sprite_2d.flip_h = true

	if not is_on_floor():
		animated_sprite_2d.play("jump")
	elif velocity.x != 0.0:
		animated_sprite_2d.play("run")
	else:
		animated_sprite_2d.play("idle")

	move_and_slide()
	update_distance()
	update_progression()
	update_earnings()

	robot_manager.player_distance = distance_from_spawn
	robot_manager.player_multiplier = earnings_multiplier
