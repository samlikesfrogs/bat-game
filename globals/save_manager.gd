extends Node

const SAVE_PATH := "user://"
const TOWN_SCENE := "res://rooms/room_scenes/room_town.tscn"

signal game_loaded
signal game_saved

var current_save: Dictionary = {
	scene_path = "",
	player = {
		hp = 12,
		max_hp = 12,
		pos_x = 0,
		pos_y = 0
	},
	items = [],
	room_data={},
	prev_id = -1,
	current_id = -1,
	id = 0,
	quests = []
}

func save_game():
	update_player_data()
	update_scene()
	update_inventory()
	update_quest_data()
	var file := FileAccess.open(SAVE_PATH+"save.sav", FileAccess.WRITE)
	if not file:
		return
	var save_data:=var_to_str(current_save)
	file.store_string(save_data)
	game_saved.emit()
	
func get_save_file()->FileAccess:
	return FileAccess.open(SAVE_PATH+"save.sav", FileAccess.READ)
	
func load_game():
	var file := get_save_file()
	if not file:
		return
	var save_dict : Dictionary = str_to_var(file.get_as_text()) as Dictionary
	current_save = save_dict
	if current_save.player.hp <= 0:
		die_to_town()
		return
		
	RoomManager.current_id = current_save.current_id
	#RoomManager.queued_trans_room = current_save.queued_trans_room
	RoomManager.id = current_save.id 
	RoomManager.room_data = current_save.get("room_data", {}).duplicate(true)

	RoomManager.load_level(current_save.scene_path, "", Vector2.ZERO, false, RoomManager.current_id)
	await RoomManager.room_load_start
	PlayerManager.player_spawn_point(Vector2(current_save.player.pos_x, current_save.player.pos_y))
	PlayerManager.set_health(current_save.player.hp, current_save.player.max_hp)
	RoomManager.prev_id = current_save.prev_id
	QuestManager.current_quests = current_save.quests
	await RoomManager.room_load_end
	
	for i in range(current_save.items.size()):
			InventoryManager.inventory[i] = current_save.items[i] if current_save.items[i]!=null else null
	InventoryManager.inventory_updated.emit()
	game_loaded.emit()

func update_player_data():
	current_save.player.hp = PlayerManager.player.hp
	current_save.player.max_hp = PlayerManager.player.max_hp
	current_save.player.pos_x = PlayerManager.player.global_position.x
	current_save.player.pos_y = PlayerManager.player.global_position.y

func update_scene():
	current_save.prev_id = RoomManager.prev_id
	current_save.current_id = RoomManager.current_id
	#current_save.queued_trans_room = RoomManager.queued_trans_room
	current_save.id = RoomManager.id
	current_save.room_data = RoomManager.room_data.duplicate(true)
	current_save.scene_path = get_tree().current_scene.scene_file_path
	if current_save.scene_path == "res://rooms/room_scenes/room_town.tscn":
		for room_id in current_save.room_data.keys():
			current_save.room_data[room_id]["transitions"].clear()

func update_inventory():
	current_save.items = InventoryManager.inventory.duplicate(true)

func update_quest_data():
	current_save.quests = QuestManager.current_quests
	
func die_to_town():
	RoomManager.reset_run_data(TOWN_SCENE)
	RoomManager.first_time = true
	RoomManager.current_id = -1
	RoomManager.load_level(TOWN_SCENE, "", Vector2.ZERO, false, 0) 
	await RoomManager.room_load_start
	
	current_save.player.hp = PlayerManager.player.max_hp
	current_save.player.max_hp = PlayerManager.player.max_hp
	PlayerManager.player_in_scene=false
	PlayerManager.player.revive_player()
	await RoomManager.room_load_end
	
	for i in range(current_save.items.size()):
		if current_save.items[i]!=null:
			var amount:int = int(round(current_save.items[i]["quantity"]/2.0))
			if amount > 0:
				current_save.items[i]["quantity"]=amount
				InventoryManager.inventory[i]=current_save.items[i]
			else:
				current_save.items[i] = null
				InventoryManager.inventory[i] = null
		else:
			InventoryManager.inventory[i] = null
			
	InventoryManager.inventory_updated.emit()
	game_loaded.emit()
	SaveManager.save_game()
