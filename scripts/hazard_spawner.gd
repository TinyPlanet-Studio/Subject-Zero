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
	player = get_tre
