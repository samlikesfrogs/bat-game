class_name Room extends Node2D
@export var spawn_entries:Array[SpawnEntry]=[]
@export var excluded_physics_layer:int = 0
@export_flags_2d_physics var obstacle_mask:int = 16
@onready var floor_layer:TileMapLayer = $base
@onready var path_layer:TileMapLayer = $path
@onready var wall_layer:TileMapLayer = $"on top of base"
@onready var nav_region:NavigationRegion2D=$NavigationRegion2D
var spawned:= false
var tracked_spawns:Array[Node2D] = []
var room_id:= -1

func _ready() -> void:
	room_id=RoomManager.current_id
	PlayerManager.set_as_parent(self)
	RoomManager.room_load_start.connect(_free_level)
	SaveManager.game_saved.connect(save_room_state)
	MusicManager.play_music(MusicManager.cowboying)
	RoomManager.time_to_spawn.connect(spawn_everything)
	
func _free_level():
	save_room_state()
	if SaveManager.game_saved.is_connected(save_room_state):
		SaveManager.game_saved.disconnect(save_room_state)
	PlayerManager.unparent_player(self)
	queue_free()
	
func spawn_everything():
	if spawned or not floor_layer:
		return
	spawned = true
	var saved_spawns = RoomManager.ensure_room(room_id).get("spawns", [])
	if not saved_spawns.is_empty():
		for spawn_data in saved_spawns:
			var packed := load(spawn_data["scene_path"]) as PackedScene
			if packed:
				var instance := packed.instantiate() as Node2D
				instance.global_position = spawn_data["pos"]
				add_child(instance) 
				tracked_spawns.append(instance)
		nav_region.bake_navigation_polygon()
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
	var cells: Array[Vector2i]=[]
	var space_state := get_world_2d().direct_space_state
	var query_shape := RectangleShape2D.new()
	var tile_size := Vector2(floor_layer.tile_set.tile_size)
	query_shape.size = tile_size * 0.9
	
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = query_shape
	query.collision_mask=obstacle_mask
	query.collide_with_bodies = true
	query.collide_with_areas = true
	
	for cell in floor_layer.get_used_cells():
		if cell in path_layer.get_used_cells():
			pass
		else:
			var world_pos := floor_layer.to_global(floor_layer.map_to_local(cell))
			query.transform =  Transform2D(0.0, world_pos)
			if space_state.intersect_shape(query, 1).is_empty():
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
	RoomManager.ensure_room(room_id)["spawns"] = spawns_to_save
	
