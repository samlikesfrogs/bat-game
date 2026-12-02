class_name Room extends Node2D
@export var spawn_entries:Array[SpawnEntry]=[]
@export var excluded_physics_layer:int = 0
@onready var floor_layer:TileMapLayer = $base
@onready var wall_layer:TileMapLayer = get_node_or_null("on top of base")
@onready var nav_region:NavigationRegion2D=$NavigationRegion2D
var spawned:= false
var tracked_spawns:Array[Node2D] = []
var room_id:= -1


func _ready() -> void:
	room_id=RoomManager.current_id
	PlayerManager.set_as_parent(self)
	RoomManager.room_load_start.connect(_free_level)
	MusicManager.play_music(MusicManager.cowboying)
	RoomManager.time_to_spawn.connect(spawn_everything)
	
func _free_level():
	save_room_state()
	PlayerManager.unparent_player(self)
	queue_free()
	
func spawn_everything():
	if spawned or not floor_layer:
		return
	spawned = true
	if RoomManager.room_spawns.has(room_id):
		for spawn_data in RoomManager.room_spawns[room_id]:
			var packed := load(spawn_data["scene_path"]) as PackedScene
			if packed:
				var instance := packed.instantiate() as Node2D
				instance.global_position = spawn_data["pos"]
				add_child(instance) 
				tracked_spawns.append(instance)
		return
		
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
			if thing_instance is not Enemy:
				thing_instance.get_node("StaticBody2D").add_to_group("navigation_polygon_source_geometry_group")
			add_child(thing_instance)
			tracked_spawns.append(thing_instance)
		save_room_state()
	nav_region.bake_navigation_polygon()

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
	
func save_room_state():
	if room_id == -1:
		return
	var spawns_to_save:Array[Dictionary] = []
	for thing in tracked_spawns:
		if is_instance_valid(thing) and not thing.is_queued_for_deletion():
			spawns_to_save.append({
				"scene_path": thing.scene_file_path,
				"pos": thing.global_position
			})
	RoomManager.room_spawns[room_id] = spawns_to_save
	
