extends Area2D

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Polygon2D = $Visual

var variant_name: String = "single"


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func configure_variant(spike_count: int, spike_height: float) -> void:
	var count := clampi(spike_count, 1, 5)
	var width := float(count) * 32.0
	var height := maxf(spike_height, 20.0)

	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(width, height)
	collision_shape.shape = rectangle

	var points := PackedVector2Array()
	points.append(Vector2(-width * 0.5, height * 0.5))
	for index in range(count):
		var left := -width * 0.5 + float(index) * 32.0
		points.append(Vector2(left + 16.0, -height * 0.5))
		points.append(Vector2(left + 32.0, height * 0.5))
	visual.polygon = points
	variant_name = "%d-spike" % count


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("die"):
		body.die()
