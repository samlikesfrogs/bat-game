extends Node

signal room_load_start
signal room_load_end
signal map_limits_update(limits:Array[Vector2])
var rooms := {}
var room_spawns := {}
var room_transitions := {}
var current_limits:Array[Vector2]
var target_transition_area:String
var position_offset: Vector2
var prev_id: int = -1
var queued_trans_room := ""
var current_id: int = -1
var id: int = 0
var boss_room_exists:bool = false
signal time_to_spawn
var room_grid:Dictionary = {}
var room_coords: Dictionary = {}
var room_plants:Dictionary = {}
var room_tilled:Dictionary = {}
var first_time:bool = true
const PLANT_SCENES:Dictionary = {"pomegranate": preload("res://plants/pomegranate.tscn"), "wheat": preload("res://plants/wheat.tscn")}

func _ready() -> void:
	await get_tree().process_frame
	room_load_end.emit()

func update_map_limits(limits:Array[Vector2]) -> void:
	current_limits = limits
	map_limits_update.emit(limits)

func load_level(level_path, _target_transition_area:String, _position_offset:Vector2, _go_back_called:bool, room_id := -1, trans_dir := -1, from_dir := -1):
	prev_id = current_id
	current_id = room_id if room_id != -1 else id
	PlayerManager.waiting = true
	
	if room_id >= 1:
		var new_coord := Vector2i.ZERO
		if prev_id != -1 and from_dir != -1 and room_coords.has(prev_id):
			new_coord = room_coords[prev_id] + dir_to_vec(from_dir)
		room_grid[new_coord] = current_id
		room_coords[current_id] = new_coord
	get_tree().paused = true
	target_transition_area = _target_transition_area
	position_offset = _position_offset
	await SceneTransUi.fade_in()
	room_load_start.emit()
	await get_tree().process_frame
	get_tree().change_scene_to_file(level_path)
	for bullet in get_tree().get_nodes_in_group("bullets"):
		bullet.queue_free()
	get_tree().paused =false
	DifferentName.hide_game_over()
	await get_tree().process_frame

	# when generating new room
	if room_id == -1:
		var scene_path = get_tree().current_scene.scene_file_path
		rooms[id] = scene_path
		if not room_transitions.has(id):
			room_transitions[id] = {}
		if (prev_id != -1 and trans_dir != -1):
			if not room_transitions[id].has(trans_dir):
				room_transitions[id][trans_dir] = {}
			room_transitions[id][trans_dir]["level"] = rooms[prev_id]
			room_transitions[id][trans_dir]["id"] = prev_id
		if from_dir != -1:
			if not room_transitions.has(prev_id):
				room_transitions[prev_id] = {}
			if not room_transitions[prev_id].has(from_dir):
				room_transitions[prev_id][from_dir]={}
			room_transitions[prev_id][from_dir]["level"] = scene_path
			room_transitions[prev_id][from_dir]["id"] = id
		id += 1
	
	time_to_spawn.emit()
	_spawn_saved_plants()
	await get_tree().process_frame
	room_load_end.emit()
	await get_tree().process_frame
	await SceneTransUi.fade_out()
	await get_tree().create_timer(2.0).timeout
	await get_tree().process_frame
	PlayerManager.waiting = false

func go_back(_target_transition_area:String, _position_offset:Vector2):
	var _temp_trans = _target_transition_area
	var _temp_offset = _position_offset
	var previous = rooms[prev_id]
	load_level(previous, _temp_trans, _temp_offset, true, prev_id)
	
func dir_to_vec(side:int)->Vector2i:
	match side:
		0: return Vector2i(-1, 0)
		1: return Vector2i(1, 0)
		2: return Vector2i(0, -1)
		3: return Vector2i(0, 1)
	return Vector2i.ZERO

func is_cell_planted(cell:Vector2i)->bool:
	return room_plants.has(current_id) and room_plants[current_id].has(cell)
	
func register_plant(cell:Vector2i, plant_type: String, global_pos:Vector2):
	if not room_plants.has(current_id):
		room_plants[current_id] = {}
	room_plants[current_id][cell]={
		"type":plant_type,
		"pos": global_pos
	}
	
func remove_plant(cell:Vector2i):
	if room_plants.has(current_id):
		room_plants[current_id].erase(cell)
		
func _spawn_saved_plants():
	if room_tilled.has(current_id):
		for cell in room_tilled[current_id]:
			get_tree().get_first_node_in_group("tilled_layer").set_cells_terrain_connect([cell], 0, 0)
	if not room_plants.has(current_id):
		return
	for cell in room_plants[current_id]:
		var data = room_plants[current_id][cell]
		if typeof(data) != TYPE_DICTIONARY or not data.has("type"):
			push_warning("invalid data as cell %s:%s"%[cell, data])
			continue
		var plant_type:String = data["type"]
		if PLANT_SCENES.has(plant_type):
			var scene:PackedScene = PLANT_SCENES[plant_type]
			var plant:Node2D = scene.instantiate()
			plant.global_position = data["pos"]
			get_tree().current_scene.add_child(plant)
