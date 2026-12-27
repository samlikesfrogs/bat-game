extends Room

#add collision at door to keep player from knockbacking self out of room
#add practice target dummys

func _ready() -> void:
	PlayerManager.set_as_parent(self)
	if RoomManager.first_time:
		PlayerManager.player_in_scene = false
	RoomManager.room_load_start.connect(_free_level)
	MusicManager.play_music(MusicManager.town)
	
func _free_level():
	RoomManager.first_time = false
	PlayerManager.unparent_player(self)
	queue_free()
