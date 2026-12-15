extends Node2D

@export var player_path: NodePath = NodePath("../Player")
@export var tilemap_path: NodePath = NodePath("../TileMapLayer")
@export_range(1, 6) var chunks_ahead: int = 3
@export_range(0, 3) var chunks_behind: int = 1

var player: Node2D
var source_tilemap: TileMapLayer
var chunk_width: float = 0.0
var active_chunks: Dictionary = {}


func _ready() -> void:
	player = get_node_or_null(player_path) as Node2D
	source_tilemap = get_node_or_null(tilemap_path) as TileMapLayer
	if source_tilemap == null or source_tilemap.tile_set == null:
		push_error("WorldLoop requires a TileMapLayer with a TileSet.")
		set_process(false)
		return
	var used_rect := source_tilemap.get_used_rect()
	if used_rect.size.x <= 0:
		push_error("WorldLoop cannot repeat an empty TileMapLayer.")
		set_process(false)
		return
	chunk_width = float(used_rect.size.x * source_tilemap.tile_set.tile_size.x) * absf(source_tilemap.global_scale.x)
	if chunk_width <= 0.0:
		push_error("WorldLoop calculated an invalid chunk width.")
		set_process(false)
		return
	_update_chunks()


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		player = get_node_or_null(player_path) as Node2D
		if not is_instance_valid(player):
			return
	_update_chunks()


func _update_chunks() -> void:
	var relative_x := player.global_position.x - source_tilemap.global_position.x
	var current_index := floori(relative_x / chunk_width)
	for chunk_index in range(current_index - chunks_behind, current_index + chunks_ahead + 1):
		if chunk_index == 0 or active_chunks.has(chunk_index):
			continue
		_create_chunk(chunk_index)

	for key in active_chunks.keys():
		var chunk_index := int(key)
		if chunk_index < current_index - chunks_behind or chunk_index > current_index + chunks_ahead:
			var chunk := active_chunks[key] as TileMapLayer
			if is_instance_valid(chunk):
				chunk.queue_free()
			active_chunks.erase(key)


func _create_chunk(chunk_index: int) -> void:
	var chunk := source_tilemap.duplicate() as TileMapLayer
	if chunk == null:
		push_error("Could not duplicate level TileMapLayer.")
		return
	chunk.name = "GeneratedLevelChunk_%d" % chunk_index
	chunk.position = source_tilemap.position + Vector2(chunk_width * float(chunk_index), 0.0)
	get_parent().add_child(chunk)
	active_chunks[chunk_index] = chunk
