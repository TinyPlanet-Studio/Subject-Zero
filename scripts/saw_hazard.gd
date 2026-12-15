extends Area2D

@export var rotation_speed: float = 3.5

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = $Visual


func _ready() -> void:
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


func _process(delta: float) -> void:
	visual.rotation += rotation_speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("die"):
		body.die()
