class_name StateHoe extends State

@export var next_state:State 
var _animation_finished:bool
@onready var idle: State_Idle = $"../idle"
const TILLABLE_ATLAS_COORDS := Vector2i(1,1)
@onready var hurt_box:CollisionShape2D = $"../../HoeHurtBox/CollisionShape2D2"

func Enter() -> void:
	hurt_box.disabled=false
	player.updateAnim("hoe")
	try_till_ground()
	_animation_finished = false
	match player.cardinal_dir:
		Vector2.UP:
			hurt_box.position = Vector2(13.0, -2.0)
		Vector2.DOWN:
			hurt_box.position = Vector2(-3.0, -1.0)
		Vector2.LEFT:
			hurt_box.position = Vector2(-10.0, -3.0)
		Vector2.RIGHT:
			hurt_box.position = Vector2(10.0, -3.0)

func Exit() -> void:
	hurt_box.disabled=true
	
func Process(_delta:float)  -> State:
	if _animation_finished == true:
		return idle
	return null

func _on_player_sprite_animation_finished() -> void:
	_animation_finished=true
	
func get_target_cell():
	return player.floor_layer.local_to_map(player.floor_layer.to_local(player.global_position+player.cardinal_dir*12.0))

func try_till_ground():
	var cell: Vector2i = get_target_cell()
	if player.floor_layer.get_cell_source_id(cell)==-1:
		return
	if cell in player.floor_layer.get_used_cells():
		if cell in player.path_layer.get_used_cells():
			return
		elif cell in player.tilled_layer.get_used_cells():
			player.tilled_layer.set_cells_terrain_connect([cell], 0, -1)

			RoomManager.ensure_room(RoomManager.current_id)["tilled"].erase(cell)
		else:
			if player.floor_layer.get_cell_atlas_coords(cell) != TILLABLE_ATLAS_COORDS:
				return
			player.tilled_layer.set_cells_terrain_connect([cell], 0, 0)
			#if not RoomManager.ensure_room(RoomManager.current_id)["tilled"].has(RoomManager.current_id):
			#	RoomManager.room_tilled[RoomManager.current_id] = {}
			RoomManager.ensure_room(RoomManager.current_id)["tilled"][cell]={}
	
	
