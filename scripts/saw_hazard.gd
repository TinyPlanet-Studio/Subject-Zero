extends Area2D

@export var rotation_speed: float = 3.5
@export var vertical_movement: float = 42.0
@export var movement_speed: float = 1.8

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = $Visual

var start_position: Vector2
var movement_phase: float = 0.0


func _ready() -> void:
	start_position = position
	movement_phase = randf_range(0.0, TAU)
	var circle := CircleShape2D.new()
	circle.radius = 24.0
	collision_shape.shape = circle
	var points := PackedVector2Array()
	for index in range(16):
		var angle := TAU * float(index) / 16.0
		var radius := 29.0 if index % 2 == 0 else 20.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	visual.polygon = points
	body_entered.connect(_on_body_entered)


func configure_difficulty(progression: int) -> void:
	rotation_speed = 3.5 + float(progression) * 0.15
	vertical_movement = minf(42.0 + float(progression) * 2.0, 90.0)
	movement_speed = minf(1.8 + float(progression) * 0.04, 3.5)


func _process(delta: float) -> void:
	visual.rotation += rotation_speed * delta
	position.y = start_position.y + sin(Time.get_ticks_msec() / 1000.0 * movement_speed + movement_phase) * vertical_movement


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("die"):
		body.die()
