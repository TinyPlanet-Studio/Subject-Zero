extends Node2D

@export var hazard_scene: PackedScene
@export var alternate_hazard_scene: PackedScene
@export var first_spawn_distance: float = 700.0
@export var minimum_gap: float = 520.0
@export var maximum_gap: float = 850.0
@export var cleanup_distance: float = 500.0

var player: CharacterBody2D
var next_spawn_x: float = 0.0
var spawned_hazards: Array[Node2D] = []


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player:
		next_spawn_x = _player_front_x() + first_spawn_distance


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
		if not player:
			return

	while _player_front_x() + maximum_gap > next_spawn_x:
		_spawn_hazard()
		next_spawn_x += randf_range(minimum_gap, maximum_gap)

	for index in range(spawned_hazards.size() - 1, -1, -1):
		var hazard := spawned_hazards[index]
		if not is_instance_valid(hazard):
			spawned_hazards.remove_at(index)
		elif hazard.global_position.x < _player_front_x() - cleanup_distance:
			hazard.queue_free()
			spawned_hazards.remove_at(index)


func _player_front_x() -> float:
	var collision := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision:
		return collision.global_position.x
	return player.global_position.x


func _ground_y() -> float:
	var collision := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if collision and collision.shape is RectangleShape2D:
		var rectangle := collision.shape as RectangleShape2D
		return collision.global_position.y + rectangle.size.y * absf(collision.global_scale.y) * 0.5
	return player.global_position.y


func _spawn_hazard() -> void:
	if hazard_scene == null:
		return

	var selected_scene := hazard_scene
	if alternate_hazard_scene and int(player.get("progression")) >= 3 and randf() < 0.3:
		selected_scene = alternate_hazard_scene
	if selected_scene == null:
		return

	var hazard := selected_scene.instantiate() as Area2D
	if not hazard:
		return

	add_child(hazard)
	var current_progression := int(player.get("progression"))
	if not hazard.has_method("configure_variant"):
		hazard.global_position = Vector2(next_spawn_x, _ground_y() - 24.0)
		spawned_hazards.append(hazard)
		return

	var count := randi_range(1, 2)
	var height := 28.0
	if current_progression >= 3:
		count = randi_range(2, 3)
		height = 34.0
	if current_progression >= 6:
		count = randi_range(3, 4)
		height = 40.0
	if current_progression >= 10:
		count = randi_range(4, 5)
		height = 46.0

	hazard.global_position = Vector2(next_spawn_x, _ground_y() - height * 0.5)
	if hazard.has_method("configure_variant"):
		hazard.configure_variant(count, height)
	spawned_hazards.append(hazard)
