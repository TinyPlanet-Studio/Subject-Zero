extends Area2D

@export var reward: float = 5.0
@export var bob_height: float = 8.0
@export var bob_speed: float = 2.5

var start_position: Vector2
var phase: float = 0.0
var collected: bool = false


func _ready() -> void:
	start_position = position
	phase = randf_range(0.0, TAU)
	body_entered.connect(_on_body_entered)


func _process(_delta: float) -> void:
	position.y = start_position.y + sin(Time.get_ticks_msec() / 1000.0 * bob_speed + phase) * bob_height


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.is_in_group("player"):
		return
	if body.get("is_dead"):
		return
	collected = true
	RobotManager.money += reward
	RobotManager.save_progress()
	queue_free()
