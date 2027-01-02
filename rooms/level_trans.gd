@tool
class_name LvlTrans extends Area2D

enum SIDE{LEFT, RIGHT, TOP, BOTTOM}

const OPPOSITE_SIDE := {
	SIDE.LEFT: SIDE.RIGHT,
	SIDE.RIGHT: SIDE.LEFT,
	SIDE.TOP: SIDE.BOTTOM,
	SIDE.BOTTOM: SIDE.TOP
}

const TARGET_AREA_BY_NAME := {
	"EnterLeft":"ExitRight",
	"EnterTop":"ExitBottom",
	"ExitRight":"EnterLeft",
	"ExitBottom":"EnterTop"
}

const ROOM_CONFIG := {
	SIDE.LEFT: {
		"boss":"res://rooms/room scenes/room_r_end.tscn",
		"dead_end":"res://rooms/room scenes/room_r_0.tscn",
		"pool":[
			{"scene_path": "res://rooms/room scenes/room_lr_0.tscn", "weight": 50}, 
			{"scene_path":"res://rooms/room scenes/room_rd_0.tscn" , "weight": 50}, 
			{"scene_path": "res://rooms/room scenes/room_ru_0.tscn", "weight": 50}, 
			]
	},
	SIDE.RIGHT: {
		"boss":"res://rooms/room scenes/room_l_end.tscn",
		"dead_end":"res://rooms/room scenes/room_l_0.tscn",
		"pool":[	
			{"scene_path":"res://rooms/room scenes/room_ld_0.tscn",  "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_lr_0.tscn", "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_lu_0.tscn","weight": 50},
			{"scene_path":"res://rooms/room scenes/room_ldu_0.tscn", "weight": 30}
			],
	},
	SIDE.TOP: {
		"boss":"res://rooms/room scenes/room_d_end.tscn",
		"dead_end":"res://rooms/room scenes/room_d_0.tscn",
		"pool":[
			{"scene_path":"res://rooms/room scenes/room_ud_0.tscn" , "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_ld_0.tscn" , "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_rd_0.tscn" , "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_ldu_0.tscn" , "weight": 30}
			],
	},
	SIDE.BOTTOM: {
		"boss":"res://rooms/room scenes/room_u_end.tscn",
		"dead_end":"res://rooms/room scenes/room_u_0.tscn",
		"pool":[
			{"scene_path":"res://rooms/room scenes/room_ud_0.tscn" , "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_ru_0.tscn" , "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_lu_0.tscn" , "weight": 50},
			{"scene_path":"res://rooms/room scenes/room_ldu_0.tscn" , "weight": 30}
			],
	},
}
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var is_return_door:bool = false
@export_file("*.tscn") var level:String = ""
@export var target_transition_area :String

@export_range(1,12,1, "or_greater") var size:int = 2:
	set(value):
		size = value
		update_area()
		
@export var side:SIDE = SIDE.LEFT:
	set(value):
		side = value
		update_area()
	
var is_locked:bool =  false

func _ready() -> void:
	if TARGET_AREA_BY_NAME.has(name):
		target_transition_area=TARGET_AREA_BY_NAME[name]
	else:
		if self is not FixedTrans:
			push_warning("shit fuck what the hell (leveltrans name is wrong lol)")
			
	update_area()
	if Engine.is_editor_hint():
		return
		
	monitoring = false
	await setup_trans_data()
	player_pos()

	await RoomManager.room_load_end
	await get_tree().physics_frame
	
	set_door_locked(get_tree(). get_nodes_in_group("enemies").size()>0)
	body_entered.connect(on_player_entered)


func setup_trans_data():
	if not RoomManager.room_data.has(RoomManager.current_id):
		level = ""
	if RoomManager.current_id==-1:
		await get_tree().process_frame
	if RoomManager.current_id==-1:
		return
		
	var room_entry:Dictionary = RoomManager.ensure_room(RoomManager.current_id)
	var transitions:Dictionary = room_entry["transitions"]
	if not transitions.has(side):
		transitions[side] = {}
	var side_data:Dictionary = transitions[side]
	if side_data.get("return", false):
		is_return_door=true
	if side_data.has("level"):
		level = side_data["level"]
	elif level.is_empty() and not is_return_door:
		roll_destination_room(side_data)

func roll_destination_room(side_data:Dictionary):
	var coord:Vector2i = RoomManager.room_coords.get(RoomManager.current_id, Vector2i.ZERO)
	var target_coord:Vector2i = coord + RoomManager.dir_to_vec(side)
	
	if RoomManager.room_grid.has(target_coord):
		var existing_id:int = RoomManager.room_grid[target_coord]
		level = RoomManager.room_data[existing_id]["scene_path"]
		side_data["level"] = level
		side_data["id"] = existing_id
		return
	
	var config:Dictionary = ROOM_CONFIG[side]
	var pool:Array = config["pool"]
	var pool_paths:Array[String] = []
	for room in pool:
		pool_paths.append(room["scene_path"])
		
	var matching_room_count := 0
	for room_id in RoomManager.room_data:
		if RoomManager.room_data[room_id].get("scene_path", "") in pool_paths:
			matching_room_count += 1
	
	var valid_pool:Array = pool.filter(
		func(room:Dictionary)->bool:
			return room_fits_neighbors(room["scene_path"], target_coord)
			)
	
	if matching_room_count >= 2 or valid_pool.is_empty():
		if not RoomManager.boss_room_exists:
			level = config["boss"]
			RoomManager.boss_room_exists = true
		else:
			level = config["dead_end"]
	else:
		level = pick_by_weight(valid_pool).get("scene_path", "")
	
	side_data["level"] = level

