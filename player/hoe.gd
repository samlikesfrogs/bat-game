class_name StateHoe extends State

@export var next_state:State 
var _animation_finished:bool
@onready var idle: State_Idle = $"../idle"
const TILLABLE_ATLAS_COORDS := Vector2i(1,1)

func Enter() -> void:
	player.updateAnim("hoe")
	try_till_ground()
	_animation_finished = false
	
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
	print("cell: ", cell)
	if player.floor_layer.get_cell_source_id(cell)==-1:
		return
	if cell in player.floor_layer.get_used_cells():
		print("floor: ", player.floor_layer.get_used_cells())
		print("path: ", player.path_layer.get_used_cells())
		if cell in player.path_layer.get_used_cells():
			print("patj")
			return
		else:
			if player.floor_layer.get_cell_atlas_coords(cell) != TILLABLE_ATLAS_COORDS:
				return
			player.tilled_layer.set_cells_terrain_connect([cell], 0, 0)
			if not RoomManager.room_tilled.has(RoomManager.current_id):
				RoomManager.room_tilled[RoomManager.current_id] = {}
			RoomManager.room_tilled[RoomManager.current_id][cell]={
				"pos": cell
			}
	
	
