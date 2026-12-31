@tool
class_name LvlTrans extends Area2D

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var is_return_door:bool = false
@export_file("*.tscn") var level
@export var target_transition_area :String
@export_range(1,12,1, "or_greater") var size:int = 2:
	set(value):
		size = value
		update_area()
@export var side:SIDE = SIDE.LEFT:
	set(value):
		side = value
		update_area()
		
enum SIDE{LEFT, RIGHT, TOP, BOTTOM}

var possible_rooms_right:Array[Dictionary]=[
	{"scene_path":"res://rooms/room scenes/room_ld_0.tscn",  "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_lr_0.tscn", "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_lu_0.tscn","weight": 50},
	{"scene_path":"res://rooms/room scenes/room_ldu_0.tscn", "weight": 30}
	]
var possible_rooms_left:Array=[
	{"scene_path": "res://rooms/room scenes/room_lr_0.tscn", "weight": 50}, 
	{"scene_path":"res://rooms/room scenes/room_rd_0.tscn" , "weight": 50}, 
	{"scene_path": "res://rooms/room scenes/room_ru_0.tscn", "weight": 50}, 
	]
var possible_rooms_bottom:Array=[
	{"scene_path":"res://rooms/room scenes/room_ud_0.tscn" , "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_ru_0.tscn" , "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_lu_0.tscn" , "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_ldu_0.tscn" , "weight": 30}
	]
var possible_rooms_top:Array=[
	{"scene_path":"res://rooms/room scenes/room_ud_0.tscn" , "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_ld_0.tscn" , "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_rd_0.tscn" , "weight": 50},
	{"scene_path":"res://rooms/room scenes/room_ldu_0.tscn" , "weight": 30}
	]
	
var position_offset:Vector2 = Vector2.ZERO
var i:int = 0
var end:bool =  false
var leftcount:int = 0
var rightcount:int = 0
var upcount:int = 0
var downcount:int = 0
var temp_level_storage:String
var is_locked:bool =  false

