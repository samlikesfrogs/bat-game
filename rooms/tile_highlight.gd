extends Sprite2D

var player: CharacterBody2D
var floor_layer:TileMapLayer
var cell_to_highlight:Vector2

func _physics_process(_delta: float) -> void:
	player = PlayerManager.player
	if not player or not is_instance_valid(player.floor_layer) or get_tree().current_scene.scene_file_path == "res://rooms/room scenes/room_town.tscn":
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
	var cell = floor_layer.local_to_map(player.floor_layer.to_local(cell_to_highlight))
	visible = floor_layer.get_cell_source_id(cell) != -1
	if visible:
		global_position = floor_layer.to_global(floor_layer.map_to_local(cell))