func room_fits_neighbors(potential_room:String, target_coord:Vector2i) -> bool:
	for check_side in [SIDE.LEFT, SIDE.RIGHT, SIDE.TOP, SIDE.BOTTOM]:
		if check_side == OPPOSITE_SIDE[side]:
			continue
		var adj_coord: Vector2i = target_coord + RoomManager.dir_to_vec(check_side)
		if RoomManager.room_grid.has(adj_coord):
			var adj_id:int = RoomManager.room_grid[adj_coord]
			var adj_scene:String = RoomManager.room_data[adj_id]["scene_path"]
			if has_room_door(potential_room, check_side) != has_room_door(adj_scene, OPPOSITE_SIDE[check_side]):
				return false
	return true
		
func pick_by_weight(possible_rooms:Array) -> Dictionary:
	var total_weight := 0
	for room in possible_rooms:
		total_weight+= room.get("weight", 1)
		
	var roll:= randi_range(0, total_weight - 1)
	var current_sum := 0	
	for room in possible_rooms:
		current_sum+= room.get("weight", 1)
		if roll < current_sum:
			return room
	
	return possible_rooms[0]

func has_room_door(scene_path:String, check_side:SIDE) -> bool:
	var parts := scene_path.get_file().split("_")
	if parts.size() < 2:
		return false
	var letters := parts[1]
	match check_side:
		SIDE.LEFT: return "l" in letters
		SIDE.RIGHT: return "r" in letters
		SIDE.TOP: return "u" in letters
		SIDE.BOTTOM: return "d" in letters
	return false
	
func _process(_delta: float) -> void:
	if Engine.is_editor_hint() or not is_locked:
		return
	if get_tree().get_nodes_in_group("enemies").is_empty():
		set_door_locked(false)
		
func set_door_locked(locked:bool):
	is_locked = locked
	self.monitoring = not locked

func get_room_door(scene_path:String, check_side:SIDE)->bool:
	var file_name:= scene_path.get_file()
	var parts := file_name.split("_")
	if parts.size() < 2:
		return false
	var letters := parts[1]
	match check_side:
		SIDE.LEFT: return "l" in letters
		SIDE.RIGHT: return "r" in letters
		SIDE.TOP: return "u" in letters
		SIDE.BOTTOM: return "d" in letters
	return false
	
func on_player_entered(_player:Node2D):
	PlayerManager.waiting = true
	var offset := get_offset()
	
	if RoomManager.current_id != -1:
		var transitions:Dictionary = RoomManager.ensure_room(RoomManager.current_id)["transitions"]
		if transitions.has(side) and transitions[side].has("id"):
			var target_id:int = transitions[side]["id"]
			var target_scene:String = RoomManager.room_data[target_id]["scene_path"]
			RoomManager.load_level(target_scene, target_transition_area, offset, false, target_id)
			return
			
	if self.is_return_door:
		RoomManager.go_back(target_transition_area, get_offset())
		
	else:
		self.is_return_door = true
		RoomManager.load_level(level, target_transition_area, offset, false, -1, OPPOSITE_SIDE[side], side)

func player_pos():
	if self.name != RoomManager.target_transition_area:
		return
	
	if not self.is_return_door:
		self.is_return_door = true
		var transitions:Dictionary = RoomManager.ensure_room(RoomManager.current_id)["transitions"]
		if not transitions.has(side):
			transitions[side] = {}
		transitions[side]["return"] = true
	PlayerManager.player_spawn_point(global_position + RoomManager.position_offset)
	
func get_offset()->Vector2:
	var offset : Vector2 = Vector2.ZERO
	var _player_pos:Vector2 = PlayerManager.player.global_position
	match side:
		SIDE.LEFT:
			offset.y = _player_pos.y - global_position.y
			offset.x = -4
		SIDE.RIGHT:
			offset.y = _player_pos.y - global_position.y
			offset.x = 4
		SIDE.TOP:
			offset.x = _player_pos.x - global_position.x
			offset.y = -4
		SIDE.BOTTOM:
			offset.x = _player_pos.x - global_position.x
			offset.y = 4
	return offset
		
func update_area()-> void:
	if collision_shape_2d == null:
		collision_shape_2d = get_node_or_null("CollisionShape2D")
	if collision_shape_2d == null:
		return
	var new_rect:Vector2=Vector2(16,16)
	var new_position:Vector2 = Vector2.ZERO
	
	if side == SIDE.TOP:
		new_rect.x *= size
		new_position.y -= 8
	elif side == SIDE.BOTTOM:
		new_rect.x *= size
		new_position.y += 8
	if side == SIDE.LEFT:
		new_rect.y *= size
		new_position.x -= 8
	elif side == SIDE.RIGHT:
		new_rect.y *= size
		new_position.x += 8
		
	if collision_shape_2d == null:
		collision_shape_2d = get_node("CollisionShape2D")

	collision_shape_2d.shape.size = new_rect
	collision_shape_2d.position = new_position
	
