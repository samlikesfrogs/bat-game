extends Sprite2D

var player: CharacterBody2D
var floor_layer:TileMapLayer
var cell_to_highlight:Vector2
var cell
var prev_cell

func _physics_process(delta: float) -> void:
	player = PlayerManager.player
	if not player or not is_instance_valid(player.floor_layer) or get_tree().current_scene.scene_file_path == "res://rooms/room_town.tscn":
		visible = false
		return
	if PlayerManager.player.plant_label_visible:
		cell_to_highlight = player.global_position
	elif DifferentName.get_node("toolbar/toolbar2/HFlowContainer/hoe").button_pressed == true:
		cell_to_highlight = player.global_position+player.cardinal_dir*12.0
	else:
		visible = false
		return
	floor_layer = player.floor_layer
	prev_cell = cell
	cell = floor_layer.local_to_map(player.floor_layer.to_local(cell_to_highlight))
	if prev_cell == cell:
		return
	visible = floor_layer.get_cell_source_id(cell) != -1
	if visible:
		global_position = floor_layer.to_global(floor_layer.map_to_local(cell))
