@tool
class_name FixedTrans extends LvlTrans

func _ready() -> void:	
	update_area()
	if Engine.is_editor_hint():
		return
	monitoring = false
	if RoomManager.current_id != -1:
		var transitions: Dictionary = RoomManager.ensure_room(RoomManager.current_id)["transitions"]
		if not transitions.has(side):
			transitions[side] = {}
		if transitions[side].get("return", false):
			is_return_door = true
	player_pos()
	await RoomManager.room_load_end
	await get_tree().physics_frame
	monitoring = true
	set_door_locked(false)
	body_entered.connect(on_player_entered)
	
func on_player_entered(_player:Node2D):
	PlayerManager.waiting = true
	var offset = get_offset()
	if RoomManager.current_id != -1:
		var transitions: Dictionary = RoomManager.ensure_room(RoomManager.current_id)["transitions"]
		if transitions.has(side) and transitions[side].has("id"):
			var target_id: int = transitions[side]["id"]
			var target_scene: String = RoomManager.room_data[target_id]["scene_path"]
			RoomManager.load_level(target_scene, target_transition_area, offset, false, target_id)
			return
			
	if self.is_return_door:
		RoomManager.go_back(target_transition_area,offset)
	else:
		self.is_return_door = true
		#if RoomManager.current_id != -1:
			#RoomManager.queued_trans_room = get_tree().current_scene.scene_file_path
		RoomManager.load_level(level, target_transition_area, offset, false, -1)

	
