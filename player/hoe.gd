class_name StateHoe extends State

var floor_layer:TileMapLayer
var tilled_layer:TileMapLayer
@export var next_state:State 
var _animation_finished:bool
@onready var idle: State_Idle = $"../idle"
const TILLABLE_ATLAS_COORDS := Vector2i(1,1)

func Enter() -> void:
	floor_layer=get_tree().get_first_node_in_group("base")
	tilled_layer=get_tree().get_first_node_in_group("tilled_layer")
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
	return floor_layer.local_to_map(floor_layer.to_local(player.global_position+player.cardinal_dir*12.0))

func try_till_ground():
	var cell: Vector2i = get_target_cell()
	if floor_layer.get_cell_source_id(cell)==-1:
		return
	if floor_layer.get_cell_atlas_coords(cell) != TILLABLE_ATLAS_COORDS:
		return
	tilled_layer.set_cells_terrain_connect([cell], 0, 0)
	
	
