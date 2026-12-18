extends Node2D

func _ready() -> void:
	visible = false
	RoomManager.room_load_end.connect(spawn_player)
	
func spawn_player():
	if PlayerManager.player_in_scene == false:
		PlayerManager.player_spawn_point(global_position)
		PlayerManager.player_in_scene = true