func _ready() -> void:
	match self.name:
		"EnterLeft":
			target_transition_area = "ExitRight"
		"EnterTop":
			target_transition_area = "ExitBottom"
		"ExitRight":
			target_transition_area = "EnterLeft"
		"ExitBottom":
			target_transition_area = "EnterTop"
		_:
			print("shit fuck what the hell")
			
	if Engine.is_editor_hint():
		return
	
	if not RoomManager.room_transitions.has(RoomManager.current_id):
		self.level = null	
	if RoomManager.current_id == -1:
		await get_tree().process_frame
	if RoomManager.current_id != -1:
		if not RoomManager.room_transitions.has(RoomManager.current_id):
			RoomManager.room_transitions[RoomManager.current_id] = {}
		if not RoomManager.room_transitions[RoomManager.current_id].has(side):
			RoomManager.room_transitions[RoomManager.current_id][side] =  {}
		if RoomManager.room_transitions[RoomManager.current_id][side].has("level"):
			self.level = RoomManager.room_transitions[RoomManager.current_id][side]["level"]
			
		elif (self.level == null) and not self.is_return_door:
			var my_coord :Vector2i = RoomManager.room_coords.get(RoomManager.current_id, Vector2i.ZERO)
			var target_coord: Vector2i = my_coord + RoomManager.dir_to_vec(side)
			
			if RoomManager.room_grid.has(target_coord):
				var existing_id:int = RoomManager.room_grid[target_coord]
				self.level = RoomManager.rooms[existing_id]
				RoomManager.room_transitions[RoomManager.current_id][side]["level"]=self.level
				RoomManager.room_transitions[RoomManager.current_id][side]["id"]=existing_id
			else:
				var possible_rooms:Array = []
				var boss_room:String = ""
				var dead_end:String = ""
				var count:int = 0
				var room_names:Array = []
				match side:
					SIDE.LEFT:
						possible_rooms = possible_rooms_left
						boss_room = "res://rooms/room scenes/room_r_end.tscn"
						dead_end = "res://rooms/room scenes/room_r_0.tscn"
					SIDE.RIGHT:
						possible_rooms = possible_rooms_right
						boss_room = "res://rooms/room scenes/room_l_end.tscn"
						dead_end = "res://rooms/room scenes/room_l_0.tscn"
					SIDE.TOP:
						possible_rooms = possible_rooms_top
						boss_room = "res://rooms/room scenes/room_d_end.tscn"
						dead_end = "res://rooms/room scenes/room_d_0.tscn"
					SIDE.BOTTOM:
						possible_rooms = possible_rooms_bottom
						boss_room = "res://rooms/room scenes/room_u_end.tscn"
						dead_end = "res://rooms/room scenes/room_u_0.tscn"
				for room in possible_rooms:
					room_names.append(room.get("scene_path", 1))
				for room in RoomManager.rooms.size():
					if RoomManager.rooms[room] in room_names:
						count += 1
				var valid_pool:Array = []
				for room in room_names:
					var fits_here := true
					for check_side in [SIDE.LEFT, SIDE.RIGHT, SIDE.TOP, SIDE.BOTTOM]:
						var opposite_side
						match check_side:
							SIDE.LEFT: opposite_side = SIDE.RIGHT
							SIDE.RIGHT: opposite_side = SIDE.LEFT
							SIDE.TOP: opposite_side = SIDE.BOTTOM
							SIDE.BOTTOM: opposite_side = SIDE.TOP
						if side == opposite_side:
							continue
						var adj_coord:Vector2i = target_coord + RoomManager.dir_to_vec(side)
						if RoomManager.room_grid.has(adj_coord):
							var adj_scene:String = RoomManager.rooms[RoomManager.room_grid[adj_coord]]
							if get_room_door(room, side) != get_room_door(adj_scene, opposite_side):
								fits_here=false
								break
					if fits_here:
						valid_pool.append(room)
				if count >= 2 or valid_pool.is_empty():
					if not RoomManager.boss_room_exists:
						self.level = boss_room
						RoomManager.boss_room_exists = true
					else:
						self.level = dead_end
				else:
					self.level = pick_by_weight(possible_rooms).get("scene_path", 1)
				RoomManager.room_transitions[RoomManager.current_id][side]["level"] = self.level	

	monitoring = false
	player_pos()
	await RoomManager.room_load_end
	await get_tree().physics_frame
	if get_tree(). get_nodes_in_group("enemies").size()>0:
		set_door_locked(true)
	else:
		set_door_locked(false)
	body_entered.connect(on_player_entered)
	update_area()
	
func pick_by_weight(possible_rooms:Array) -> Dictionary:
	var total_weight := 0
	for room in possible_rooms:
		total_weight+= room.get("weight", 1)
	var roll:= randi_range(0, total_weight -1)
	var current_sum := 0	
	for room in possible_rooms:
		current_sum+= room.get("weight", 1)
		if roll < current_sum:
			return room
	
	return possible_rooms[0]
	
func _process(_delta: float) -> void:
	if get_tree().get_nodes_in_group("enemies").size()==0:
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
	if RoomManager.current_id != -1:
		if "id" in RoomManager.room_transitions[RoomManager.current_id][side]:
			var id = RoomManager.room_transitions[RoomManager.current_id][side]["id"]
			RoomManager.load_level(RoomManager.rooms[id], target_transition_area, get_offset(), false, id)
			return
	
	if self.is_return_door:
		RoomManager.go_back(target_transition_area, get_offset())
	else:
		self.is_return_door = true
		var opp_side: SIDE
		match side:
			SIDE.LEFT:
				opp_side = SIDE.RIGHT
			SIDE.RIGHT:
				opp_side = SIDE.LEFT
			SIDE.TOP:
				opp_side = SIDE.BOTTOM
			SIDE.BOTTOM:
				opp_side = SIDE.TOP
		RoomManager.load_level(level, target_transition_area, get_offset(), false, -1, opp_side, side)

func player_pos():
	if self.name != RoomManager.target_transition_area:
		return
	
	if not self.is_return_door:
		self.is_return_door = true
		RoomManager.room_transitions[RoomManager.current_id][side]["return"] = true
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
	
