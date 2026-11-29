class_name Room extends Node2D
@export var spawn_entries:Array[SpawnEntry]=[]
@export var excluded_physics_layer:int = 0
@onready var floor_layer:TileMapLayer = $base
@onready var wall_layer:TileMapLayer = get_node_or_null("on top of base")
var spawned:= false

func _ready() -> void:
	PlayerManager.set_as_parent(self)
	RoomManager.room_load_start.connect(_free_level)
	MusicManager.play_music(MusicManager.cowboying)
	RoomManager.time_to_spawn.connect(spawn_everything)
	
func _free_level():
	PlayerManager.unparent_player(self)
	queue_free()
	
func spawn_everything():
	if spawned or not floor_layer:
		return
	spawned = true
	
	var open_cells := get_open_cells()
	open_cells.shuffle()
	
	for entry in spawn_entries:
		if not entry or not entry.scene:
			continue
		
		var count:= randi_range(entry.min_count, entry.max_count)
		for i in count:
			if open_cells.is_empty():
				return
		
		var cell: Vector2i = open_cells.pop_back()
		var thing_instance := entry.scene.instantiate() as Node2D
		thing_instance.global_position = floor_layer.to_global(floor_layer.map_to_local(cell))
		add_child(thing_instance)

func get_open_cells()->Array[Vector2i]:
	var blocked_cells:Array[Vector2i] = wall_layer.get_used_cells() if wall_layer else []
	var physics_count := floor_layer.tile_set.get_physics_layers_count()
	var cells: Array[Vector2i]=[]
	
	for cell in floor_layer.get_used_cells():
		if blocked_cells.has(cell):
			continue
		var tile_data:= floor_layer.get_cell_tile_data(cell)
		var has_collision := (excluded_physics_layer < physics_count and tile_data.get_collision_polygons_count(excluded_physics_layer) > 0)
		if tile_data and not has_collision:
			cells.append(cell)
	
	return cells
	
	
		
