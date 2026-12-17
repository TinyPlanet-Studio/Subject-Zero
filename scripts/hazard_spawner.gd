extends Node2D

@export var hazard_scene: PackedScene
@export var alternate_hazard_scene: PackedScene
@export var coin_scene: PackedScene
@export var first_spawn_distance: float = 700.0
@export var minimum_gap: float = 520.0
@export var maximum_gap: float = 850.0
@export var cleanup_distance: float = 500.0
@export_range(0.0, 1.0) var coin_spawn_chance: float = 0.28
# 0 = random every run. Any other number = the same obstacles every time.
@export var run_seed: int = 0

var player: CharacterBody2D
var next_spawn_x: float = 0.0
var spawned_hazards: Array[Node2D] = []
var rng := RandomNumberGenerator.new()


func set_run_seed(new_seed: int) -> void:
	run_seed = new_seed
	if run_seed == 0:
		rng.randomize()
	else:
		rng.seed = run_seed


func _ready() -> void:
	set_run_seed(run_seed)
	player = get_tree().get_first_node_in_group("player") as CharacterBody2D
	if player:
		next_spawn_x = _player_front_x() + first_spawn_distance


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as CharacterBody2D
		if not player:
			return
	if player.get("is_dead"):
		return
	while _player_front_x() + maximum_gap > next_spawn_x:
		_spawn_hazard()
		if coin_scene and rng.randf() < coin_spawn_chance:
			_spawn_coin()
		next_spawn_x += _get_spawn_gap()
	for index in range(spawned_hazards.size() - 1, -1, -1):
		var hazard := spawned_hazards[index]
		if not is_instance_valid(hazard):
			spawned_hazards.remove_at(index)
		elif hazard.global_position.x < _player_front_x() - cleanup_distance:
			hazard.queue_free()
			spawned_hazards.remove_at(index)


func _get_spawn_gap() -> float:
	var progression := int(player.get("progression"))
	var difficulty := clampf(float(progression - 1) * 0.035, 0.0, 0.45)
	var gap_min := maxf(300.0, minimum_gap * (1.0 - difficulty))
	var gap_max := maxf(gap_min + 80.0, maximum_gap * (1.0 - difficulty))
	return rng.randf_range(gap_min, gap_max)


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
	var progression := int(player.get("progression"))
	var selected_scene := hazard_scene
	if alternate_hazard_scene and progression >= 3 and rng.randf() < minf(0.3 + float(progression - 3) * 0.025, 0.65):
		selected_scene = alternate_hazard_scene
	var hazard := selected_scene.instantiate() as Area2D
	if not hazard:
		return
	var count := 1
	var height := 28.0
	if progression >= 3:
		count = rng.randi_range(2, 3)
		height = 34.0
	if progression >= 6:
		count = rng.randi_range(3, 4)
		height = 40.0
	if progression >= 10:
		count = rng.randi_range(4, 5)
		height = 46.0
	hazard.global_position = Vector2(next_spawn_x, _ground_y() - height * 0.5)
	add_child(hazard)
	if hazard.has_method("configure_variant"):
		hazard.configure_variant(count, height)
	if hazard.has_method("configure_difficulty"):
		hazard.configure_difficulty(progression)
	spawned_hazards.append(hazard)


func _spawn_coin() -> void:
	var coin := coin_scene.instantiate() as Node2D
	if not coin:
		return
	var height := rng.randf_range(85.0, 155.0)
	coin.global_position = Vector2(next_spawn_x + rng.randf_range(-60.0, 60.0), _ground_y() - height)
	var progression := int(player.get("progression"))
	coin.set("reward", 5.0 + float(progression) * 1.5)
	add_child(coin)
	spawned_hazards.append(coin)
